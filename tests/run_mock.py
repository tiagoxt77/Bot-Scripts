#!/usr/bin/env python3
"""Harness simulado do BotUI.lua (mock da API do Roblox via lupa).

Executa o script inteiro e testa geometria, rotação em cada estado,
multi-touch/dono de input, re-execução, perfis de executor, slider,
toasts, animações com tween adiado, scroll touch (hit-test + gesto
simulado sobre card/avatar/label/toggle/slider/aba/scrollbar),
ícones novos e capa do mapa (fallbacks). O gesto simula a arbitragem
assumida (card passivo não sinka, lista sinka, pan cancela clique):
prova lógica/propriedades, NÃO prova o engine/executor real.
"""
import pathlib
import re
import time

from lupa import LuaRuntime

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = (ROOT / "BotUI.lua").read_text()

MOCK = r"""
math.clamp = function(v, a, b) return math.max(a, math.min(b, v)) end
loadstring = load
warn = function(...) print("[warn]", ...) end
-- no Roblox os.clock é tempo real decorrido; no Lua padrão é CPU
os.clock = function() return __now() end

local delays = {}
local taskWaiters = {}
local pendingTweens = {}
_G.__tweens = pendingTweens
task = {
  spawn = function(fn, ...)
    if _G.__DEFER then
      local co = coroutine.create(fn)
      local ok, err = coroutine.resume(co, ...)
      if not ok then error(err) end
      return co
    end
    return fn(...)
  end,
  wait = function()
    if _G.__DEFER and coroutine.isyieldable() then
      table.insert(taskWaiters, (coroutine.running()))
      coroutine.yield()
    end
    return 0
  end,
  delay = function(_, fn) table.insert(delays, fn) end,
}
-- executa só os delays que já estavam na fila (os novos ficam p/ depois)
function runDelays()
  local queue = delays
  delays = {}
  for _, fn in ipairs(queue) do fn() end
end
function runDelaySteps(n)
  for _ = 1, n do runDelays() end
end
function pendingDelays() return #delays end
function stepTasks()
  local queue = taskWaiters
  taskWaiters = {}
  for _, co in ipairs(queue) do
    local ok, err = coroutine.resume(co)
    if not ok then error(err) end
  end
end

Vector2 = {}
function Vector2.new(x, y)
  local v = { X = x or 0, Y = y or 0 }
  v.Magnitude = math.sqrt(v.X*v.X + v.Y*v.Y)
  return setmetatable(v, {
    __add = function(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end,
    __sub = function(a, b) return Vector2.new(a.X - b.X, a.Y - b.Y) end,
    __eq = function(a, b) return a.X == b.X and a.Y == b.Y end,
  })
end
UDim = { new = function(s, o) return { Scale = s or 0, Offset = o or 0 } end }
UDim2 = {
  new = function(xs, xo, ys, yo)
    return { X = UDim.new(xs, xo), Y = UDim.new(ys, yo) }
  end,
  fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end,
  fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end,
}
Color3 = { fromRGB = function(r, g, b) return { r, g, b } end }
TweenInfo = { new = function(...) return {} end }
NumberSequence = { new = function(t) return t end }
NumberSequenceKeypoint = { new = function(a, b) return { a, b } end }

local enumCache = {}
Enum = setmetatable({}, { __index = function(_, group)
  if not enumCache[group] then
    enumCache[group] = setmetatable({}, { __index = function(t, name)
      local v = { Name = group .. "." .. name, Value = 2000 }
      rawset(t, name, v)
      return v
    end })
  end
  return enumCache[group]
end })

local function newSignal()
  local sig = { _conns = {}, _waiters = {}, _fired = false }
  function sig:Connect(fn)
    local conn = { fn = fn, connected = true }
    function conn:Disconnect() self.connected = false end
    table.insert(self._conns, conn)
    return conn
  end
  function sig:Once(fn)
    local conn
    conn = self:Connect(function(...)
      conn:Disconnect()
      fn(...)
    end)
    return conn
  end
  function sig:Fire(...)
    self._fired = true
    local conns = {}
    for _, c in ipairs(self._conns) do table.insert(conns, c) end
    for _, c in ipairs(conns) do
      if c.connected then c.fn(...) end
    end
    local waiters = self._waiters
    self._waiters = {}
    for _, co in ipairs(waiters) do
      local ok, err = coroutine.resume(co, ...)
      if not ok then error(err) end
    end
  end
  function sig:Wait()
    if _G.__DEFER and coroutine.isyieldable() and not self._fired then
      table.insert(self._waiters, (coroutine.running()))
      return coroutine.yield()
    end
    return true
  end
  return sig
end
_G.__newSignal = newSignal

local InstanceMT
local methods = {}
function methods:GetChildren() return self._children end
function methods:FindFirstChild(name)
  for _, c in ipairs(self._children) do
    if c.Name == name then return c end
  end
  return nil
end
function methods:Destroy()
  local parent = rawget(self, "_parent")
  if parent then
    for i, c in ipairs(parent._children) do
      if c == self then table.remove(parent._children, i) break end
    end
  end
  rawset(self, "_parent", nil)
  rawset(self, "_destroyed", true)
  self._props.Parent = nil
end
function methods:GetPropertyChangedSignal(prop)
  self._signals[prop] = self._signals[prop] or newSignal()
  return self._signals[prop]
end
function methods:WaitForChild(_) return self._waitChild end
function methods:SetAbsoluteSizeForTest(size)
  rawset(self, "_absSize", size)
  self:GetPropertyChangedSignal("AbsoluteSize"):Fire()
end
function methods:SetAbsolutePositionForTest(pos)
  rawset(self, "_absPos", pos)
end

local EVENT_NAMES = {
  MouseEnter = true, MouseLeave = true, MouseButton1Down = true,
  MouseButton1Up = true, MouseButton1Click = true, Activated = true,
  InputBegan = true,
  InputChanged = true, InputEnded = true,
}

local function layoutChildOf(parent)
  if not parent then return nil end
  for _, c in ipairs(parent._children) do
    if c._props.ClassName == "UIListLayout" then return c end
  end
  return nil
end
local function paddingOf(parent)
  local top, bottom, left, right = 0, 0, 0, 0
  for _, c in ipairs(parent._children) do
    if c._props.ClassName == "UIPadding" then
      local function off(v) return v and v.Offset or 0 end
      top = off(c._props.PaddingTop); bottom = off(c._props.PaddingBottom)
      left = off(c._props.PaddingLeft); right = off(c._props.PaddingRight)
    end
  end
  return top, bottom, left, right
end
local function notifyLayout(parent)
  local layout = layoutChildOf(parent)
  if layout then
    local sig = layout._signals["AbsoluteContentSize"]
    if sig then sig:Fire() end
  end
end
local function imageShouldLoad(image)
  if not image or image == "" then return false end
  for _, pat in ipairs(_G.__LOAD_ON_PRELOAD or {}) do
    if image:find(pat, 1, true) then return false end
  end
  for _, pat in ipairs(_G.__FAIL_IMAGE_PATTERNS or {}) do
    if image:find(pat, 1, true) then return false end
  end
  return true
end

local SCROLLING_PROPS = {
  Name=true, Size=true, Position=true, AnchorPoint=true,
  BackgroundColor3=true, BackgroundTransparency=true,
  BorderSizePixel=true, ScrollBarThickness=true,
  ScrollBarImageColor3=true, ScrollBarImageTransparency=true,
  ScrollingDirection=true, ScrollingEnabled=true,
  ElasticBehavior=true, VerticalScrollBarInset=true,
  AutomaticCanvasSize=true, CanvasSize=true, CanvasPosition=true,
  Active=true, ZIndex=true, Visible=true, ClipsDescendants=true,
  Parent=true, LayoutOrder=true,
}

InstanceMT = {
  __index = function(self, key)
    if methods[key] then return methods[key] end
    if key == "AbsoluteSize" then
      local abs = rawget(self, "_absSize")
      if abs then return abs end
      local size = self._props.Size
      local parent = rawget(self, "_parent")
      if not size then return Vector2.new(0, 0) end
      local parentAbs = parent and parent.AbsoluteSize or Vector2.new(0, 0)
      local w = parentAbs.X * size.X.Scale + size.X.Offset
      local h = parentAbs.Y * size.Y.Scale + size.Y.Offset
      -- filho de UIListLayout com largura em escala: desconta padding
      if parent and layoutChildOf(parent) and size.X.Scale > 0 then
        local _, _, padL, padR = paddingOf(parent)
        w = w - (padL + padR) * size.X.Scale
        if parent._props.ClassName == "ScrollingFrame" then
          w = w - (parent._props.ScrollBarThickness or 0) * size.X.Scale
        end
      end
      return Vector2.new(w, h)
    end
    if key == "AbsolutePosition" then
      local abs = rawget(self, "_absPos")
      if abs then return abs end
      local parent = rawget(self, "_parent")
      local pos = self._props.Position
      if not parent then
        if pos then return Vector2.new(pos.X.Offset, pos.Y.Offset) end
        return Vector2.new(0, 0)
      end
      local parentPos = parent.AbsolutePosition
      local parentSize = parent.AbsoluteSize
      local layout = layoutChildOf(parent)
      local cn = self._props.ClassName
      if layout and cn ~= "UIListLayout" and cn ~= "UIPadding"
        and cn ~= "UICorner" and cn ~= "UIStroke" then
        local padT, _, padL = paddingOf(parent)
        local gap = layout._props.Padding and layout._props.Padding.Offset or 0
        local cumY, found = 0, false
        for _, c in ipairs(parent._children) do
          if c == self then found = true break end
          local ccn = c._props.ClassName
          if ccn ~= "UIListLayout" and ccn ~= "UIPadding"
            and ccn ~= "UICorner" and ccn ~= "UIStroke" then
            local cs = c._props.Size
            local ch = cs and (parentSize.Y * cs.Y.Scale + cs.Y.Offset) or 0
            cumY = cumY + ch + gap
          end
        end
        local canvasY = 0
        if parent._props.ClassName == "ScrollingFrame"
          and parent._props.CanvasPosition then
          canvasY = parent._props.CanvasPosition.Y
        end
        local xOff = pos and pos.X.Offset or 0
        return Vector2.new(parentPos.X + padL + xOff,
          parentPos.Y + padT + cumY - canvasY)
      end
      if not pos then return parentPos end
      local anchor = self._props.AnchorPoint or Vector2.new(0, 0)
      local own = self.AbsoluteSize
      return Vector2.new(
        parentPos.X + parentSize.X * pos.X.Scale + pos.X.Offset
          - anchor.X * own.X,
        parentPos.Y + parentSize.Y * pos.Y.Scale + pos.Y.Offset
          - anchor.Y * own.Y)
    end
    if key == "AbsoluteContentSize" then
      -- UIListLayout: soma alturas dos filhos + gaps (sem UIPadding;
      -- o canvas manual do BotUI soma o respiro de 24 por cima)
      local parent = rawget(self, "_parent")
      if not parent then return Vector2.new(0, 0) end
      local parentSize = parent.AbsoluteSize
      local gap = self._props.Padding and self._props.Padding.Offset or 0
      local total, count = 0, 0
      for _, c in ipairs(parent._children) do
        local cn = c._props.ClassName
        if cn ~= "UIListLayout" and cn ~= "UIPadding"
          and cn ~= "UICorner" and cn ~= "UIStroke"
          and cn ~= "UIGradient" and cn ~= "UIScale"
          and cn ~= "UITextSizeConstraint" then
          local cs = c._props.Size
          local ch = cs and (parentSize.Y * cs.Y.Scale + cs.Y.Offset) or 0
          total = total + ch
          count = count + 1
        end
      end
      if count > 1 then total = total + gap * (count - 1) end
      local _, _, padL, padR = paddingOf(parent)
      return Vector2.new(math.max(parentSize.X - padL - padR, 0), total)
    end
    if key == "Parent" then return rawget(self, "_parent") end
    local v = self._props[key]
    if v ~= nil then return v end
    if EVENT_NAMES[key] then
      self._signals[key] = self._signals[key] or newSignal()
      return self._signals[key]
    end
    return nil
  end,
  __newindex = function(self, key, value)
    if _G.__REJECT and _G.__REJECT[key]
      and self._props.ClassName == "ScreenGui" then
      error("propriedade rejeitada pelo perfil: " .. key)
    end
    if self._props.ClassName == "ScrollingFrame"
      and not SCROLLING_PROPS[key] then
      error("propriedade desconhecida de ScrollingFrame: " .. key)
    end
    if key == "Parent" then
      local old = rawget(self, "_parent")
      if old then
        for i, c in ipairs(old._children) do
          if c == self then table.remove(old._children, i) break end
        end
      end
      rawset(self, "_parent", value)
      self._props.Parent = value
      if value then
        table.insert(value._children, self)
        notifyLayout(value)
      end
      return
    end
    self._props[key] = value
    if key == "Size" and self._props.Name == "List" then
      _G.__listSizeSets = (_G.__listSizeSets or 0) + 1
    end
    if key == "Image" then
      _G.__imageSets = _G.__imageSets or {}
      table.insert(_G.__imageSets,
        { name = self._props.Name or "?", image = value })
      local loaded = imageShouldLoad(value)
      if self._props.IsLoaded ~= loaded then
        self._props.IsLoaded = loaded
        local sig = self._signals["IsLoaded"]
        if sig then sig:Fire() end
      end
    end
    if key == "Size" or key == "Position" then
      local sig = self._signals["AbsoluteSize"]
      if sig then sig:Fire() end
      if key == "Size" then notifyLayout(rawget(self, "_parent")) end
    end
  end,
}

Instance = {}
local instanceSeq = 0
function Instance.new(className)
  instanceSeq = instanceSeq + 1
  local props = { ClassName = className, Visible = true,
    AnchorPoint = Vector2.new(0, 0), LayoutOrder = 0, ZIndex = 1,
    -- defaults reais: GuiButton sinka, Frame/label não
    Active = (className == "TextButton" or className == "ImageButton"),
    ClipsDescendants = (className == "ScrollingFrame"),
  }
  if className == "ScrollingFrame" then
    props.ScrollingEnabled = true
    props.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    props.AutomaticCanvasSize = Enum.AutomaticSize.None
    props.VerticalScrollBarInset = Enum.ScrollBarInset.None
    props.ScrollBarThickness = 12
    props.CanvasPosition = Vector2.new(0, 0)
    props.CanvasSize = UDim2.new(0, 0, 0, 0)
  end
  if className == "ImageLabel" or className == "ImageButton" then
    props.IsLoaded = false
    props.Image = ""
  end
  local obj = { _props = props, _children = {}, _signals = {},
    _seq = instanceSeq }
  if className == "ScreenGui" and _G.__VP_W then
    obj._absSize = Vector2.new(_G.__VP_W, _G.__VP_H)
  end
  return setmetatable(obj, InstanceMT)
end

local playerGui = Instance.new("PlayerGui")
playerGui.Name = "PlayerGui"
local player = {
  _waitChild = playerGui,
  DisplayName = "Enzo Apelido",
  Name = "enzo_nick",
  UserId = 999,
}
function player:WaitForChild(_) return playerGui end
function player:FindFirstChild(_) return playerGui end
function player:GetNetworkPing()
  if _G.__NO_PING then error("ping indisponível") end
  return _G.__PING_SECONDS or 0.042
end

local services = {}
services.Players = { LocalPlayer = player, MaxPlayers = 12 }
function services.Players:GetPlayers()
  local list = {}
  for i = 1, (_G.__PLAYER_COUNT or 7) do list[i] = {} end
  return list
end
function services.Players:GetUserThumbnailAsync(userId, _, _)
  _G.__thumbCalls = (_G.__thumbCalls or 0) + 1
  if _G.__FAIL_THUMB then error("thumbnail falhou") end
  return _G.__THUMB_CONTENT
    or ("rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150"), true
end
services.RunService = {
  RenderStepped = newSignal(),
  Heartbeat = newSignal(),
}
services.MarketplaceService = {}
function services.MarketplaceService:GetProductInfoAsync(placeId)
  _G.__marketCalls = (_G.__marketCalls or 0) + 1
  if _G.__FAIL_MARKET then error("produto não encontrado") end
  return { Name = _G.__MAP_NAME or "Mapa de Teste", Id = placeId,
    IconImageAssetId = _G.__ICON_ASSET_ID or 0 }
end
function services.MarketplaceService:GetProductInfo(placeId)
  return self:GetProductInfoAsync(placeId)
end
services.ContentProvider = {}
function services.ContentProvider:PreloadAsync(objects, callback)
  _G.__preloadUris = _G.__preloadUris or {}
  for _, obj in ipairs(objects) do
    table.insert(_G.__preloadUris, obj.Image)
    local status = Enum.AssetFetchStatus.Failure
    local loadOnPreload = false
    for _, pat in ipairs(_G.__LOAD_ON_PRELOAD or {}) do
      if obj.Image and obj.Image:find(pat, 1, true) then
        loadOnPreload = true
      end
    end
    if loadOnPreload then
      obj._props.IsLoaded = true
      local sig = obj._signals["IsLoaded"]
      if sig then sig:Fire() end
      status = Enum.AssetFetchStatus.Success
    elseif obj.IsLoaded then
      status = Enum.AssetFetchStatus.Success
    end
    for _, pat in ipairs(_G.__PRELOAD_FAIL_PATTERNS or {}) do
      if obj.Image and obj.Image:find(pat, 1, true) then
        status = Enum.AssetFetchStatus.Failure
      end
    end
    if callback then callback(obj.Image, status) end
  end
end
services.TweenService = {}
function services.TweenService:Create(obj, _, props)
  local tween = { Completed = newSignal(), _obj = obj, _props = props,
    _done = false }
  function tween:Play()
    if _G.__DEFER then
      self._start = {}
      for k in pairs(self._props) do self._start[k] = self._obj[k] end
      table.insert(pendingTweens, self)
    else
      self:_finish("Completed")
    end
  end
  function tween:_finish(state)
    if self._done then return end
    self._done = true
    if state == "Completed" then
      for k, v in pairs(self._props) do self._obj[k] = v end
    end
    self.Completed:Fire(state)
  end
  function tween:Cancel() self:_finish("Cancelled") end
  return tween
end
function stepTweens(alpha)
  for _, t in ipairs(pendingTweens) do
    if not t._done then
      for k, v in pairs(t._props) do
        local a = t._start and t._start[k]
        if type(v) == "table" and v.X and a and a.X then
          t._obj[k] = UDim2.new(
            a.X.Scale + (v.X.Scale - a.X.Scale) * alpha,
            a.X.Offset + (v.X.Offset - a.X.Offset) * alpha,
            a.Y.Scale + (v.Y.Scale - a.Y.Scale) * alpha,
            a.Y.Offset + (v.Y.Offset - a.Y.Offset) * alpha)
        end
      end
    end
  end
end
function completeTweens()
  local queue = {}
  for _, t in ipairs(pendingTweens) do table.insert(queue, t) end
  for i = #pendingTweens, 1, -1 do pendingTweens[i] = nil end
  for _, t in ipairs(queue) do t:_finish("Completed") end
end
services.UserInputService = {
  InputBegan = newSignal(), InputChanged = newSignal(),
  InputEnded = newSignal(), WindowFocusReleased = newSignal(),
  TouchEnabled = true, KeyboardEnabled = false,
  MouseEnabled = false, GamepadEnabled = false,
  PreferredInput = Enum.PreferredInput.Touch,
}
services.TextService = {}
function services.TextService:GetTextSize(text)
  local lines = math.max(1, math.ceil(#tostring(text) / 34))
  return Vector2.new(120, lines * 14)
end
services.GuiService = {}
function services.GuiService:GetGuiInset()
  return Vector2.new(0, 36), Vector2.new(0, 0)
end
function services.GuiService:GetScreenResolution()
  return Vector2.new(1280, 720)
end
local sinkBinds = {}
_G.__sinkBinds = sinkBinds
services.ContextActionService = {
  BindActionAtPriority = function(_, name, _, _, _, ...)
    sinkBinds[name] = { ... }
  end,
  UnbindAction = function(_, name) sinkBinds[name] = nil end,
}
function sinkCount()
  local n = 0
  for _ in pairs(sinkBinds) do n = n + 1 end
  return n
end
game = { PlaceId = 123456, GameId = 654321,
  JobId = "abcdef12-3456-7890-abcd-ef1234567890" }
function game:GetService(name) return services[name] end
_G.__services = services
_G.__playerGui = playerGui
"""

