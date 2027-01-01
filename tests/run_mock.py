#!/usr/bin/env python3
"""Harness simulado do BotUI.lua (mock da API do Roblox via lupa).

Executa o script inteiro e testa geometria, rotação em cada estado,
multi-touch/dono de input, re-execução, perfis de executor, slider,
toasts e animações com tween adiado. NÃO substitui o teste no
executor real: prova a lógica, não o render.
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
  MouseButton1Up = true, MouseButton1Click = true, InputBegan = true,
  InputChanged = true, InputEnded = true,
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
      return Vector2.new(
        parentAbs.X * size.X.Scale + size.X.Offset,
        parentAbs.Y * size.Y.Scale + size.Y.Offset)
    end
    if key == "AbsolutePosition" then
      local abs = rawget(self, "_absPos")
      if abs then return abs end
      local pos = self._props.Position
      if pos then return Vector2.new(pos.X.Offset, pos.Y.Offset) end
      return Vector2.new(0, 0)
    end
    if key == "AbsoluteContentSize" then
      local parent = rawget(self, "_parent")
      local count = 0
      if parent then
        for _, c in ipairs(parent._children) do
          local cn = c._props.ClassName
          if cn ~= "UIListLayout" and cn ~= "UIPadding" then
            count = count + 1
          end
        end
      end
      return Vector2.new(0, count * 44)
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
    if key == "Parent" then
      local old = rawget(self, "_parent")
      if old then
        for i, c in ipairs(old._children) do
          if c == self then table.remove(old._children, i) break end
        end
      end
      rawset(self, "_parent", value)
      self._props.Parent = value
      if value then table.insert(value._children, self) end
      return
    end
    self._props[key] = value
    if key == "Size" or key == "Position" then
      local sig = self._signals["AbsoluteSize"]
      if sig then sig:Fire() end
    end
  end,
}

Instance = {}
function Instance.new(className)
  local obj = { _props = { ClassName = className, Visible = true },
    _children = {}, _signals = {} }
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
  return { Name = _G.__MAP_NAME or "Mapa de Teste", Id = placeId }
end
function services.MarketplaceService:GetProductInfo(placeId)
  return self:GetProductInfoAsync(placeId)
end
services.TweenService = {}
function services.TweenService:Create(obj, _, props)
  local tween = { Completed = newSignal(), _obj = obj, _props = props,
    _done = false }
  function tween:Play()
    if _G.__DEFER then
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
game = { PlaceId = 123456, JobId = "abcdef12-3456-7890-abcd-ef1234567890" }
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
assert(floatBtn.Visible == true, "botão flutuante deveria estar visível")

local beforeX, beforeY = posOf(root)
local beforeW, beforeH = sizeOf(root)

maximizeBtn.MouseButton1Click:Fire()
local x, y = posOf(root)
local w, h = sizeOf(root)
assert(y >= 12, "maximizado: topo colado y=" .. y)
assert(x >= 12, "maximizado: esquerda colada x=" .. x)
assert(x + w <= vpW - 12 + 0.01, "maximizado: direita colada")
assert(y + h <= vpH - 12 + 0.01, "maximizado: baixo colado")
assert(w <= 1180 and h <= 800, "maximizado sem teto: " .. w .. "x" .. h)
assert(floatBtn.Visible == false, "flutuante deveria sumir maximizado")
local contentW = list.Size.X.Offset
assert(contentW <= 640, "coluna de conteúdo estourou: " .. contentW)
assert(contentW >= 200, "coluna de conteúdo pequena demais: " .. contentW)
local sidebarW = sidebar.Size.X.Offset
assert(sidebarW >= 132 and sidebarW <= 176, "sidebar fora da faixa: " .. sidebarW)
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

maximizeBtn.MouseButton1Click:Fire()
local ax, ay = posOf(root)
local aw, ah = sizeOf(root)
assert(ax == beforeX and ay == beforeY,
  string.format("restaurar moveu: %.0f,%.0f -> %.0f,%.0f", beforeX, beforeY, ax, ay))
assert(aw == beforeW and ah == beforeH, "restaurar mudou o tamanho")
assert(floatBtn.Visible == true, "flutuante deveria voltar ao restaurar")

minimizeBtn.MouseButton1Click:Fire()
local mx, my = posOf(root)
assert(mx == ax and my == ay, "minimizar moveu a janela")
minimizeBtn.MouseButton1Click:Fire()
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
local expectW = math.min(aw + 60, vpW - math.max(ax, 0) - 8)
local expectH = math.max(math.min(240, vpH - 16),
  math.min(ah + 40, vpH - math.max(ay, 0) - 8))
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
minimizeBtn.MouseButton1Click:Fire()
local _, minY = posOf(root)
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
local _, minY2 = posOf(root)
assert(minY2 == minY, "girar minimizado moveu a janela")
local _, minH = sizeOf(root)
assert(minH == 43, "minimizado deveria ter altura de título: " .. minH)
minimizeBtn.MouseButton1Click:Fire()
gui:SetAbsoluteSizeForTest(Vector2.new(1280, 684))

-- minimizado + maximizado girando (achado 1)
maximizeBtn.MouseButton1Click:Fire()
minimizeBtn.MouseButton1Click:Fire()
gui:SetAbsoluteSizeForTest(Vector2.new(684, 1280))
assertInside(684, 1280, "min+max girado")
local mmW, mmH = sizeOf(root)
assert(mmH == 43, "min+max girado: altura deveria ser título, veio " .. mmH)
assert(mmW == 684 - 24, "min+max girado: largura deveria acompanhar, veio " .. mmW)
assert(body.Visible == false, "min+max: body deveria estar escondido")
-- voltar do minimizado já na tela girada: altura maximizada nova
minimizeBtn.MouseButton1Click:Fire()
local _, fullH = sizeOf(root)
assert(fullH == 800, "voltar do min+max girado: altura " .. fullH)
assertInside(684, 1280, "max girado após voltar")
maximizeBtn.MouseButton1Click:Fire()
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
maximizeBtn.MouseButton1Click:Fire()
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
find(gui, "Maximize").MouseButton1Click:Fire()
x, y = posOf(root)
w, h = sizeOf(root)
assert(x >= 12 and y >= 12 and x + w <= VP_W - 12 + 0.01
  and y + h <= VP_H - 12 + 0.01,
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
assert(w1 == w0 + 60 and h1 == h0 + 40, "dono não redimensionou")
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

-- dono do slider: segundo dedo não move nem encerra
local hits = findAll(gui, "SliderHit")
local tracks = findAll(gui, "SliderTrack")
local hit, track = hits[3], tracks[3] -- home, settings, decimal
track:SetAbsoluteSizeForTest(Vector2.new(200, 6))
track:SetAbsolutePositionForTest(Vector2.new(100, 0))
slider.Set(0)
local f1, f2 = touch(150, 0), touch(280, 0)
hit.InputBegan:Fire(f1)
assert(approx(slider.Get(), 0.3, 0.001), "toque inicial do slider: " .. slider.Get())
hit.InputBegan:Fire(f2)
touchMove(f2, 100, 0)
assert(approx(slider.Get(), 0.3, 0.001), "segundo dedo moveu o slider")
touchEnd(f2)
assert(sinkCount() == 1, "segundo dedo encerrou o slider")
touchMove(f1, 300, 0)
assert(approx(slider.Get(), 1, 0.001), "dono não moveu o slider até o fim")
touchEnd(f1)
assert(sinkCount() == 0, "sink vazou após slider")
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
maximizeBtn.MouseButton1Click:Fire()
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
maximizeBtn.MouseButton1Click:Fire()
minimizeBtn.MouseButton1Click:Fire()
sleepReal(0.4) -- fora da janela de toque duplo do arrasto anterior
local mmx, mmy = posOf(root)
local f2 = touch(mmx + 100, mmy + 20)
dragArea.InputBegan:Fire(f2)
touchMove(f2, mmx + 160, mmy + 80)
local w2, h2 = sizeOf(root)
assert(h2 == 43, "drag min+max restaurou altura sem body: " .. h2)
assert(body.Visible == false, "drag min+max mostrou o body")
touchEnd(f2)
minimizeBtn.MouseButton1Click:Fire()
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
maximizeBtn.MouseButton1Click:Fire()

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
assert(w4 == defW + 60 and h4 == defH + 40,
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
find(gui, "Maximize").MouseButton1Click:Fire()
-- tela encolhe maximizado; restaurar limita pelo espaço restante (6)
gui:SetAbsoluteSizeForTest(Vector2.new(800, 600))
find(gui, "Maximize").MouseButton1Click:Fire()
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
maximizeBtn.MouseButton1Click:Fire()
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
maximizeBtn.MouseButton1Click:Fire() -- começa a restaurar (tween pendente)
local handle = find(gui, "ResizeHandle")
local finger = touch(900, 500)
handle.InputBegan:Fire(finger)
local w0, h0 = sizeOf(root)
touchMove(finger, 840, 460)
local w1, h1 = sizeOf(root)
assert(w1 == w0 - 60 and h1 == h0 - 40, "resize durante animação não assumiu")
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
assert(find(gui, "JobIdValue").Text:find("abcdef12", 1, true),
  "jobId curto: " .. find(gui, "JobIdValue").Text)
assert(find(gui, "ExecutorValue").Text == "Delta 2.0",
  "executor: " .. find(gui, "ExecutorValue").Text)
assert(find(gui, "PlatformValue").Text == "Toque (mobile)",
  "plataforma: " .. find(gui, "PlatformValue").Text)
assert(find(gui, "BotVersionValue").Text == "v0.5.0")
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
find(gui, "MódulosTab").MouseButton1Click:Fire()
assert(connectedCount(renderStepped) == 0,
  "RenderStepped deveria desconectar fora do Início")
_G.__PING_SECONDS = 0.099
runDelaySteps(3)
assert(find(gui, "PingValue").Text == "42 ms",
  "ping atualizou fora da aba: " .. find(gui, "PingValue").Text)
find(gui, "InícioTab").MouseButton1Click:Fire()
assert(connectedCount(renderStepped) == 1, "RenderStepped deveria religar")
runDelays()
assert(find(gui, "PingValue").Text == "99 ms",
  "ping ao voltar: " .. find(gui, "PingValue").Text)

-- minimizar e esconder também pausam; voltar religa
find(gui, "Minimize").MouseButton1Click:Fire()
assert(connectedCount(renderStepped) == 0, "minimizado deveria pausar")
find(gui, "Minimize").MouseButton1Click:Fire()
assert(connectedCount(renderStepped) == 1, "voltar deveria religar")
Bot:Toggle()
assert(connectedCount(renderStepped) == 0, "escondido deveria pausar")
Bot:Toggle()
assert(connectedCount(renderStepped) == 1, "mostrar deveria religar")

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
    assert 'Version = "v0.5.0"' in SOURCE, "versão não atualizada"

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
    print("TODOS OS CENÁRIOS PASSARAM")
