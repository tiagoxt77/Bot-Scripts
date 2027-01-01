#!/usr/bin/env python3
"""Harness simulado do BotUI.lua (mock da API do Roblox via lupa).

Executa o script inteiro e testa a geometria de maximizar/restaurar/
minimizar/redimensionar em vários viewports. NÃO substitui o teste no
executor real: prova a lógica, não o render.
"""
import pathlib
from lupa import LuaRuntime

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = (ROOT / "BotUI.lua").read_text()

MOCK = r"""
math.clamp = function(v, a, b) return math.max(a, math.min(b, v)) end
loadstring = load
warn = function(...) print("[warn]", ...) end

local delays = {}
task = {
  spawn = function(fn, ...) return fn(...) end,
  wait = function() return 0 end,
  delay = function(_, fn) table.insert(delays, fn) end,
}
function runDelays() for _, fn in ipairs(delays) do fn() end delays = {} end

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
  local sig = { _fns = {}, _fired = false }
  function sig:Connect(fn)
    table.insert(self._fns, fn)
    return { Disconnect = function() end }
  end
  function sig:Once(fn)
    local conn
    conn = self:Connect(function(...)
      fn(...)
    end)
    return conn
  end
  function sig:Fire(...)
    self._fired = true
    for _, fn in ipairs(self._fns) do fn(...) end
  end
  function sig:Wait() return true end
  return sig
end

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
    if key == "AbsolutePosition" then return Vector2.new(0, 0) end
    if key == "AbsoluteContentSize" then return Vector2.new(0, 200) end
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
local player = { _waitChild = playerGui }
function player:WaitForChild(_) return playerGui end

local services = {}
services.Players = { LocalPlayer = player }
services.TweenService = {}
function services.TweenService:Create(obj, _, props)
  local tween = { Completed = newSignal() }
  function tween:Play()
    for k, v in pairs(props) do obj[k] = v end
    self.Completed:Fire("Completed")
  end
  function tween:Cancel() end
  return tween
end
services.UserInputService = {
  InputBegan = newSignal(), InputChanged = newSignal(),
  InputEnded = newSignal(),
}
services.TextService = {}
function services.TextService:GetTextSize() return Vector2.new(120, 16) end
services.GuiService = {}
function services.GuiService:GetGuiInset()
  return Vector2.new(0, 36), Vector2.new(0, 0)
end
function services.GuiService:GetScreenResolution()
  return Vector2.new(1280, 720)
end
services.ContextActionService = {
  BindActionAtPriority = function() end,
  UnbindAction = function() end,
}
game = {}
function game:GetService(name) return services[name] end
_G.__services = services
_G.__playerGui = playerGui
"""