HELPERS = r"""
function find(parent, name)
  for _, c in ipairs(parent:GetChildren()) do
    if c.Name == name then return c end
    local found = find(c, name)
    if found then return found end
  end
  return nil
end
function findAll(parent, name, out)
  out = out or {}
  for _, c in ipairs(parent:GetChildren()) do
    if c.Name == name then table.insert(out, c) end
    findAll(c, name, out)
  end
  return out
end
function loadBot()
  local Bot = assert(loadstring(SOURCE))()
  assert(Bot, "Bot não retornou")
  return Bot
end
function guiOf()
  local gui = __playerGui:FindFirstChild("BotUI")
  assert(gui, "ScreenGui não criada")
  return gui
end
function rootOf(gui) return find(gui, "Root") end
function posOf(root) return root.Position.X.Offset, root.Position.Y.Offset end
function sizeOf(root) return root.Size.X.Offset, root.Size.Y.Offset end
function touch(x, y)
  return { UserInputType = Enum.UserInputType.Touch,
    Position = Vector2.new(x, y) }
end
-- tap curto de verdade: InputBegan + Activated na mesma posição
function tapBtn(button)
  local input = touch(10, 10)
  button.InputBegan:Fire(input)
  button.Activated:Fire(input)
end
function rectOf(obj)
  local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
  return pos.X, pos.Y, size.X, size.Y
end
function centerOf(obj)
  local x, y, w, h = rectOf(obj)
  return x + w / 2, y + h / 2
end
local GUI_CLASSES = { Frame=true, TextLabel=true, ImageLabel=true,
  TextButton=true, ImageButton=true, ScrollingFrame=true }
function descendantsOf(rootObj, out, depth)
  out = out or {}
  depth = depth or 0
  for _, c in ipairs(rootObj:GetChildren()) do
    table.insert(out, { obj = c, depth = depth + 1 })
    descendantsOf(c, out, depth + 1)
  end
  return out
end
function visibleChain(obj)
  local cur = obj
  while cur do
    if cur.Visible == false then return false end
    cur = cur.Parent
  end
  return true
end
function hitTest(gui, x, y)
  local stack = {}
  for _, entry in ipairs(descendantsOf(gui)) do
    local obj = entry.obj
    if GUI_CLASSES[obj.ClassName] and visibleChain(obj) then
      local rx, ry, rw, rh = rectOf(obj)
      if rw > 0 and rh > 0 and x >= rx and x < rx + rw
        and y >= ry and y < ry + rh then
        local clipped = false
        local anc = obj.Parent
        while anc and anc ~= gui do
          if anc.ClipsDescendants then
            local ax, ay, aw, ah = rectOf(anc)
            if x < ax or x >= ax + aw or y < ay or y >= ay + ah then
              clipped = true break
            end
          end
          anc = anc.Parent
        end
        if not clipped then
          table.insert(stack, { obj = obj, depth = entry.depth })
        end
      end
    end
  end
  table.sort(stack, function(a, b)
    local za, zb = a.obj.ZIndex or 1, b.obj.ZIndex or 1
    if za ~= zb then return za > zb end
    if a.depth ~= b.depth then return a.depth > b.depth end
    return (a.obj._seq or 0) > (b.obj._seq or 0)
  end)
  return stack
end
function ancestorList(obj)
  local cur = obj.Parent
  while cur do
    if cur.ClassName == "ScrollingFrame" then return cur end
    cur = cur.Parent
  end
  return nil
end
function panList(list, dy)
  local maxY = math.max(0,
    list.CanvasSize.Y.Offset - list.AbsoluteSize.Y)
  local target = math.clamp(list.CanvasPosition.Y - dy, 0, maxY)
  list.CanvasPosition = Vector2.new(0, target)
  return target
end
-- Gesto touch simulado com a arbitragem assumida: passivo não sinka,
-- lista sinka e rola; botão com arrasto rola a lista ancestral sem
-- Activated; tap curto dispara Activated uma vez; slider usa os
-- handlers reais do código (trava de direção).
function touchGesture(gui, x, y, dx, dy)
  local stack = hitTest(gui, x, y)
  local sinker = nil
  for _, entry in ipairs(stack) do
    if entry.obj.Active then sinker = entry.obj break end
  end
  local result = { sinker = sinker, panned = false, activated = false }
  if not sinker then return result end
  if sinker.ClassName == "TextButton"
    or sinker.ClassName == "ImageButton" then
    local input = touch(x, y)
    sinker.InputBegan:Fire(input)
    for step = 1, 5 do
      input.Position = Vector2.new(x + dx * step / 5, y + dy * step / 5)
      __services.UserInputService.InputChanged:Fire(input)
    end
    __services.UserInputService.InputEnded:Fire(input)
    if sinker.Name == "SliderHit" then
      result.sliderHandled = true
      return result
    end
    if math.sqrt(dx * dx + dy * dy) <= 16 then
      sinker.Activated:Fire(touch(x + dx, y + dy))
      result.activated = true
    else
      local list = ancestorList(sinker)
      if list then
        panList(list, dy)
        result.panned = true
        result.pannedList = list
      end
    end
  elseif sinker.ClassName == "ScrollingFrame" then
    panList(sinker, dy)
    result.panned = true
    result.pannedList = sinker
  end
  return result
end
function iconColors(holder)
  local colors = {}
  for _, part in ipairs(holder:GetChildren()) do
    local strokeChild = nil
    for _, c in ipairs(part:GetChildren()) do
      if c.ClassName == "UIStroke" then strokeChild = c end
    end
    if strokeChild and part.BackgroundTransparency == 1 then
      table.insert(colors, strokeChild.Color)
    else
      table.insert(colors, part.BackgroundColor3)
    end
    assert(part.Active == false, "peça de ícone Active=true")
  end
  return colors
end
function sameColor(a, b)
  return a and b and a[1] == b[1] and a[2] == b[2] and a[3] == b[3]
end
function touchMove(owner, x, y)
  owner.Position = Vector2.new(x, y)
  __services.UserInputService.InputChanged:Fire(owner)
end
function touchEnd(owner)
  __services.UserInputService.InputEnded:Fire(owner)
end
function approx(a, b, tol) return math.abs(a - b) <= (tol or 1) end
function connectedCount(signal)
  local n = 0
  for _, c in ipairs(signal._conns) do
    if c.connected then n = n + 1 end
  end
  return n
end
"""

GEOMETRY = r"""
local vpW, vpH = VP_W, VP_H
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local maximizeBtn = find(gui, "Maximize")
local minimizeBtn = find(gui, "Minimize")
local floatBtn = find(gui, "BotFloatButton")
local sidebar = find(gui, "Sidebar")
local list = find(gui, "List")
assert(root and maximizeBtn and floatBtn and list, "peças da UI faltando")
assert(gui.IgnoreGuiInset == false, "IgnoreGuiInset deveria ser false")
assert(gui.ScreenInsets == Enum.ScreenInsets.CoreUISafeInsets,
  "ScreenInsets deveria ser CoreUISafeInsets")
assert(root.Visible == true, "janela deveria nascer visível")
assert(floatBtn.Visible == false, "flutuante deveria sumir com janela visível (scroll)")

local beforeX, beforeY = posOf(root)
local beforeW, beforeH = sizeOf(root)

tapBtn(maximizeBtn)
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(y >= 12, "maximizado: topo colado y=" .. y)
assert(x >= 12, "maximizado: esquerda colada x=" .. x)
assert(x + w <= vpW - 12 + 0.01, "maximizado: direita colada")
assert(y + h <= vpH - 12 + 0.01, "maximizado: baixo colado")
assert(w <= 1140 and h <= 720, "maximizado sem teto: " .. w .. "x" .. h)
assert(floatBtn.Visible == false, "flutuante deveria sumir maximizado")
local contentW = list.Size.X.Offset
assert(contentW <= 926, "grade de conteúdo estourou: " .. contentW)
assert(contentW >= 200, "coluna de conteúdo pequena demais: " .. contentW)
local sidebarW = sidebar.Size.X.Offset
assert(sidebarW >= 72 and sidebarW <= 216, "sidebar fora da faixa: " .. sidebarW)
print(string.format("MAX vp=%dx%d pos=%.0f,%.0f size=%.0fx%.0f sidebar=%d content=%d",
  vpW, vpH, x, y, w, h, sidebarW, contentW))

_G.__BotToggle()
assert(root.Visible == false, "janela deveria esconder")
assert(floatBtn.Visible == true, "flutuante deveria voltar escondido")
_G.__BotToggle()
assert(root.Visible == true, "janela deveria voltar")
assert(floatBtn.Visible == false, "flutuante deveria sumir de novo")

-- girar maximizado acompanha sem colar; voltar e restaurar exato
gui:SetAbsoluteSizeForTest(Vector2.new(vpH, vpW))
local rx, ry = posOf(root)
local rw, rh = sizeOf(root)
assert(ry >= 12 and rx >= 12 and rx + rw <= vpH - 11 and ry + rh <= vpW - 11,
  "após girar, maximizado colou nas bordas")
gui:SetAbsoluteSizeForTest(Vector2.new(vpW, vpH))

tapBtn(maximizeBtn)
local ax, ay = posOf(root)
local aw, ah = sizeOf(root)
assert(ax == beforeX and ay == beforeY,
  string.format("restaurar moveu: %.0f,%.0f -> %.0f,%.0f", beforeX, beforeY, ax, ay))
assert(aw == beforeW and ah == beforeH, "restaurar mudou o tamanho")
assert(floatBtn.Visible == false, "flutuante deveria seguir escondido ao restaurar")

tapBtn(minimizeBtn)
local mx, my = posOf(root)
assert(mx == ax and my == ay, "minimizar moveu a janela")
tapBtn(minimizeBtn)
local nx, ny = posOf(root)
assert(nx == ax and ny == ay, "voltar do minimizado moveu a janela")

-- redimensionar pelo canto (mouse): tamanho muda, posição não
local handle = find(gui, "ResizeHandle")
local input = { UserInputType = Enum.UserInputType.MouseButton1,
  Position = Vector2.new(500, 300) }
handle.InputBegan:Fire(input)
__services.UserInputService.InputChanged:Fire({
  UserInputType = Enum.UserInputType.MouseMovement,
  Position = Vector2.new(560, 340) })
__services.UserInputService.InputEnded:Fire(input)
local ex, ey = posOf(root)
local ew, eh = sizeOf(root)
assert(ex == ax and ey == ay, "redimensionar moveu a janela")
local expectW = math.min(aw + 55, vpW - math.max(ax, 0) - 8) -- delta - limiar 6px
local expectH = math.max(math.min(240, vpH - 16),
  math.min(ah + 37, vpH - math.max(ay, 0) - 8))
assert(ew == expectW and eh == expectH,
  string.format("resize errado: %dx%d -> %dx%d", aw, ah, ew, eh))
assert(sinkCount() == 0, "sink vazou após resize")
print("OK vp=" .. vpW .. "x" .. vpH)
"""

ROTATION = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local maximizeBtn = find(gui, "Maximize")
local minimizeBtn = find(gui, "Minimize")
local body = find(gui, "Body")

local function assertInside(vpW, vpH, label)
  local x, y = posOf(root)
  local w, h = sizeOf(root)
  assert(x >= -1 and y >= -1 and x + w <= vpW + 1 and y + h <= vpH + 1,
    string.format("%s fora da tela: pos=%.0f,%.0f size=%.0fx%.0f vp=%dx%d",
      label, x, y, w, h, vpW, vpH))
end

-- normal girando
gui:SetAbsoluteSizeForTest(Vector2.new(700, 1000))
assertInside(700, 1000, "normal girado")
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))

-- minimizado girando: posição não pula pra cima, altura de título
tapBtn(minimizeBtn)
local _, minY = posOf(root)
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
local _, minY2 = posOf(root)
assert(minY2 == minY, "girar minimizado moveu a janela")
local _, minH = sizeOf(root)
assert(minH == 43, "minimizado deveria ter altura de título: " .. minH)
tapBtn(minimizeBtn)
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))

-- minimizado + maximizado girando (achado 1)
tapBtn(maximizeBtn)
tapBtn(minimizeBtn)
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
assertInside(684, 1280, "min+max girado")
local mmW, mmH = sizeOf(root)
assert(mmH == 45, -- titlebar Amplo-baixo 44+1
   "min+max girado: altura deveria ser título, veio " .. mmH)
assert(mmW == 684 - 24, "min+max girado: largura deveria acompanhar, veio " .. mmW)
assert(body.Visible == false, "min+max: body deveria estar escondido")
-- voltar do minimizado já na tela girada: altura maximizada nova
tapBtn(minimizeBtn)
local _, fullH = sizeOf(root)
assert(fullH == 720, "voltar do min+max girado: altura " .. fullH)
assertInside(684, 1280, "max girado após voltar")
tapBtn(maximizeBtn)
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))

-- escondido girando (achado 3): mostrar já dentro da tela nova
Bot:Toggle()
assert(root.Visible == false, "deveria estar escondido")
gui:SetAbsoluteSizeForTest(Vector2.new(480, 800))
Bot:Toggle()
assert(root.Visible == true, "deveria voltar")
assertInside(480, 800, "escondido girado ao mostrar")

-- escondido maximizado girando
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))
tapBtn(maximizeBtn)
Bot:Toggle()
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
Bot:Toggle()
assertInside(684, 1280, "escondido maximizado girado")
local fx, fy = posOf(root)
assert(fx >= 12 and fy >= 12, "maximizado girado colou na borda")
print("ROTATION OK")
"""

SMALL_VIEWPORT = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(w <= VP_W - 16 + 0.01, "janela estourou a margem: " .. w)
assert(h <= VP_H - 16 + 0.01, "janela estourou a altura: " .. h)
assert(x >= 0 and y >= 0 and x + w <= VP_W and y + h <= VP_H,
  "janela fora da tela pequena")
tapBtn(find(gui, "Maximize"))
x, y = posOf(root)
w, h = sizeOf(root)
assert(x >= 4 and y >= 4 and x + w <= VP_W - 4 + 0.01
  and y + h <= VP_H - 4 + 0.01,
  string.format("maximizado em tela pequena estourou: %.0f,%.0f %.0fx%.0f", x, y, w, h))
local sidebarW = find(gui, "Sidebar").Size.X.Offset
assert(sidebarW < w, "sidebar tomou a janela inteira")
local holder = find(gui, "Toasts")
assert(holder.Size.X.Offset <= VP_W - 16,
  "toast holder estourou: " .. holder.Size.X.Offset)
Bot:Notify("Teste", "mensagem")
local toast = find(gui, "Toast")
assert(toast and toast.Active == false, "toast deveria ser Active=false")
print("SMALL OK vp=" .. VP_W .. "x" .. VP_H)
"""

MULTITOUCH = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local dragArea = find(gui, "DragArea")
local startX, startY = posOf(root)

-- dois dedos no mesmo handle: o segundo é ignorado (achados 11/12)
local finger1 = touch(300, 200)
local finger2 = touch(320, 220)
dragArea.InputBegan:Fire(finger1)
assert(sinkCount() == 1, "sink deveria estar ativo")
local sinkTypes = {}
for _, types in pairs(__sinkBinds) do
  for _, t in ipairs(types) do sinkTypes[t] = true end
end
assert(sinkTypes[Enum.UserInputType.MouseButton2]
  and sinkTypes[Enum.UserInputType.MouseWheel]
  and sinkTypes[Enum.UserInputType.Touch],
  "sink deveria incluir botão direito e roda do mouse")
dragArea.InputBegan:Fire(finger2)
touchMove(finger2, 500, 400)
local x, y = posOf(root)
assert(x == startX and y == startY, "segundo dedo moveu a janela")
touchEnd(finger2)
assert(sinkCount() == 1, "segundo dedo encerrou o drag do dono")
touchMove(finger1, 360, 240)
x, y = posOf(root)
assert(x == startX + 60 and y == startY + 40, "dedo dono não moveu")
touchEnd(finger1)
assert(sinkCount() == 0, "sink vazou após multi-touch")

-- resize multi-touch: sink volta a zero
local handle = find(gui, "ResizeHandle")
local w0, h0 = sizeOf(root)
local r1, r2 = touch(800, 500), touch(810, 510)
handle.InputBegan:Fire(r1)
handle.InputBegan:Fire(r2)
touchMove(r2, 900, 600)
local w1, h1 = sizeOf(root)
assert(w1 == w0 and h1 == h0, "segundo dedo redimensionou")
touchEnd(r2)
touchMove(r1, 860, 540)
w1, h1 = sizeOf(root)
assert(w1 == w0 + 55 and h1 == h0 + 37, "dono não redimensionou (delta-limiar)")
touchEnd(r1)
assert(sinkCount() == 0, "sink vazou após resize multi-touch")