SCENARIO = r"""
local vpW, vpH = VP_W, VP_H
-- ScreenGui nasce com AbsoluteSize 0 no mock; o script usa fallback e
-- depois ajusta pelo sinal. Pré-criamos o tamanho via hook no Instance.new
-- não é possível, então executamos e em seguida fixamos o viewport.
local Bot = assert(loadstring(SOURCE))()
runDelays()
local gui = __playerGui:FindFirstChild("BotUI")
assert(gui, "ScreenGui não criada")
gui:SetAbsoluteSizeForTest(Vector2.new(vpW, vpH))
runDelays()

local function find(parent, name)
  for _, c in ipairs(parent:GetChildren()) do
    if c.Name == name then return c end
    local found = find(c, name)
    if found then return found end
  end
  return nil
end
local root = find(gui, "Root")
local window = find(gui, "Window")
local titleBar = find(gui, "TitleBar")
local maximizeBtn = find(gui, "Maximize")
local minimizeBtn = find(gui, "Minimize")
local floatBtn = find(gui, "BotFloatButton")
local sidebar = find(gui, "Sidebar")
local pages = find(gui, "Pages")
local list = find(gui, "List")
assert(root and maximizeBtn and floatBtn and list, "peças da UI faltando")
assert(gui.IgnoreGuiInset == false, "IgnoreGuiInset deveria ser false")
assert(gui.ScreenInsets == Enum.ScreenInsets.CoreUISafeInsets,
  "ScreenInsets deveria ser CoreUISafeInsets")
assert(root.Visible == true, "janela deveria nascer visível")
assert(floatBtn.Visible == true, "botão flutuante deveria estar visível")

local function pos() return root.Position.X.Offset, root.Position.Y.Offset end
local function size() return root.Size.X.Offset, root.Size.Y.Offset end

-- posição/tamanho antes de maximizar (para conferir restauração exata)
local beforeX, beforeY = pos()
local beforeW, beforeH = size()

maximizeBtn.MouseButton1Click:Fire()
local x, y = pos()
local w, h = size()
assert(y >= 12, "maximizado: topo colado/em cima da topbar y=" .. y)
assert(x >= 12, "maximizado: esquerda colada x=" .. x)
assert(x + w <= vpW - 12 + 0.01, "maximizado: direita colada " .. (x + w) .. " vs " .. vpW)
assert(y + h <= vpH - 12 + 0.01, "maximizado: baixo colado " .. (y + h) .. " vs " .. vpH)
assert(w <= 1180 and h <= 800, "maximizado sem teto: " .. w .. "x" .. h)
assert(floatBtn.Visible == false, "flutuante deveria sumir maximizado")
local contentW = list.Size.X.Offset
assert(contentW <= 640, "coluna de conteúdo estourou: " .. contentW)
assert(contentW >= 200, "coluna de conteúdo pequena demais: " .. contentW)
local sidebarW = sidebar.Size.X.Offset
assert(sidebarW >= 124 and sidebarW <= 176, "sidebar fora da faixa: " .. sidebarW)
print(string.format("MAX vp=%dx%d pos=%.0f,%.0f size=%.0fx%.0f sidebar=%d content=%d",
  vpW, vpH, x, y, w, h, sidebarW, contentW))

-- esconder maximizado: flutuante volta; mostrar: some de novo
_G.__BotToggle()
assert(root.Visible == false, "janela deveria esconder")
assert(floatBtn.Visible == true, "flutuante deveria voltar escondido")
_G.__BotToggle()
assert(root.Visible == true, "janela deveria voltar")
assert(floatBtn.Visible == false, "flutuante deveria sumir de novo")

-- girar/redimensionar a tela maximizado acompanha sem colar nas bordas
gui:SetAbsoluteSizeForTest(Vector2.new(vpH, vpW))
local rx, ry = pos()
local rw, rh = size()
assert(ry >= 12 and rx >= 12 and rx + rw <= vpH - 11 and ry + rh <= vpW - 11,
  "após girar, maximizado colou nas bordas")
gui:SetAbsoluteSizeForTest(Vector2.new(vpW, vpH))

-- restaurar: exatamente tamanho/posição anteriores
maximizeBtn.MouseButton1Click:Fire()
local ax, ay = pos()
local aw, ah = size()
assert(ax == beforeX and ay == beforeY,
  string.format("restaurar moveu a janela: %.0f,%.0f -> %.0f,%.0f", beforeX, beforeY, ax, ay))
assert(aw == beforeW and ah == beforeH, "restaurar mudou o tamanho")
assert(floatBtn.Visible == true, "flutuante deveria voltar ao restaurar")

-- minimizar/voltar não move a posição
minimizeBtn.MouseButton1Click:Fire()
local mx, my = pos()
assert(mx == ax and my == ay, "minimizar moveu a janela")
minimizeBtn.MouseButton1Click:Fire()
local nx, ny = pos()
assert(nx == ax and ny == ay, "voltar do minimizado moveu a janela")

-- redimensionar pelo canto: tamanho muda, posição não
local handle = find(gui, "ResizeHandle")
local input = { UserInputType = Enum.UserInputType.MouseButton1,
  Position = Vector2.new(500, 300) }
handle.InputBegan:Fire(input)
__services.UserInputService.InputChanged:Fire({
  UserInputType = Enum.UserInputType.MouseMovement,
  Position = Vector2.new(560, 340) })
__services.UserInputService.InputEnded:Fire(input)
local ex, ey = pos()
local ew, eh = size()
assert(ex == ax and ey == ay, "redimensionar moveu a janela")
local expectW = math.min(aw + 60, vpW - math.max(ax, 0) - 8)
local expectH = math.max(math.min(240, vpH - 16),
  math.min(ah + 40, vpH - math.max(ay, 0) - 8))
assert(ew == expectW and eh == expectH,
  string.format("resize errado: %dx%d -> %dx%d", aw, ah, ew, eh))
print("OK vp=" .. vpW .. "x" .. vpH)
"""


def run(w, h):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.globals().SOURCE = SOURCE
    lua.globals().__VP_W = w
    lua.globals().__VP_H = h
    lua.execute(MOCK)
    lua.execute(SCENARIO.replace("VP_W", str(w)).replace("VP_H", str(h)))


if __name__ == "__main__":
    # viewports = área segura (abaixo da topbar), como a ScreenGui vê
    for w, h in [(960, 324), (1920, 1008), (1280, 684), (640, 284),
                 (390, 700), (2560, 1404)]:
        run(w, h)
    assert "CanvasGroup" not in SOURCE.split("Como usar:")[1], \
        "CanvasGroup voltou ao código"
    print("TODOS OS CENÁRIOS PASSARAM")