-- perder o foco encerra drag e sink (H1)
sleepReal(0.4) -- fora da janela de toque duplo do título
local f1 = touch(300, 200)
local px, py = posOf(root)
dragArea.InputBegan:Fire(f1)
assert(sinkCount() == 1, "sink deveria ativar no drag")
__services.UserInputService.WindowFocusReleased:Fire()
assert(sinkCount() == 0, "foco perdido não soltou o sink")
touchMove(f1, 500, 400)
x, y = posOf(root)
assert(x == px and y == py, "drag continuou após perder o foco")
print("MULTITOUCH OK")
"""

SLIDER_OWNER = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local tab = Bot:CreateTab("Teste")
local lastValue = nil
local slider = tab:AddSlider("Decimal", 0, 1, 0.5,
  function(v) lastValue = v end, 0.1)
assert(slider.Get() == 0.5, "default decimal errado")
slider.Set(0.26)
assert(approx(slider.Get(), 0.3, 0.001), "snap decimal errado: " .. slider.Get())
slider:Set(0.44, true)
assert(approx(slider.Get(), 0.4, 0.001) and approx(lastValue, 0.4, 0.001),
  "Set com ':'/callback errado")
slider.Set(nil)
assert(approx(slider.Get(), 0.4, 0.001), "Set(nil) mexeu no valor")
local foundLabel = false
for _, label in ipairs(findAll(gui, "SliderValue")) do
  if label.Text == "0.4" then foundLabel = true end
end
assert(foundLabel, "label decimal 0.4 não encontrado")

-- validação: min>max, default nil, opts tabela
local s2 = tab:AddSlider("Invertido", 100, 0, nil, function() end)
assert(s2.Get() == 0, "min>max deveria trocar e default=min")
local s3 = tab:AddSlider("Opts", 0, 2, 1, function() end,
  { Step = 0.05, Decimals = 2 })
s3.Set(1.234)
assert(approx(s3.Get(), 1.25, 0.001), "step via opts errado: " .. s3.Get())
local s4 = tab:AddSlider("Quebrado", "x", nil, 0/0, function() end)
assert(s4.Get() >= 0 and s4.Get() <= 100, "slider inválido quebrou")

-- toggle aceita '.' e ':'
local toggle = tab:AddToggle("Liga", false, function() end)
toggle.Set(true)
assert(toggle.Get() == true, "toggle.Set '.' falhou")
toggle:Set(false)
assert(toggle:Get() == false, "toggle:Set ':' falhou")
toggle.Set(nil)
assert(toggle.Get() == false, "toggle Set(nil) mexeu")

-- label longo quebra e card cresce
local before = #findAll(gui, "CardLabel")
tab:AddToggle("Um texto bem longo de toggle que não cabe numa linha só", false)
local labels = findAll(gui, "CardLabel")
local longLabel = labels[#labels]
assert(longLabel.TextWrapped == true, "label deveria quebrar linha")
assert(longLabel.Parent.Size.Y.Offset > 40, "card longo não cresceu")

-- trava de direção + dono: began não captura; horizontal captura
local hits = findAll(gui, "SliderHit")
local tracks = findAll(gui, "SliderTrack")
local hit, track = hits[3], tracks[3] -- módulos, settings, decimal
track:SetAbsoluteSizeForTest(Vector2.new(200, 6))
track:SetAbsolutePositionForTest(Vector2.new(100, 0))
slider.Set(0)
local f1, f2 = touch(150, 0), touch(280, 0)
hit.InputBegan:Fire(f1)
assert(slider.Get() == 0, "InputBegan do slider não deveria capturar")
assert(sinkCount() == 0, "sink não deveria ligar antes da direção")
touchMove(f1, 160, 0) -- dx=10 > 8: captura e aplica (160 -> 0.3)
assert(approx(slider.Get(), 0.3, 0.001), "captura horizontal: " .. slider.Get())
assert(sinkCount() == 1, "sink deveria ligar na captura")
hit.InputBegan:Fire(f2)
touchMove(f2, 100, 0)
assert(approx(slider.Get(), 0.3, 0.001), "segundo dedo moveu o slider")
touchEnd(f2)
assert(sinkCount() == 1, "segundo dedo encerrou o slider")
touchMove(f1, 300, 0)
assert(approx(slider.Get(), 1, 0.001), "dono não moveu o slider até o fim")
touchEnd(f1)
assert(sinkCount() == 0, "sink vazou após slider")
-- tap aplica no release
local tap = touch(180, 0)
hit.InputBegan:Fire(tap)
assert(approx(slider.Get(), 1, 0.001), "tap aplicou antes do release")
touchEnd(tap)
assert(approx(slider.Get(), 0.4, 0.001), "tap no release: " .. slider.Get())
assert(sinkCount() == 0, "sink vazou após tap do slider")
print("SLIDER OK")
"""

SPAM_TABS_TOAST = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local startX, startY = posOf(root)
for _ = 1, 5 do
  Bot:Toggle()
  Bot:Toggle()
end
local x, y = posOf(root)
assert(root.Visible == true, "spam terminou escondido")
assert(x == startX and y == startY,
  string.format("spam derivou a janela: %.0f,%.0f -> %.0f,%.0f", startX, startY, x, y))

-- muitas abas: sidebar rola
for i = 1, 12 do Bot:CreateTab("Aba " .. i) end
local sidebarList = find(gui, "SidebarList")
assert(sidebarList.ClassName == "ScrollingFrame",
  "sidebar deveria ser ScrollingFrame, veio " .. tostring(sidebarList.ClassName))
assert(sidebarList.CanvasSize.Y.Offset >= 12 * 44,
  "canvas da sidebar não cresceu: " .. sidebarList.CanvasSize.Y.Offset)

-- Notify defensivo
Bot:Notify(nil, nil)
Bot.Notify("Dot", "sem dois pontos")
local long = string.rep("palavra ", 80)
Bot:Notify("Longo", long)
local messages = findAll(gui, "ToastMessage")
local last = messages[#messages]
assert(#last.Text <= 240, "mensagem longa não truncou: " .. #last.Text)
assert(last.Text:sub(-3) == "…" or #last.Text < #long,
  "mensagem longa sem reticências")

-- toast não expira escondido; expira visível
Bot:Toggle()
local countHidden = #findAll(gui, "Toast")
runDelaySteps(30)
assert(#findAll(gui, "Toast") == countHidden,
  "toast expirou com a janela escondida")
Bot:Toggle()
runDelaySteps(40)
assert(#findAll(gui, "Toast") == 0, "toast não expirou visível")
print("SPAM/TABS/TOAST OK")
"""

REEXEC = r"""
local Bot1 = loadBot()
runDelays()
local gui1 = guiOf()
local cleanup1 = _G.__BotUICleanup
local toggle1 = _G.__BotToggle
assert(cleanup1 and toggle1, "ambiente não publicado")

-- reexecutar: uma gui só, cópia velha morta
local Bot2 = loadBot()
runDelays()
local count = 0
for _, c in ipairs(__playerGui:GetChildren()) do
  if c.Name == "BotUI" then count = count + 1 end
end
assert(count == 1, "re-execução deixou " .. count .. " guis")
local gui2 = guiOf()
assert(gui2 ~= gui1, "gui nova deveria ser outra")
local toastsBefore = #findAll(gui2, "Toast")
Bot1:Notify("Velho", "não deveria aparecer")
Bot1:CreateTab("Velha")
assert(#findAll(gui2, "Toast") == toastsBefore, "API da cópia velha agiu")
assert(not find(gui2, "VelhaTab"), "aba da cópia velha apareceu")

-- cleanup velho de novo não apaga a cópia nova (achado 26)
cleanup1()
assert(guiOf() == gui2, "cleanup velho destruiu a gui nova")
assert(_G.__BotToggle ~= toggle1 and _G.__BotToggle ~= nil,
  "cleanup velho apagou o toggle novo")
local root2 = rootOf(gui2)
_G.__BotToggle()
assert(root2.Visible == false, "toggle novo não escondeu")
_G.__BotToggle()
assert(root2.Visible == true, "toggle novo não mostrou")

-- fechar + reexecutar
Bot2:Close()
assert(__playerGui:FindFirstChild("BotUI") == nil, "fechar não destruiu a gui")
assert(Bot2:CreateTab("Depois") == nil, "API após fechar deveria ser no-op")
Bot2:Notify("Depois", "nada")
local Bot3 = loadBot()
runDelays()
local gui3 = guiOf()
assert(rootOf(gui3).Visible == true, "cópia pós-fechar não apareceu")
_G.__BotToggle()
assert(rootOf(gui3).Visible == false, "toggle pós-fechar não funciona")
print("REEXEC OK")
"""

DRAG_MAX = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local dragArea = find(gui, "DragArea")
local maximizeBtn = find(gui, "Maximize")
local minimizeBtn = find(gui, "Minimize")
local body = find(gui, "Body")
local savedW, savedH = sizeOf(root)

-- sair do maximizado arrastando ancora no ponto agarrado (achado 7)
tapBtn(maximizeBtn)
local mx, my = posOf(root)
local mw = sizeOf(root)
local grabX = mx + mw * 0.75
local finger = touch(grabX, my + 20)
dragArea.InputBegan:Fire(finger)
touchMove(finger, grabX + 40, my + 60)
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(w == savedW and h == savedH, "arrastar maximizado não restaurou tamanho")
assert(approx(x, grabX + 40 - 0.75 * savedW, 1),
  string.format("âncora proporcional errada: x=%.0f esperado=%.0f",
    x, grabX + 40 - 0.75 * savedW))
touchEnd(finger)
assert(sinkCount() == 0, "sink vazou")

-- minimizado+maximizado arrastando mantém altura de título (achado 4)
tapBtn(maximizeBtn)
tapBtn(minimizeBtn)
sleepReal(0.4) -- fora da janela de toque duplo do arrasto anterior
local mmx, mmy = posOf(root)
local f2 = touch(mmx + 100, mmy + 20)
dragArea.InputBegan:Fire(f2)
touchMove(f2, mmx + 160, mmy + 80)
local w2, h2 = sizeOf(root)
assert(h2 == 45, "drag min+max restaurou altura sem body: " .. h2)
assert(body.Visible == false, "drag min+max mostrou o body")
touchEnd(f2)
tapBtn(minimizeBtn)
local _, h3 = sizeOf(root)
assert(h3 == savedH, "voltar do minimizado após drag: altura " .. h3)
assert(body.Visible == true, "body deveria voltar")

-- toque duplo no título (Touch) maximiza (achado 17)
sleepReal(0.4)
local tx, ty = posOf(root)
local t1 = touch(tx + 50, ty + 20)
dragArea.InputBegan:Fire(t1) touchEnd(t1)
local t2 = touch(tx + 50, ty + 20)
dragArea.InputBegan:Fire(t2) touchEnd(t2)
local dw = sizeOf(root)
assert(dw > savedW, "toque duplo Touch não maximizou")
tapBtn(maximizeBtn)

-- toque duplo no canto: cancela resize, terceiro toque não redispara (16)
local handle = find(gui, "ResizeHandle")
local c1 = touch(900, 600)
handle.InputBegan:Fire(c1) touchEnd(c1)
local c2 = touch(900, 600)
handle.InputBegan:Fire(c2)
assert(sinkCount() == 0, "toque duplo no canto não cancelou o resize")
touchEnd(c2)
local defW, defH = sizeOf(root)
local c3 = touch(900, 600)
handle.InputBegan:Fire(c3)
touchMove(c3, 960, 640)
local w4, h4 = sizeOf(root)
assert(w4 == defW + 55 and h4 == defH + 37,
  "terceiro toque redisparou o tamanho padrão em vez de redimensionar")
touchEnd(c3)
assert(sinkCount() == 0, "sink vazou no canto")
print("DRAG-MAX OK")
"""

RESTORE_SHRUNK = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
tapBtn(find(gui, "Maximize"))
-- tela encolhe maximizado; restaurar limita pelo espaço restante (6)
gui:SetAbsoluteSizeForTest(Vector2.new(800, 600))
tapBtn(find(gui, "Maximize"))
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(x + w <= 800 - 8 + 0.01,
  string.format("restaurar pendurou na direita: %.0f+%.0f", x, w))
assert(y + h <= 600 - 8 + 0.01,
  string.format("restaurar pendurou embaixo: %.0f+%.0f", y, h))
print("RESTORE-SHRUNK OK")
"""

DEFERRED = r"""
-- tweens adiados: animação em andamento de verdade
local Bot = loadBot()
stepTasks()       -- abertura sai do wait e cria o tween
completeTweens()  -- abertura termina
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local maximizeBtn = find(gui, "Maximize")

-- girar durante a animação de maximizar: reaplica ao fim (achado 2)
tapBtn(maximizeBtn)
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
completeTweens()
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(x >= 12 and y >= 12 and x + w <= 684 - 12 + 0.01
  and y + h <= 1280 - 12 + 0.01,
  string.format("girar durante animação não reaplicou: %.0f,%.0f %.0fx%.0f", x, y, w, h))
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))
completeTweens()

-- resize durante a animação de restaurar assume e o tween não vence (14)
tapBtn(maximizeBtn) -- começa a restaurar (tween pendente)
local handle = find(gui, "ResizeHandle")
local finger = touch(900, 500)
handle.InputBegan:Fire(finger)
local w0, h0 = sizeOf(root)
touchMove(finger, 840, 460)
local w1, h1 = sizeOf(root)
assert(w1 == w0 - 55 and h1 == h0 - 37, "resize durante animação não assumiu")
touchEnd(finger)
completeTweens()
local w2, h2 = sizeOf(root)
assert(w2 == w1 and h2 == h1, "tween cancelado venceu o resize")
assert(sinkCount() == 0, "sink vazou")
print("DEFERRED OK")
"""

DEFERRED_OPENING = r"""
local Bot = loadBot()
local gui = guiOf()
local root = rootOf(gui)
-- esconder durante a abertura; failsafe não pode forçar de volta (8)
Bot:Toggle()
completeTweens()
runDelays() -- failsafe dispara aqui
assert(root.Visible == false, "failsafe forçou visibilidade contra o usuário")
Bot:Toggle()
completeTweens()
assert(root.Visible == true, "mostrar depois da abertura falhou")
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(x >= 0 and y >= 0 and x + w <= 1280 and y + h <= 684,
  "janela fora da tela após abertura interrompida")
print("DEFERRED-OPENING OK")
"""

PROFILE = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
assert(root.Visible == true, "perfil: janela não nasceu visível")
Bot:Notify("Perfil", "ok")
assert(find(gui, "Toast"), "perfil: toast não apareceu")
print("PROFILE OK")
"""

DASHBOARD = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)

-- abas com ícone desenhado + nome (botão sem texto, label separada)
for _, name in ipairs({ "Início", "Módulos", "Configurações" }) do
  local button = find(gui, name .. "Tab")
  assert(button, "aba faltando: " .. name)
  assert(button.Text == "", "texto da aba deveria estar no label: " .. name)
  local label = find(button, "TabLabel")
  assert(label and label.Text == name, "label da aba errado: " .. name)
  local icon = find(button, "TabIcon")
  assert(icon and #icon:GetChildren() >= 3,
    "ícone da aba sem peças desenhadas: " .. name)
end
-- API de aba com ícone (posicional e tabela)
Bot:CreateTab("Extra", "settings")
Bot.CreateTab({ Name = "Outra", Icon = "home" })
assert(find(find(gui, "ExtraTab"), "TabLabel").Text == "Extra")
assert(#find(find(gui, "OutraTab"), "TabIcon"):GetChildren() >= 3)

-- perfil / mapa / sistema preenchidos
assert(find(gui, "DisplayName").Text == "Enzo Apelido")
assert(find(gui, "Nickname").Text == "@enzo_nick")
assert(find(gui, "UserIdValue").Text == "UserId: 999")
assert(find(gui, "AvatarImage").Image == "thumb-content-async",
  "avatar assíncrono não aplicou: " .. tostring(find(gui, "AvatarImage").Image))
assert(find(gui, "AvatarInitial").Text == "E")
assert(find(gui, "MapName").Text == "Mapa de Teste")
assert(find(gui, "PlaceIdValue").Text == "123456")
assert(find(gui, "PlayersValue").Text == "7 / 12",
  "jogadores: " .. find(gui, "PlayersValue").Text)
assert(find(gui, "JobChipText").Text:find("abcdef12", 1, true),
  "jobId curto no chip: " .. find(gui, "JobChipText").Text)
assert(find(gui, "MapChipText").Text == "MAPA ATUAL", "chip do mapa")
local cover = find(gui, "MapCover")
assert(cover.Image == "rbxthumb://type=GameThumbnail&id=654321&w=768&h=432",
  "capa deveria ser GameThumbnail do GameId: " .. tostring(cover.Image))
assert(cover.ScaleType == Enum.ScaleType.Crop, "capa sem Crop")
assert(cover.ImageTransparency == 0, "capa não fez fade-in")
assert(find(gui, "CoverPlaceholder").Visible == false,
  "placeholder deveria sumir com capa carregada")
assert(find(gui, "MapName").Parent.Name == "MapBanner",
  "nome do mapa deveria estar sobre a capa")
assert(find(gui, "ExecutorValue").Text == "Delta 2.0",
  "executor: " .. find(gui, "ExecutorValue").Text)
assert(find(gui, "PlatformValue").Text == "Toque (mobile)",
  "plataforma: " .. find(gui, "PlatformValue").Text)
assert(find(gui, "BotVersionValue").Text == "v0.7.0")
assert(find(gui, "SessionValue").Text:match("^%d%d:%d%d$"),
  "sessão: " .. find(gui, "SessionValue").Text)
assert(find(gui, "PingValue").Text == "42 ms",
  "ping inicial: " .. find(gui, "PingValue").Text)

-- FPS ao vivo: 30 frames de 1/60 numa janela de tick = 60
local renderStepped = __services.RunService.RenderStepped
assert(connectedCount(renderStepped) == 1, "RenderStepped deveria estar ligado")
for _ = 1, 30 do renderStepped:Fire(1 / 60) end
runDelays()
assert(find(gui, "FpsValue").Text == "60",
  "fps: " .. find(gui, "FpsValue").Text)

-- trocar de aba pausa: desconecta e ping não atualiza
tapBtn(find(gui, "MódulosTab"))
assert(connectedCount(renderStepped) == 0,
  "RenderStepped deveria desconectar fora do Início")
_G.__PING_SECONDS = 0.099
runDelaySteps(3)
assert(find(gui, "PingValue").Text == "42 ms",
  "ping atualizou fora da aba: " .. find(gui, "PingValue").Text)
tapBtn(find(gui, "InícioTab"))
assert(connectedCount(renderStepped) == 1, "RenderStepped deveria religar")
runDelays()
assert(find(gui, "PingValue").Text == "99 ms",
  "ping ao voltar: " .. find(gui, "PingValue").Text)

-- minimizar e esconder também pausam; voltar religa
tapBtn(find(gui, "Minimize"))
assert(connectedCount(renderStepped) == 0, "minimizado deveria pausar")
tapBtn(find(gui, "Minimize"))
assert(connectedCount(renderStepped) == 1, "voltar deveria religar")
Bot:Toggle()
assert(connectedCount(renderStepped) == 0, "escondido deveria pausar")
Bot:Toggle()
assert(connectedCount(renderStepped) == 1, "mostrar deveria religar")

-- FPS velho não mistura ao voltar da pausa (A8)
tapBtn(find(gui, "MódulosTab"))
tapBtn(find(gui, "InícioTab"))
for _ = 1, 30 do renderStepped:Fire(1 / 30) end
runDelays()
assert(find(gui, "FpsValue").Text == "30",
  "fps misturou valor de antes da pausa: " .. find(gui, "FpsValue").Text)

-- fechar desconecta de vez
Bot:Close()
assert(connectedCount(renderStepped) == 0, "fechar deveria desconectar")
print("DASHBOARD OK")
"""

DASHBOARD_FALLBACK = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
assert(find(gui, "DisplayName").Text == "Enzo Apelido")
assert(find(gui, "MapName").Text == "Mapa desconhecido",
  "mapa fallback: " .. find(gui, "MapName").Text)
local img = find(gui, "AvatarImage").Image
assert(img == "rbxthumb://type=AvatarHeadShot&id=999&w=150&h=150",
  "avatar deveria manter rbxthumb direto: " .. tostring(img))
assert(find(gui, "PingValue").Text == "—",
  "ping fallback: " .. find(gui, "PingValue").Text)
assert(find(gui, "ExecutorValue").Text == EXPECT_EXECUTOR,
  "executor fallback: " .. find(gui, "ExecutorValue").Text)
assert(find(gui, "PlayersValue").Text == "7 / 12")
print("DASHBOARD-FALLBACK OK")
"""

SCROLL = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local lists = findAll(gui, "List")
local homeList = lists[1]
local sidebarList = find(gui, "SidebarList")

-- propriedades da lista/sidebar (correção A do diagnóstico)
for _, list in ipairs({ homeList, sidebarList }) do
  assert(list.Active == true, "lista deveria sinkar o gesto")
  assert(list.ScrollingEnabled == true, "ScrollingEnabled")
  assert(list.ElasticBehavior == Enum.ElasticBehavior.Always,
    "ElasticBehavior deveria ser Always")
  assert(list.ScrollBarThickness == 6, "scrollbar 6px")
  assert(list.ScrollBarImageTransparency == 0.35, "scrollbar 0.35")
  assert(list.VerticalScrollBarInset == Enum.ScrollBarInset.Always,
    "VerticalScrollBarInset Always")
  assert(list.AutomaticCanvasSize == Enum.AutomaticSize.Y,
    "AutomaticCanvasSize.Y como rede")
end
-- grade celular: lista = páginas (352), grade 320, calha no padR
assert(homeList.Size.X.Offset == 344,
  "lista celular com calha: " .. homeList.Size.X.Offset)
assert(homeList.AnchorPoint.X == 0.5, "lista sempre centrada (B1)")

-- auditoria estática: dentro das listas só GuiButton é Active
for _, list in ipairs(findAll(gui, "List")) do
  for _, entry in ipairs(descendantsOf(list)) do
    local obj = entry.obj
    if obj.Active then
      assert(obj.ClassName == "TextButton"
        or obj.ClassName == "ImageButton",
        "Active não-botão dentro da lista: " .. obj.ClassName
          .. " " .. tostring(obj.Name))
    end
    if obj.ClassName == "Frame" or obj.ClassName == "TextLabel"
      or obj.ClassName == "ImageLabel" then
      assert(obj.Active == false,
        "passivo esperado: " .. obj.ClassName .. " " .. tostring(obj.Name))
    end
  end
end
for _, entry in ipairs(descendantsOf(sidebarList)) do
  local obj = entry.obj
  if obj.Active then
    assert(obj.ClassName == "TextButton",
      "Active não-botão na sidebar: " .. tostring(obj.Name))
  end
end

-- overflow por aba no celular (820x360, lista visível 277)
local visibleH = homeList.AbsoluteSize.Y
assert(visibleH == 279, "altura visível da lista: " .. visibleH)
assert(homeList.CanvasSize.Y.Offset > visibleH + 200,
  "Início deveria rolar bastante: canvas " .. homeList.CanvasSize.Y.Offset)
tapBtn(find(gui, "MódulosTab"))
local modulesList = lists[2]
assert(modulesList.CanvasSize.Y.Offset > visibleH,
  "Módulos deveria rolar: canvas " .. modulesList.CanvasSize.Y.Offset)
tapBtn(find(gui, "ConfiguraçõesTab"))
local settingsList = lists[3]
assert(settingsList.CanvasSize.Y.Offset <= visibleH,
  "Configurações não tem overflow (bounce elástico responde)")
tapBtn(find(gui, "InícioTab"))

-- gesto sobre card/avatar/FPS rola (cards passivos, lista sinka)
local function gestureOn(obj, dy, label)
  homeList.CanvasPosition = Vector2.new(0, 0)
  local cx, cy = centerOf(obj)
  local result = touchGesture(gui, cx, cy, 0, dy)
  assert(result.sinker == homeList,
    label .. ": sinker deveria ser a lista, veio "
      .. tostring(result.sinker and result.sinker.Name))
  assert(homeList.CanvasPosition.Y > 0, label .. ": não rolou")
  assert(sinkCount() == 0, label .. ": sink CAS vazou")
end
gestureOn(find(gui, "DisplayName"), -120, "card de perfil")
gestureOn(find(gui, "AvatarImage"), -100, "avatar")
gestureOn(find(gui, "FpsValue"), -100, "card FPS")
gestureOn(find(gui, "MapChip"), -100, "capa do mapa (chip)")
homeList.CanvasPosition = Vector2.new(0, 0)

-- aba de teste com callbacks contados
local buttonCalls, toggleCalls, sliderCalls = 0, 0, 0
local tab = Bot:CreateTab("ScrollTeste", "grid")
tab:AddLabel("TESTE DE SCROLL")
local btn = tab:AddButton("Botão teste", function()
  buttonCalls = buttonCalls + 1 end)
local toggle = tab:AddToggle("Toggle teste", false, function()
  toggleCalls = toggleCalls + 1 end)
local slider = tab:AddSlider("Slider teste", 0, 100, 50, function()
  sliderCalls = sliderCalls + 1 end)
for i = 1, 8 do tab:AddLabel("Preenchimento " .. i) end
tapBtn(find(gui, "ScrollTesteTab"))
local testList = findAll(gui, "List")[4]
assert(testList.CanvasSize.Y.Offset > testList.AbsoluteSize.Y,
  "aba de teste deveria ter overflow")
local tracks = findAll(gui, "ToggleTrack")
local track = tracks[#tracks]
local hits = findAll(gui, "SliderHit")
local hit = hits[#hits]
local cardLabels = findAll(gui, "CardLabel")
local toggleLabel = cardLabels[#cardLabels - 1]

-- gesto sobre label do toggle: rola, não alterna
testList.CanvasPosition = Vector2.new(0, 0)
local lx, ly = centerOf(toggleLabel)
local r = touchGesture(gui, lx, ly, 0, -90)
assert(r.sinker == testList, "label: sinker deveria ser a lista")
assert(testList.CanvasPosition.Y > 0, "label: não rolou")
assert(toggle.Get() == false and toggleCalls == 0, "label alternou toggle")

-- gesto sobre o toggle: rola sem alternar; tap alterna uma vez
testList.CanvasPosition = Vector2.new(0, 0)
local tx, ty = centerOf(track)
r = touchGesture(gui, tx, ty, 0, -90)
assert(r.sinker == track and r.panned, "toggle: gesto deveria rolar")
assert(testList.CanvasPosition.Y > 0, "toggle: lista não rolou")
assert(toggle.Get() == false and toggleCalls == 0,
  "arrastar sobre toggle alternou")
testList.CanvasPosition = Vector2.new(0, 0)
tx, ty = centerOf(track)
r = touchGesture(gui, tx, ty, 0, 0)
assert(r.activated and toggle.Get() == true and toggleCalls == 1,
  "tap no toggle deveria alternar uma vez")
-- guarda própria: Activated longe do began não dispara
track.InputBegan:Fire(touch(0, 0))
track.Activated:Fire(touch(100, 0))
assert(toggle.Get() == true and toggleCalls == 1,
  "guarda de deslocamento falhou")
-- guarda de duração: press longo não é clique
track.InputBegan:Fire(touch(0, 0))
sleepReal(0.85)
track.Activated:Fire(touch(0, 0))
assert(toggle.Get() == true and toggleCalls == 1,
  "guarda de duração falhou")
tapBtn(track)
assert(toggle.Get() == false and toggleCalls == 2, "tapBtn toggle")

-- botão: arrastar rola sem chamar; tap chama uma vez
testList.CanvasPosition = Vector2.new(0, 0)
local bx, by = centerOf(btn)
r = touchGesture(gui, bx, by, 0, -90)
assert(buttonCalls == 0 and testList.CanvasPosition.Y > 0,
  "arrastar sobre botão chamou callback ou não rolou")
testList.CanvasPosition = Vector2.new(0, 0)
bx, by = centerOf(btn)
r = touchGesture(gui, bx, by, 0, 0)
assert(r.activated and buttonCalls == 1, "tap no botão")

-- slider: vertical rola sem mudar valor; horizontal ajusta sem rolar
testList.CanvasPosition = Vector2.new(0, 0)
local hx, hy, hw = rectOf(hit)
r = touchGesture(gui, hx + hw / 2, hy + 14, 0, -90)
assert(r.sliderHandled, "slider vertical deveria ser tratado")
assert(slider.Get() == 50 and sliderCalls == 0,
  "gesto vertical mudou o slider: " .. slider.Get())
assert(testList.CanvasPosition.Y > 0,
  "gesto vertical no slider não rolou a lista")
assert(sinkCount() == 0, "sink vazou após slider vertical")
local canvasBefore = testList.CanvasPosition.Y
hx, hy, hw = rectOf(hit)
r = touchGesture(gui, hx + hw / 2, hy + 14, 80, 0)
assert(slider.Get() > 50, "gesto horizontal não ajustou: " .. slider.Get())
assert(testList.CanvasPosition.Y == canvasBefore,
  "gesto horizontal rolou a lista")
assert(sinkCount() == 0, "sink vazou após slider horizontal")
-- tap no slider aplica no release (25% da trilha)
testList.CanvasPosition = Vector2.new(0, 0)
hx, hy, hw = rectOf(hit)
local sliderTrack = findAll(gui, "SliderTrack")
sliderTrack = sliderTrack[#sliderTrack]
local stx, _, stw = rectOf(sliderTrack)
r = touchGesture(gui, stx + stw * 0.25, hy + 14, 0, 0)
assert(approx(slider.Get(), 25, 2), "tap slider 25%: " .. slider.Get())

-- altura de label pela largura real (A14)
local longHolder = tab:AddLabel(string.rep("a", 100))
assert(longHolder.Size.Y.Offset == 34,
  "label longo compacto: altura " .. longHolder.Size.Y.Offset)
tapBtn(find(gui, "Maximize"))
-- B6: o MESMO label refaz a altura na grade ampla (1 linha)
assert(longHolder.Size.Y.Offset == 18,
  "label longo maximizado não refez altura: " .. longHolder.Size.Y.Offset)
tapBtn(find(gui, "Maximize"))
assert(longHolder.Size.Y.Offset == 34,
  "label longo ao restaurar não refez altura: " .. longHolder.Size.Y.Offset)

-- sidebar com muitas abas: gesto sobre aba rola sem trocar
for i = 1, 12 do Bot:CreateTab("Extra " .. i) end
assert(sidebarList.CanvasSize.Y.Offset > sidebarList.AbsoluteSize.Y,
  "sidebar deveria ter overflow")
sidebarList.CanvasPosition = Vector2.new(0, 0)
local homeTabBtn = find(gui, "InícioTab")
local ax, ay = centerOf(homeTabBtn)
r = touchGesture(gui, ax, ay, 0, -100)
assert(r.panned and sidebarList.CanvasPosition.Y > 0,
  "gesto sobre aba não rolou a sidebar")
assert(find(gui, "ScrollTestePage").Visible == true,
  "arrastar sobre aba trocou de aba")
sidebarList.CanvasPosition = Vector2.new(0, 0)
tapBtn(homeTabBtn)
assert(find(gui, "InícioPage").Visible == true, "tap na aba não trocou")

-- scrollbar na calha: gesto sobre a barra rola; borda resize é 12px
homeList.CanvasPosition = Vector2.new(0, 0)
local listX, listY, listW, listH = rectOf(homeList)
r = touchGesture(gui, listX + listW - 3, listY + listH / 2, 0, -80)
assert(r.sinker == homeList and homeList.CanvasPosition.Y > 0,
  "gesto na scrollbar não rolou")
local edgeRight = find(gui, "ResizeEdgeRight")
local edgeBottom = find(gui, "ResizeEdgeBottom")
assert(edgeRight.Size.X.Offset == 8, "borda direita deveria ser 8px")
assert(edgeBottom.Size.Y.Offset == 12, "borda inferior deveria ser 12px")
homeList.CanvasPosition = Vector2.new(0, 0)
local rootX, rootY, rootW = rectOf(root)
r = touchGesture(gui, rootX + rootW - 6, rootY + 150, 0, -60)
assert(r.sinker == edgeRight, "borda direita deveria sinkar resize")
assert(homeList.CanvasPosition.Y == 0, "resize rolou a lista")
assert(sinkCount() == 0, "sink vazou após resize pela borda")

-- flutuante só escondida; hover do card no PC continua
local floatBtn = find(gui, "BotFloatButton")
assert(floatBtn.Visible == false, "flutuante visível bloqueia a base")
Bot:Toggle()
assert(floatBtn.Visible == true, "flutuante deveria voltar escondido")
tapBtn(floatBtn)
assert(root.Visible == true and floatBtn.Visible == false,
  "flutuante não reabriu/escondeu")
local card = track.Parent
card.MouseEnter:Fire()
assert(card.BackgroundTransparency == 0.02, "hover do card (PC)")
card.MouseLeave:Fire()
assert(card.BackgroundTransparency == 0.12, "hover leave do card")

-- re-tap na aba ativa: canvas recalcula, retry com throttle (A10)
local marketBefore = _G.__marketCalls or 0
homeList.CanvasSize = UDim2.fromOffset(0, 0)
tapBtn(find(gui, "InícioTab"))
assert(homeList.CanvasSize.Y.Offset > visibleH,
  "re-tap não recalculou o canvas")
assert((_G.__marketCalls or 0) == marketBefore,
  "re-tap repetiu GetProductInfo sem necessidade")
print("SCROLL OK")
"""

ICONS = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local dark = { 12, 12, 12 }
local muted = { 165, 165, 165 }
local text = { 245, 245, 245 }
local function tabIcon(name) return find(find(gui, name .. "Tab"), "TabIcon") end
local function assertIconColor(holder, expected, label)
  local colors = iconColors(holder)
  assert(#colors > 0, label .. ": ícone sem peças")
  for _, c in ipairs(colors) do
    assert(sameColor(c, expected), label .. ": cor errada")
  end
  return #colors
end
assert(#tabIcon("Início"):GetChildren() == 8, "casa: 8 segmentos")
assert(#tabIcon("Módulos"):GetChildren() == 4, "grade: 4 células")
assert(#tabIcon("Configurações"):GetChildren() == 10,
  "engrenagem: anel+8 dentes+anel")
assertIconColor(tabIcon("Início"), dark, "aba ativa preta sobre branco")
assertIconColor(tabIcon("Módulos"), muted, "aba inativa cinza")
-- hover da aba inativa clareia ícone+label; leave volta
local modulesBtn = find(gui, "MódulosTab")
modulesBtn.MouseEnter:Fire()
assertIconColor(tabIcon("Módulos"), text, "hover da aba")
modulesBtn.MouseLeave:Fire()
assertIconColor(tabIcon("Módulos"), muted, "leave da aba")
tapBtn(modulesBtn)
assertIconColor(tabIcon("Módulos"), dark, "aba recém-ativa")
assertIconColor(tabIcon("Início"), muted, "aba que saiu")
tapBtn(find(gui, "InícioTab"))
-- botões da janela (16px): minimizar 1, maximizar 1, fechar 2
local function windowIcon(name) return find(find(gui, name), "Icon") end
assert(#windowIcon("Minimize"):GetChildren() == 1, "minimizar")
assert(#windowIcon("Maximize"):GetChildren() == 1, "maximizar")
assert(#windowIcon("Close"):GetChildren() == 2, "fechar")
assertIconColor(windowIcon("Maximize"), text, "janela normal")
find(gui, "Maximize").MouseEnter:Fire()
assertIconColor(windowIcon("Maximize"), dark, "janela hover preto")
find(gui, "Maximize").MouseLeave:Fire()
assertIconColor(windowIcon("Maximize"), text, "janela leave")
tapBtn(find(gui, "Maximize"))
assert(#windowIcon("Maximize"):GetChildren() == 2,
  "restaurar: dois quadrados")
tapBtn(find(gui, "Maximize"))
-- dashboard (18px) e capa (30px)
local statIcons = findAll(gui, "StatIcon")
assert(#statIcons[1]:GetChildren() == 5, "pulse: 5 segmentos")
assert(#statIcons[2]:GetChildren() == 4, "signal: 4 barras")
assertIconColor(statIcons[1], muted, "stat icon")
local cardIcons = findAll(gui, "CardIcon")
assert(#cardIcons == 1 and #cardIcons[1]:GetChildren() == 14,
  "cpu: corpo+núcleo+12 pinos")
assert(#find(gui, "CoverIcon"):GetChildren() == 27,
  "pin: arco 24 + 2 lados + ponto")
-- aba genérica
Bot:CreateTab("Genérica")
assert(#tabIcon("Genérica"):GetChildren() == 2, "genérico: caixa+ponto")
print("ICONS OK")
"""

COVER_CHECK = r"""
local Bot = loadBot()
for _ = 1, 12 do runDelays() end
local gui = guiOf()
local cover = find(gui, "MapCover")
assert(cover.Image == EXPECT_IMAGE,
  "capa esperada " .. EXPECT_IMAGE .. ", veio " .. tostring(cover.Image))
assert(find(gui, "CoverPlaceholder").Visible == EXPECT_PLACEHOLDER,
  "placeholder visibilidade errada")
if EXPECT_STATUS then
  assert(find(gui, "CoverStatus").Text == EXPECT_STATUS,
    "status da capa: " .. find(gui, "CoverStatus").Text)
end
if EXPECT_MAP_NAME then
  assert(find(gui, "MapName").Text == EXPECT_MAP_NAME,
    "nome do mapa: " .. find(gui, "MapName").Text)
end
if EXPECT_NO_MARKET then
  assert((_G.__marketCalls or 0) == 0, "Studio não deveria consultar produto")
end
if EXPECT_PRELOAD then
  assert(_G.__preloadUris and #_G.__preloadUris >= 1
    and _G.__preloadUris[1]:find(EXPECT_PRELOAD, 1, true),
    "PreloadAsync não foi usado p/ a capa")
end
-- sequência de tentativas registrada
if EXPECT_SEQUENCE then
  local seq = {}
  for _, entry in ipairs(_G.__imageSets or {}) do
    if entry.name == "MapCover" and entry.image ~= "" then
      table.insert(seq, entry.image)
    end
  end
  assert(#seq == #EXPECT_SEQUENCE,
    "tentativas da capa: " .. #seq .. " esperadas " .. #EXPECT_SEQUENCE)
  for i, uri in ipairs(EXPECT_SEQUENCE) do
    assert(seq[i] == uri, "tentativa " .. i .. ": " .. tostring(seq[i]))
  end
end
print("COVER OK " .. EXPECT_IMAGE)
"""

COVER_LAYOUT = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
local banner = find(gui, "MapBanner")
local holder = banner.Parent.Parent
-- PC normal: grade 372, capa 356x180 (teto), linha 240
assert(banner.Size.X.Offset == 356 and banner.Size.Y.Offset == 180,
  string.format("banner normal %dx%d", banner.Size.X.Offset,
    banner.Size.Y.Offset))
assert(holder.Size.Y.Offset == 240, "holder normal " .. holder.Size.Y.Offset)
-- banner e filhos passivos (não bloqueiam scroll)
assert(banner.Active == false, "banner Active")
for _, entry in ipairs(descendantsOf(banner)) do
  local obj = entry.obj
  if obj.ClassName == "Frame" or obj.ClassName == "TextLabel"
    or obj.ClassName == "ImageLabel" then
    assert(obj.Active == false, "filho do banner Active: "
      .. tostring(obj.Name))
  end
end
-- linhas abaixo do banner
local placeLabel
for _, label in ipairs(findAll(gui, "RowLabel")) do
  if label.Text == "PlaceId" then placeLabel = label end
end
assert(placeLabel.Position.Y.Offset == 194, "linha PlaceId y")
-- maximizado PC: coluna 427, capa 407x229 (16:9), linha 303
tapBtn(find(gui, "Maximize"))
assert(banner.Size.X.Offset == 407 and banner.Size.Y.Offset == 229,
  string.format("banner maximizado %dx%d", banner.Size.X.Offset,
    banner.Size.Y.Offset))
holder = banner.Parent.Parent
assert(holder.Size.Y.Offset == 303, "holder maximizado " .. holder.Size.Y.Offset)
-- girar p/ retrato maximizado: banner encolhe 16:9
gui:SetAbsoluteSizeForTest(Vector2.new(390, 700))
assert(banner.Size.X.Offset == 171 and banner.Size.Y.Offset == 96,
  string.format("banner retrato %dx%d", banner.Size.X.Offset,
    banner.Size.Y.Offset))
holder = banner.Parent.Parent
assert(holder.Size.Y.Offset == 154, "holder retrato " .. holder.Size.Y.Offset)
assert(placeLabel.Position.Y.Offset == 110, "linha PlaceId retrato")
print("COVER-LAYOUT OK")
"""

AUDIT = r"""
local Bot = loadBot()
runDelays()
local gui = guiOf()
assert(find(gui, "AvatarInitial").Text == "É",
  "inicial UTF-8: " .. find(gui, "AvatarInitial").Text)
-- rótulos curtos (A4)
local labels = {}
for _, label in ipairs(findAll(gui, "RowLabel")) do
  labels[label.Text] = true
end
for _, key in ipairs({ "executor", "platform", "bot", "session",
  "server", "memory", "resolution" }) do
  local label = find(gui, "SysLabel_" .. key)
  assert(label, "célula de sistema faltando: " .. key)
  labels[label.Text] = true
end
for _, expected in ipairs({ "PlaceId", "Jogadores", "Executor",
  "Plataforma", "Bot", "Sessão", "Servidor", "Memória Lua",
  "Resolução" }) do
  assert(labels[expected], "rótulo faltando: " .. expected)
end
assert(not labels["Jogadores no servidor"], "rótulo longo voltou")
assert(not labels["Versão do Bot"], "rótulo longo voltou")
-- retry com throttle: re-tap imediato não repete; após 30s repete
assert(_G.__marketCalls == 1, "market calls inicial")
assert(_G.__thumbCalls == 1, "thumb calls inicial")
tapBtn(find(gui, "InícioTab"))
assert(_G.__marketCalls == 1 and _G.__thumbCalls == 1,
  "retry sem throttle virou spam")
local base = os.clock()
_G.__now = function() return base + 100 end
tapBtn(find(gui, "InícioTab"))
assert(_G.__marketCalls == 2, "mapa não tentou de novo após throttle")
assert(_G.__thumbCalls == 2, "avatar não tentou de novo após throttle")
-- agora os serviços voltam: próximo retry aplica nome e avatar
_G.__FAIL_MARKET = false
_G.__FAIL_THUMB = false
_G.__THUMB_CONTENT = "thumb-retry"
_G.__now = function() return base + 250 end
tapBtn(find(gui, "InícioTab"))
assert(find(gui, "MapName").Text == "Mapa de Teste",
  "nome do mapa no retry: " .. find(gui, "MapName").Text)
assert(find(gui, "AvatarImage").Image == "thumb-retry",
  "avatar no retry: " .. tostring(find(gui, "AvatarImage").Image))
print("AUDIT OK")
"""


def make_runtime(w=1280, h=684, prelude="", defer=False):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.globals().SOURCE = SOURCE
    lua.globals().sleepReal = time.sleep
    lua.globals().__now = time.time
    lua.globals().__VP_W = w
    lua.globals().__VP_H = h
    lua.execute(MOCK)
    if defer:
        lua.execute("_G.__DEFER = true")
    if prelude:
        lua.execute(prelude)
    lua.execute(HELPERS)
    return lua


def run_scenario(name, scenario, w=1280, h=684, prelude="", defer=False):
    lua = make_runtime(w, h, prelude, defer)
    lua.execute(scenario.replace("VP_W", str(w)).replace("VP_H", str(h)))
    print(f"[{name}] passou")



RESPONSIVE_PHONE = r"""
-- Celular landscape 960x324: normal compacto -> maximizado Amplo-baixo
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local sidebar = find(gui, "Sidebar")
local list = findAll(gui, "List")[1]
local function cardOf(name) return find(gui, name).Parent end
-- normal: janela 500x308, sidebar 148, aba 38, avatar 60
local w, h = sizeOf(root)
assert(w == 500, "normal celular largura " .. w)
assert(sidebar.Size.X.Offset == 148, "sidebar compacta")
assert(find(gui, "InícioTab").Size.Y.Offset == 38, "aba compacta 38")
local av0 = find(gui, "AvatarHolder").Size.X.Offset
assert(av0 >= 59 and av0 <= 60, "avatar compacto ~60: " .. av0)
assert(find(gui, "DisplayName").TextSize == 16, "nome compacto 16")
-- sistema estreito: 6 linhas visíveis, resolução escondida
assert(find(gui, "SessionValue").Visible == true, "sessão no sistema estreito")
assert(find(gui, "MemoryValue").Visible == true, "memória no sistema estreito")
assert(find(gui, "ResolutionValue").Visible == false, "resolução escondida estreito")
assert(find(gui, "ProfileSessionValue").Visible == false, "sessão perfil escondida estreito")

tapBtn(find(gui, "Maximize"))
w, h = sizeOf(root)
assert(w == 936 and h == 300, "max celular " .. w .. "x" .. h)
assert(sidebar.Size.X.Offset == 178, "sidebar amplo-baixo " .. sidebar.Size.X.Offset)
assert(find(gui, "InícioTab").Size.Y.Offset == 44, "aba amplo-baixo 44")
assert(find(gui, "TabIcon").Size.X.Offset == 22, "ícone aba 22")
assert(find(gui, "TitleBar").Size.Y.Offset == 44, "titlebar 44")
assert(find(gui, "AvatarHolder").Size.X.Offset == 72, "avatar 72")
assert(find(gui, "DisplayName").TextSize == 20, "nome 20")
-- grade: perfil e sistema lado a lado, mesma linha/altura, sem vazio
local profile = find(gui, "AvatarHolder").Parent
local system = find(gui, "ExecutorValue").Parent
assert(profile.Position.Y.Offset == system.Position.Y.Offset, "perfil|sistema mesma linha")
assert(system.Position.X.Offset > profile.Position.X.Offset, "sistema à direita")
assert(profile.Size.X.Offset < 400, "perfil não estica: " .. profile.Size.X.Offset)
assert(profile.Size.Y.Offset == system.Size.Y.Offset, "alturas iguais linha 1")
-- mapa à esquerda, FPS/PING empilhados à direita
local map = find(gui, "MapBanner").Parent
local fps = find(gui, "FpsValue").Parent
local ping = find(gui, "PingValue").Parent
assert(fps.Position.X.Offset > map.Position.X.Offset, "FPS à direita do mapa")
assert(ping.Position.Y.Offset > fps.Position.Y.Offset, "PING abaixo do FPS")
assert(fps.Size.X.Offset < 400, "FPS não estica: " .. fps.Size.X.Offset)
-- sessão migra p/ perfil; sistema 2x2 sem sessão/memória/resolução
assert(find(gui, "ProfileSessionValue").Visible == true, "sessão no perfil amplo")
assert(find(gui, "SessionValue").Visible == false, "sessão fora do sistema amplo")
assert(find(gui, "MemoryValue").Visible == false, "memória fora amplo-baixo")
assert(find(gui, "ServerValue").Visible == true, "servidor no 2x2")
-- B1: lista centrada, gutters quase simétricos (calha 8 à direita)
local pages = find(gui, "Pages")
local pagesW = pages.AbsoluteSize.X
local listW = list.Size.X.Offset
local leftGutter = pagesW / 2 - 4 - listW / 2
local rightGutter = pagesW - (leftGutter + listW)
assert(leftGutter >= -1, "lista encostada à esquerda (B1): " .. leftGutter)
assert(math.abs(leftGutter - rightGutter) <= 9,
  "gutters assimétricos: " .. leftGutter .. "/" .. rightGutter)
-- canvas: dashboard amplo rola pouco (não a pilha inteira)
local bodyH = list.AbsoluteSize.Y
assert(list.CanvasSize.Y.Offset < bodyH + 90,
  "canvas amplo-baixo alto demais: " .. list.CanvasSize.Y.Offset .. " vs " .. bodyH)
-- B11: rolar até o fim e restaurar não deixa vazio/clamp
list.CanvasPosition = Vector2.new(0, 9999)
tapBtn(find(gui, "Maximize"))
assert(list.CanvasPosition.Y <= math.max(0,
  list.CanvasSize.Y.Offset - list.AbsoluteSize.Y) + 1,
  "CanvasPosition não clampado ao restaurar")
print("RESPONSIVE-PHONE OK")
"""

RESPONSIVE_PC = r"""
-- PC 1920x1008: maximizado Amplo-alto, escala cheia + grade
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
tapBtn(find(gui, "Maximize"))
local w, h = sizeOf(root)
assert(w == 1140 and h == 720, "teto novo 1140x720: " .. w .. "x" .. h)
assert(find(gui, "Sidebar").Size.X.Offset == 216, "sidebar 216")
assert(find(gui, "InícioTab").Size.Y.Offset == 52, "aba 52")
assert(find(gui, "TabIcon").Size.X.Offset == 24, "ícone aba 24")
assert(find(gui, "TitleBar").Size.Y.Offset == 54, "titlebar 54")
assert(find(gui, "AvatarHolder").Size.X.Offset == 108, "avatar 108")
assert(find(gui, "DisplayName").TextSize == 27, "nome 27")
local profile = find(gui, "AvatarHolder").Parent
assert(profile.Size.Y.Offset == 160, "perfil h160")
-- sistema 2x3 com memória/resolução visíveis e valores reais
assert(find(gui, "MemoryValue").Visible == true, "memória visível PC")
assert(find(gui, "ResolutionValue").Visible == true, "resolução visível PC")
runDelaySteps(2)
local res = find(gui, "ResolutionValue").Text
assert(res == "1920 × 1008", "resolução real: " .. res)
local mem = find(gui, "MemoryValue").Text
assert(mem ~= "—" and mem:find("MB"), "memória Lua real: " .. mem)
-- card de rodapé da sidebar só no Amplo-alto
assert(find(gui, "SidebarCard").Visible == true, "sidebar card PC")
assert(find(gui, "SidebarFooter").Visible == false, "footer texto some PC")
assert(find(gui, "SidebarCardName").Text == "Enzo Apelido", "nome sidebar card")
-- barras FPS/PING visíveis
local bars = findAll(gui, "StatBarTrack")
assert(#bars == 2 and bars[1].Visible and bars[2].Visible, "barras stat")
-- Módulos em 2 colunas: toggles lado a lado, slider linha inteira
tapBtn(find(gui, "MódulosTab"))
local tracks = findAll(gui, "ToggleTrack")
local cards = {}
for _, track in ipairs(tracks) do table.insert(cards, track.Parent) end
assert(cards[1].Position.Y.Offset == cards[2].Position.Y.Offset,
  "toggles 1-2 mesma linha")
assert(cards[2].Position.X.Offset > cards[1].Position.X.Offset,
  "toggle 2 à direita")
assert(cards[1].Size.X.Offset < 500, "toggle meia largura: " .. cards[1].Size.X.Offset)
assert(cards[1].Size.Y.Offset == 52, "toggle h52 Amplo-alto")
local sliderCard = find(gui, "SliderHit").Parent
assert(sliderCard.Size.X.Offset > cards[1].Size.X.Offset * 1.8,
  "slider linha inteira")
-- restaurar volta tokens normais e sidebar card some
tapBtn(find(gui, "InícioTab"))
tapBtn(find(gui, "Maximize"))
assert(find(gui, "SidebarCard").Visible == false, "sidebar card some normal")
assert(find(gui, "AvatarHolder").Size.X.Offset == 68, "avatar volta 68")
assert(find(gui, "InícioTab").Size.Y.Offset == 40, "aba volta 40")
print("RESPONSIVE-PC OK")
"""

MAX_BUGS = r"""
-- B2/B5/B4/B3/B7/B8 + A12 com tweens adiados e passo a passo
local Bot = loadBot()
stepTasks()
completeTweens()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local maximizeBtn = find(gui, "Maximize")
local minimizeBtn = find(gui, "Minimize")
local dragArea = find(gui, "DragArea")
local handle = find(gui, "ResizeHandle")

-- A12/B1: maximizar passo a passo não faz layout por frame
_G.__listSizeSets = 0
tapBtn(maximizeBtn)
for i = 1, 10 do stepTweens(i / 10) end
local setsDuring = _G.__listSizeSets
completeTweens()
assert(setsDuring <= 6, "layout por frame no tween: " .. setsDuring .. " sets")
local mw, mh = sizeOf(root)
assert(mw == 1140 and mh == 660, "max passo a passo " .. mw .. "x" .. mh)
local list = findAll(gui, "List")[1]
local pagesW = find(gui, "Pages").AbsoluteSize.X
local leftGutter = pagesW / 2 - 4 - list.Size.X.Offset / 2
assert(leftGutter >= -1, "B1: lista encostada após tween passo a passo")

-- B2: toque puro na alça maximizada NÃO desmaximiza
local tap = touch(1200, 600)
handle.InputBegan:Fire(tap)
touchEnd(tap)
local w, h = sizeOf(root)
assert(w == mw and h == mh, "B2: toque na alça desmaximizou")
-- arrasto >6px desmaximiza e redimensiona (fora da janela de
-- toque duplo do canto, senão vira tamanho padrão)
sleepReal(0.4)
local drag = touch(1200, 600)
handle.InputBegan:Fire(drag)
touchMove(drag, 1150, 560)
w, h = sizeOf(root)
assert(w < mw, "arrasto na alça deveria desmaximizar/redimensionar")
touchEnd(drag)
assert(sinkCount() == 0, "sink vazou B2")

-- B5: minimizar durante tween de maximizar enfileira e executa
tapBtn(maximizeBtn) -- maximizar (tween pendente)
tapBtn(minimizeBtn) -- intenção enfileirada
completeTweens()    -- termina maximizar, dispara minimizar
completeTweens()    -- termina minimizar
local _, minH = sizeOf(root)
assert(minH <= 55, "B5: minimizar enfileirado não executou, h=" .. minH)
tapBtn(minimizeBtn)
completeTweens()
local _, fullH = sizeOf(root)
assert(fullH == 660, "voltar do minimizado maximizado h=" .. fullH)

-- B5 spam: maximizar 2x durante o tween volta ao normal
tapBtn(maximizeBtn) -- restaurar pendente
tapBtn(maximizeBtn) -- enfileira maximizar de novo
completeTweens()
completeTweens()
w, h = sizeOf(root)
assert(w == 1140, "spam maximizar: deveria estar maximizado, w=" .. w)

-- B4: esconder no meio do tween de restaurar, mostrar = geometria final
tapBtn(maximizeBtn) -- restaurar pendente
stepTweens(0.5)
Bot:Toggle()        -- esconde (snap)
completeTweens()
Bot:Toggle()        -- mostra
completeTweens()
w, h = sizeOf(root)
assert(w < 1140, "B4: mostrar restaurou tamanho intermediário/max w=" .. w)

-- B3: interromper maximizar arrastando o título; esconder/mostrar
-- não salta p/ o alvo do tween
tapBtn(maximizeBtn) -- maximizar pendente
stepTweens(0.4)
local px, py = posOf(root)
local finger = touch(px + 100, py + 20)
dragArea.InputBegan:Fire(finger)
touchMove(finger, px + 160, py + 60)
touchEnd(finger)
completeTweens()
local ix, iy = posOf(root)
Bot:Toggle()
completeTweens()
Bot:Toggle()
completeTweens()
local sx, sy = posOf(root)
assert(math.abs(sx - ix) <= 1 and math.abs(sy - iy) <= 1,
  string.format("B3: mostrar saltou %.0f,%.0f -> %.0f,%.0f", ix, iy, sx, sy))
assert(sinkCount() == 0, "sink vazou B3")

-- B8: girar durante arrasto adia; ao soltar reaplica sem salto
local gx, gy = posOf(root)
local f2 = touch(gx + 80, gy + 20)
dragArea.InputBegan:Fire(f2)
touchMove(f2, gx + 120, gy + 40)
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
touchMove(f2, gx + 140, gy + 50)
touchEnd(f2)
completeTweens()
local rx, ry = posOf(root)
local rw, rh = sizeOf(root)
assert(rx >= -1 and ry >= -1 and rx + rw <= 685 and ry + rh <= 1281,
  "B8: após girar+arrasto fora da tela")
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))
completeTweens()
print("MAX-BUGS OK")
"""

MAX_CYCLE = r"""
-- Ciclo maximizar/restaurar repetido e rápido + minimizado (B13)
local Bot = loadBot()
runDelays()
local gui = guiOf()
local root = rootOf(gui)
local maximizeBtn = find(gui, "Maximize")
local minimizeBtn = find(gui, "Minimize")
local x0, y0 = posOf(root)
local w0, h0 = sizeOf(root)
for i = 1, 6 do
  tapBtn(maximizeBtn)
  tapBtn(maximizeBtn)
  local x, y = posOf(root)
  local w, h = sizeOf(root)
  assert(x == x0 and y == y0 and w == w0 and h == h0,
    "ciclo " .. i .. " derivou: " .. x .. "," .. y .. " " .. w .. "x" .. h)
end
-- maximizar a partir do minimizado maximiza de verdade (B13)
tapBtn(minimizeBtn)
tapBtn(maximizeBtn)
local w, h = sizeOf(root)
assert(w == 936 and h == 300, "max do minimizado: " .. w .. "x" .. h)
assert(find(gui, "Body").Visible == true, "body visível max do minimizado")
-- restaurar volta exato
tapBtn(maximizeBtn)
w, h = sizeOf(root)
assert(w == w0 and h == h0, "restaurar após max do minimizado")
-- minimizado+maximizado: botão restaura (não só desminimiza)
tapBtn(maximizeBtn)
tapBtn(minimizeBtn)
tapBtn(maximizeBtn)
w, h = sizeOf(root)
assert(w == w0 and h == h0,
  "min+max botão deveria restaurar: " .. w .. "x" .. h)
print("MAX-CYCLE OK")
"""

if __name__ == "__main__":
    # sintaxe + regressões estáticas (código executável, sem o cabeçalho)
    lua = LuaRuntime()
    lua.globals().SRC = SOURCE
    assert lua.eval("load(SRC) ~= nil"), "BotUI.lua não compila"
    executable = SOURCE.split("]]", 1)[1]
    executable = "\n".join(
        line.split("--", 1)[0] for line in executable.splitlines())
    for forbidden in ["CanvasGroup", "GroupTransparency", "gethui",
                      "protect_gui", "fitPos", "guiParent"]:
        assert forbidden not in executable, f"regressão: {forbidden} voltou"
    assert not re.search(r"IgnoreGuiInset\s*=(?!=)\s*true", executable), \
        "IgnoreGuiInset=true voltou"
    assert "local topLeft = GuiService:GetGuiInset()" in executable, \
        "GetGuiInset deveria ler o primeiro retorno"
    assert 'Version = "v0.7.0"' in SOURCE, "versão não atualizada"
    assert "MouseButton1Click" not in executable, \
        "MouseButton1Click voltou (clique deve ser Activated+guarda)"
    assert "connectTap" in executable, "connectTap sumiu"

    for w, h in [(960, 324), (1920, 1008), (1280, 684), (640, 284),
                 (390, 700), (2560, 1404)]:
        run_scenario(f"geometria {w}x{h}", GEOMETRY, w, h)
    run_scenario("rotação em cada estado", ROTATION)
    for w, h in [(240, 320), (200, 280), (320, 480)]:
        run_scenario(f"viewport pequeno {w}x{h}", SMALL_VIEWPORT, w, h)
    run_scenario("multi-touch/dono/foco", MULTITOUCH)
    run_scenario("slider/toggle/label", SLIDER_OWNER)
    run_scenario("spam/abas/toast", SPAM_TABS_TOAST)
    run_scenario("re-execução/fechar", REEXEC)
    run_scenario("drag maximizado/toque duplo", DRAG_MAX, 1920, 1008)
    run_scenario("restaurar com tela encolhida", RESTORE_SHRUNK, 1920, 1008)
    run_scenario("animação adiada (girar/resize)", DEFERRED, defer=True)
    run_scenario("abertura interrompida/failsafe", DEFERRED_OPENING, defer=True)
    run_scenario("dashboard início (ícones/avatar/mapa/fps/ping)", DASHBOARD,
                 prelude=('identifyexecutor = function() return "Delta", "2.0" end\n'
                          '_G.__THUMB_CONTENT = "thumb-content-async"'))
    run_scenario("dashboard fallbacks (sem executor)", DASHBOARD_FALLBACK,
                 prelude=('_G.__FAIL_MARKET = true\n_G.__FAIL_THUMB = true\n'
                          '_G.__NO_PING = true\nEXPECT_EXECUTOR = "Desconhecido"'))
    run_scenario("dashboard executor via getexecutorname", DASHBOARD_FALLBACK,
                 prelude=('_G.__FAIL_MARKET = true\n_G.__FAIL_THUMB = true\n'
                          '_G.__NO_PING = true\n'
                          'getexecutorname = function() return "Xeno" end\n'
                          'EXPECT_EXECUTOR = "Xeno"'))

    run_scenario("scroll touch (gesto/card/toggle/slider/aba)", SCROLL,
                 820, 360)
    run_scenario("ícones novos (peças/recolor/hover)", ICONS)
    run_scenario("capa layout (banner/alturas/passivo)", COVER_LAYOUT)
    run_scenario("capa fallback PlaceId", COVER_CHECK, prelude=(
        '_G.__FAIL_IMAGE_PATTERNS = { "id=654321" }\n'
        'EXPECT_IMAGE = "rbxthumb://type=GameThumbnail&id=123456&w=768&h=432"\n'
        'EXPECT_PLACEHOLDER = false\n'
        'EXPECT_SEQUENCE = {'
        ' "rbxthumb://type=GameThumbnail&id=654321&w=768&h=432",'
        ' "rbxthumb://type=GameThumbnail&id=123456&w=768&h=432" }'))
    run_scenario("capa fallback ícone do produto", COVER_CHECK, prelude=(
        '_G.__FAIL_IMAGE_PATTERNS = { "GameThumbnail" }\n'
        '_G.__ICON_ASSET_ID = 777\n'
        'EXPECT_IMAGE = "rbxassetid://777"\n'
        'EXPECT_PLACEHOLDER = false'))
    run_scenario("capa fallback GameIcon", COVER_CHECK, prelude=(
        '_G.__FAIL_IMAGE_PATTERNS = { "GameThumbnail", "rbxassetid" }\n'
        '_G.__ICON_ASSET_ID = 777\n'
        'EXPECT_IMAGE = "rbxthumb://type=GameIcon&id=654321&w=150&h=150"\n'
        'EXPECT_PLACEHOLDER = false'))
    run_scenario("capa falha total (placeholder)", COVER_CHECK, prelude=(
        '_G.__FAIL_IMAGE_PATTERNS = { "GameThumbnail", "rbxassetid",'
        ' "GameIcon" }\n'
        '_G.__ICON_ASSET_ID = 777\n'
        'EXPECT_IMAGE = "rbxthumb://type=GameIcon&id=654321&w=150&h=150"\n'
        'EXPECT_PLACEHOLDER = true\n'
        'EXPECT_STATUS = "Sem capa disponível"'))
    run_scenario("capa mapa local Studio", COVER_CHECK, prelude=(
        'game.PlaceId = 0\ngame.GameId = 0\n'
        'EXPECT_IMAGE = ""\n'
        'EXPECT_PLACEHOLDER = true\n'
        'EXPECT_STATUS = "Sem capa (mapa local)"\n'
        'EXPECT_MAP_NAME = "Mapa local (Studio)"\n'
        'EXPECT_NO_MARKET = true'))
    run_scenario("capa via PreloadAsync", COVER_CHECK, prelude=(
        '_G.__LOAD_ON_PRELOAD = { "GameThumbnail" }\n'
        'EXPECT_IMAGE = "rbxthumb://type=GameThumbnail&id=654321&w=768&h=432"\n'
        'EXPECT_PLACEHOLDER = false\n'
        'EXPECT_PRELOAD = "GameThumbnail"'))
    run_scenario("auditoria A1/A2/A4/A6/A7/A10 (retry/utf8)", AUDIT,
                 prelude=('_G.__FAIL_MARKET = true\n_G.__FAIL_THUMB = true\n'
                          '_G.__NO_PING = true\n'
                          '__services.Players.LocalPlayer.DisplayName'
                          ' = "Énzo"'))

    # perfis de executor
    run_scenario("perfil sem getgenv/identifyexecutor", PROFILE)
    run_scenario("perfil getgenv que erra", PROFILE,
                 prelude='getgenv = function() error("sem getgenv") end')
    run_scenario("perfil getgenv não-tabela + identify que erra", PROFILE,
                 prelude=("getgenv = function() return 42 end\n"
                          'identifyexecutor = function() error("x") end'))
    run_scenario("perfil identifyexecutor presente", PROFILE,
                 prelude='identifyexecutor = function() return "Delta", "2.0" end')
    run_scenario("perfil propriedades safe-area rejeitadas", PROFILE,
                 prelude=("_G.__REJECT = { ScreenInsets = true,"
                          " SafeAreaCompatibility = true,"
                          " ClipToDeviceSafeArea = true,"
                          " IgnoreGuiInset = true }"))
    run_scenario("responsivo celular maximizado", RESPONSIVE_PHONE, 960, 324)
    run_scenario("responsivo PC maximizado", RESPONSIVE_PC, 1920, 1008)
    run_scenario("bugs maximizar B1-B8/A12", MAX_BUGS, defer=True)
    run_scenario("ciclo maximizar/minimizado", MAX_CYCLE, 960, 324)
    print("TODOS OS CENÁRIOS PASSARAM")
