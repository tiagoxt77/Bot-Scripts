--[[
	Bot — UI v0.3.5
	Tema preto e branco, janela arrastável e redimensionável,
	minimizar / maximizar / fechar, animações e transições.

	v0.3.5 — maximizar corrigido de verdade (causa-raiz):
		- Causa do título embaixo da topbar: o código lia o SEGUNDO
		  retorno do GuiService:GetGuiInset() (inset inferior-direito,
		  ~0) como se fosse a altura da barra superior, e ainda usava
		  IgnoreGuiInset=true, que joga a UI para baixo da topbar
		  (vira DeviceSafeInsets). Agora a ScreenGui fica no padrão
		  seguro do Roblox (CoreUISafeInsets: abaixo da topbar e fora
		  do notch) e o inset, quando necessário, é lido do PRIMEIRO
		  retorno, na hora do uso (não uma vez só ao carregar)
		- Maximizado não é mais fullscreen colado nas bordas: margem
		  de 12px, teto de 1180x800 centralizado, título e botões
		  sempre visíveis e clicáveis
		- Conteúdo em coluna central de no máximo 640px (o limite
		  antigo, 840px, era maior que a largura lógica do celular e
		  nunca limitava nada); sidebar proporcional à janela
		  (124-176px); watermark discreta
		- Botão flutuante some com a janela maximizada visível e
		  volta quando ela é escondida ou restaurada
		- Restaurar volta exatamente ao tamanho/posição anteriores

	v0.3.4 — a UI sempre aparece:
		- Botão "Bot" de emergência criado antes de tudo: se algo
		  falhar na montagem, ele continua na tela e mostra/esconde
		- ScreenGui forçado Enabled e janela Visible na criação
		- Failsafe de abertura também recentraliza se a janela
		  estiver fora da tela e garante o botão flutuante visível
		- Print de checkpoint no console ao carregar

	v0.3.3 — tela cheia e redimensionar corrigidos:
		- Maximizado respeita a barra superior do Roblox (título e
		  botões não ficam mais embaixo dos ícones do jogo) e o
		  conteúdo fica numa coluna central de no máximo 840px,
		  sem esticar os cards pela tela inteira
		- Alças de redimensionar são botões de verdade (borda
		  direita/inferior/canto, 16-40px) e funcionam também
		  maximizado: arrastar sai do maximizado e redimensiona
		- Arrastar a barra de título maximizado restaura a janela
		- Sidebar do celular mais larga: "Configurações" não corta
		- Botão flutuante foi para baixo, no centro (não fica mais
		  embaixo da barra do Roblox)

	v0.3.2 — minimizar nunca move a janela + resize refeito:
		- Restaurar do minimizado não reposiciona mais a janela
		  (o ajuste "caber na tela" puxava o menu pra cima);
		  minimizar/voltar mudam só a altura, posição intocada
		- Mudança de tela e failsafe também não puxam pra cima
		- Redimensionar pelas bordas direita/inferior e pelo canto,
		  tamanho mínimo menor (340x240), limite pelo espaço que
		  resta na tela, indicador de tamanho durante o arrasto e
		  toque duplo no canto volta ao tamanho padrão

	v0.3.1 — geometria e animações refeitas (menu subia sozinho):
		- Janela ancorada no canto superior esquerdo: minimizar,
		  restaurar e redimensionar mudam SÓ o tamanho, a posição
		  não se mexe (antes o centro era recalculado e o menu
		  "subia sozinho" a cada animação)
		- Sem easing Back (overshoot) e sem escala na janela:
		  animações curtas e suaves, só posição/tamanho/sombra
		- Sidebar com largura fixa por tamanho de tela (não muda
		  no meio da animação de redimensionar/minimizar)
		- Toast sem escala, página desliza menos

	v0.3.0 — compatibilidade celular/PC/qualquer executor:
		- Arrastar/redimensionar/slider não movem mais a câmera:
		  superfícies com Active=true + sink de input durante o arrasto
		- Janela dimensionada pela tela (celular: máx. 500x320),
		  sempre centralizada e dentro da tela ao girar/redimensionar
		- Botão flutuante "Bot" no topo para mostrar/esconder no
		  celular (sem depender de RightShift)
		- Alvos de toque maiores: botões da janela, abas, toggle,
		  slider e alça de redimensionar
		- Minimizar/restaurar com clamp de tela e chrome atualizado
		  no início da animação

	v0.2.2 — correção pelo print do Enzo (só o contorno aparecia):
		- CanvasGroup removido de TODA a UI (janela, corpo, páginas,
		  sombra e toasts viram Frame comum). No ambiente dele o
		  CanvasGroup não renderizava o conteúdo, só o UIStroke
		  da borda — era o "traço branco" na tela.
		- Fades refeitos sem GroupTransparency: sombra anima camada
		  por camada; janela/páginas/toasts animam escala e posição.

	v0.2.1 — correção do "traço branco" ao executar:
		- UI volta a ser parentada no PlayerGui (gethui removido:
		  em alguns executores o ScreenGui não renderiza lá dentro)
		- Janela nasce visível; a abertura anima escala/posição/sombra,
		  sem depender de tween de transparência para aparecer
		- Failsafe de abertura força visibilidade após 1s
		- Clique duplo sem input.ClickCount (membro inexistente)
		- Delta de arrastar convertido para Vector2 (era Vector3)
		- Conteúdo protegido com pcall: erro não some com a janela

	v0.2.0 — auditoria completa e correção de bugs:
		- Sombra refeita em camadas (queda suave, sem retângulo duro)
		- IgnoreGuiInset: janela centraliza de verdade e o maximizar
		  não vaza para fora da tela
		- Ícones desenhados com Frames (sem glifos que viram "tofu")
		- LayoutOrder explícito nos componentes (a lista não embaralha)
		- Gerenciador de tweens: animações não brigam entre si
		- Arrastar com limite de tela; redimensionar segue o cursor
		  com o canto superior esquerdo fixo; minimizar mantém o topo
		- Sidebar responsiva em janelas estreitas
		- Slider com área de clique maior e callback só quando muda
		- Toasts com altura dinâmica e limite de 4 simultâneos
		- Reexecutar o script limpa a cópia anterior (conexões inclusas)

	Como usar:
		- Loadstring (raw do GitHub), ou
		- LocalScript em StarterPlayerScripts / StarterGui no Studio.

	Tecla RightShift: mostrar / esconder a janela.
	Fechar (X): encerra a UI de vez.

	API:
		local tab = Bot:CreateTab("Nome")
		tab:AddLabel("Texto")
		tab:AddButton("Texto", function() end)
		tab:AddToggle("Texto", false, function(state) end)
		tab:AddSlider("Texto", 0, 100, 50, function(value) end)
		Bot:Notify("Título", "Mensagem")
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Ambiente global (executor ou _G) para limpar cópias anteriores
local env = _G
pcall(function()
	if getgenv then
		local candidate = getgenv()
		if type(candidate) == "table" then
			env = candidate
		end
	end
end)
if env.__BotUICleanup then
	pcall(env.__BotUICleanup)
	env.__BotUICleanup = nil
end

----------------------------------------------------------------------
-- Configuração e tema
----------------------------------------------------------------------

local CONFIG = {
	Name = "Bot",
	Version = "v0.3.5",
	Width = 560,
	Height = 360,
	MinWidth = 340,
	MinHeight = 240,
	TitleBarHeight = 42,
	SidebarWidth = 132,
	SidebarWidthSmall = 124,
	SidebarWidthMax = 176,
	MaxContentWidth = 640,
	MaximizeMargin = 12,
	MaxWindowWidth = 1180,
	MaxWindowHeight = 800,
	ToggleKey = Enum.KeyCode.RightShift,
}

local THEME = {
	Background = Color3.fromRGB(12, 12, 12),
	Surface = Color3.fromRGB(26, 26, 26),
	SurfaceHover = Color3.fromRGB(38, 38, 38),
	SurfaceActive = Color3.fromRGB(245, 245, 245),
	Border = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(245, 245, 245),
	TextMuted = Color3.fromRGB(165, 165, 165),
	TextDark = Color3.fromRGB(12, 12, 12),
	Track = Color3.fromRGB(52, 52, 52),
}

local animSpeed = 1 -- multiplicador de duração (ajustável em Configurações)
local shadowEnabled = true

----------------------------------------------------------------------
-- Tweens com cancelamento (animações nunca brigam pela mesma propriedade)
----------------------------------------------------------------------

local activeTweens = {} -- [objeto] = { [propriedade] = Tween }

local function cancelTweens(object, properties)
	local perObject = activeTweens[object]
	if not perObject then
		return
	end
	if properties then
		for property in pairs(properties) do
			if perObject[property] then
				perObject[property]:Cancel()
				perObject[property] = nil
			end
		end
	else
		for property, t in pairs(perObject) do
			t:Cancel()
			perObject[property] = nil
		end
	end
end

local function tween(object, duration, properties, style, direction)
	cancelTweens(object, properties)
	if duration <= 0 then
		for property, value in pairs(properties) do
			object[property] = value
		end
		return nil
	end
	local info = TweenInfo.new(
		duration * animSpeed,
		style or Enum.EasingStyle.Quint,
		direction or Enum.EasingDirection.Out
	)
	local t = TweenService:Create(object, info, properties)
	activeTweens[object] = activeTweens[object] or {}
	for property in pairs(properties) do
		activeTweens[object][property] = t
	end
	t.Completed:Once(function()
		local perObject = activeTweens[object]
		if perObject then
			for property in pairs(properties) do
				if perObject[property] == t then
					perObject[property] = nil
				end
			end
		end
	end)
	t:Play()
	return t
end

----------------------------------------------------------------------
-- Helpers de construção
----------------------------------------------------------------------

local connections = {}

-- Enquanto arrasta janela/slider, o jogo não recebe o toque/mouse
-- (sem isso a câmera gira junto no celular e no PC)
local sinkCount = 0
local function sinkGameInput(on)
	if on then
		sinkCount = sinkCount + 1
		if sinkCount == 1 then
			pcall(function()
				ContextActionService:BindActionAtPriority(
					"BotInputSink",
					function()
						return Enum.ContextActionResult.Sink
					end,
					false,
					Enum.ContextActionPriority.High.Value,
					Enum.UserInputType.Touch,
					Enum.UserInputType.MouseMovement,
					Enum.UserInputType.MouseButton1
				)
			end)
		end
	else
		sinkCount = math.max(sinkCount - 1, 0)
		if sinkCount == 0 then
			pcall(function()
				ContextActionService:UnbindAction("BotInputSink")
			end)
		end
	end
end

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

local function create(className, properties, parent)
	local obj = Instance.new(className)
	for key, value in pairs(properties) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent, transparency, color)
	return create("UIStroke", {
		Color = color or THEME.Border,
		Thickness = 1,
		Transparency = transparency or 0.85,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function padding(parent, amount)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, amount),
		PaddingBottom = UDim.new(0, amount),
		PaddingLeft = UDim.new(0, amount),
		PaddingRight = UDim.new(0, amount),
	}, parent)
end

local function sheen(parent)
	local frame = create("Frame", {
		Name = "Sheen",
		Size = UDim2.new(1, 0, 0, 90),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.965,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	}, parent)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, frame)
	return frame
end

-- Hover + clique: inversão preto/branco, transparência e escala
local function addButtonEffects(button, opts)
	local scale = create("UIScale", { Scale = 1 }, button)
	local hovering = false
	local function apply()
		tween(button, 0.18, {
			BackgroundColor3 = hovering and opts.hover or opts.normal,
			BackgroundTransparency = hovering and (opts.hoverTransparency or 0)
				or (opts.normalTransparency or 0),
		})
		if opts.normalText then
			tween(button, 0.18, {
				TextColor3 = hovering and opts.hoverText or opts.normalText,
			})
		end
		if opts.onHover then
			opts.onHover(hovering)
		end
	end
	connect(button.MouseEnter, function()
		hovering = true
		apply()
	end)
	connect(button.MouseLeave, function()
		hovering = false
		apply()
		tween(scale, 0.15, { Scale = 1 })
	end)
	connect(button.MouseButton1Down, function()
		tween(scale, 0.1, { Scale = 0.94 })
	end)
	connect(button.MouseButton1Up, function()
		tween(scale, 0.15, { Scale = 1 })
	end)
end

local function addPressScale(button)
	local scale = create("UIScale", { Scale = 1 }, button)
	connect(button.MouseButton1Down, function()
		tween(scale, 0.1, { Scale = 0.96 })
	end)
	connect(button.MouseButton1Up, function()
		tween(scale, 0.15, { Scale = 1 })
	end)
	connect(button.MouseLeave, function()
		tween(scale, 0.15, { Scale = 1 })
	end)
end

-- Ícones desenhados com Frames (sem depender de glifo de fonte)
local function buildIcon(holder, kind)
	for _, child in ipairs(holder:GetChildren()) do
		child:Destroy()
	end
	local parts = {} -- { obj = ..., isStroke = bool }
	local function bar(w, h, x, y, rotation)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, x or 0, 0.5, y or 0),
			Size = UDim2.fromOffset(w, h),
			Rotation = rotation or 0,
			BackgroundColor3 = THEME.Text,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, holder)
		corner(f, 1)
		table.insert(parts, { obj = f, isStroke = false })
		return f
	end
	local function outline(w, h, x, y)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, x or 0, 0.5, y or 0),
			Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, holder)
		corner(f, 2)
		local s = create("UIStroke", {
			Color = THEME.Text,
			Thickness = 1.6,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, f)
		table.insert(parts, { obj = s, isStroke = true })
		return f
	end

	if kind == "minimize" then
		bar(12, 2, 0, 3)
	elseif kind == "plus" then
		bar(12, 2, 0, 0)
		bar(2, 12, 0, 0)
	elseif kind == "maximize" then
		outline(11, 11, 0, 0)
	elseif kind == "restore" then
		outline(9, 9, 2, -2)
		outline(9, 9, -2, 2)
	elseif kind == "close" then
		bar(13, 2, 0, 0, 45)
		bar(13, 2, 0, 0, -45)
	end

	return function(color)
		for _, part in ipairs(parts) do
			if part.isStroke then
				tween(part.obj, 0.18, { Color = color })
			else
				tween(part.obj, 0.18, { BackgroundColor3 = color })
			end
		end
	end
end

----------------------------------------------------------------------
-- Janela
----------------------------------------------------------------------

local guiParent = playerGui

local old = playerGui:FindFirstChild("BotUI")
if old then
	old:Destroy()
end

local gui = create("ScreenGui", {
	Name = "BotUI",
	ResetOnSpawn = false,
	DisplayOrder = 10,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, guiParent)
-- Área segura do Roblox (CoreUISafeInsets, o padrão): a ScreenGui já
-- nasce abaixo da topbar e fora do notch. IgnoreGuiInset=true fazia o
-- contrário (DeviceSafeInsets: embaixo da topbar) e obrigava a somar o
-- inset na mão — foi assim que o título maximizado ficou escondido.
-- Cada propriedade em pcall separado: executor/cliente antigo que não
-- conhecer alguma delas mantém o padrão seguro em vez de quebrar.
pcall(function()
	gui.IgnoreGuiInset = false
end)
pcall(function()
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
end)
pcall(function()
	gui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
end)
pcall(function()
	gui.ClipToDeviceSafeArea = false
end)
gui.Enabled = true
print("[Bot] Carregando UI " .. CONFIG.Version)

-- Botão de emergência: nasce antes da janela, então mesmo se a
-- montagem falhar no meio ele fica na tela para mostrar/esconder.
local emergencyButton = create("TextButton", {
	Name = "BotEmergencyButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(64, 30),
	BackgroundColor3 = THEME.Background,
	BackgroundTransparency = 0.12,
	Text = "Bot",
	TextColor3 = THEME.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	Visible = true,
	ZIndex = 40,
}, gui)
corner(emergencyButton, 15)
stroke(emergencyButton, 0.75)
emergencyButton.MouseButton1Click:Connect(function()
	if env.__BotToggle then
		env.__BotToggle()
	end
end)

local function viewportSize()
	local size = gui.AbsoluteSize
	if size.X < 10 or size.Y < 10 then
		local ok, resolution = pcall(function()
			return GuiService:GetScreenResolution()
		end)
		if ok and resolution and resolution.X >= 10 then
			size = resolution
		else
			size = Vector2.new(1280, 720)
		end
	end
	return size
end

local viewport = viewportSize()

local function computeWindowSize(vp)
	local smallScreen = vp.X < 760 or vp.Y < 460
	local maxWidth = smallScreen and 500 or CONFIG.Width
	local maxHeight = smallScreen and 320 or CONFIG.Height
	return Vector2.new(
		math.clamp(math.min(maxWidth, vp.X - 16), 200, maxWidth),
		math.clamp(math.min(maxHeight, vp.Y - 16), 200, maxHeight)
	)
end

-- Altura da topbar DENTRO das coordenadas desta ScreenGui.
-- Com CoreUISafeInsets a origem já fica abaixo da topbar: inset = 0.
-- Se algum ambiente forçar IgnoreGuiInset, lê o PRIMEIRO retorno do
-- GetGuiInset() (top-left; o segundo é o bottom-right, ~0 — ler o
-- segundo foi o bug da v0.3.4). Lido na hora do uso, nunca cacheado:
-- girar o celular ou a topbar mudar invalida qualquer valor guardado.
local function topInset()
	local ignoring = false
	pcall(function()
		ignoring = gui.IgnoreGuiInset == true
	end)
	if not ignoring then
		return 0
	end
	local insetY = 36
	pcall(function()
		local topLeft = GuiService:GetGuiInset()
		if topLeft and topLeft.Y then
			insetY = math.max(topLeft.Y, 36)
		end
	end)
	return math.clamp(insetY, 0, 96)
end

local startSize = computeWindowSize(viewport)
local startWidth, startHeight = startSize.X, startSize.Y

local root = create("Frame", {
	Name = "Root",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(
		(viewport.X - startWidth) / 2,
		(viewport.Y - startHeight) / 2 + 24
	),
	Size = UDim2.fromOffset(startWidth, startHeight),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = true,
}, gui)

-- Sombra em camadas: queda suave em vez de um retângulo duro
local shadowHolder = create("Frame", {
	Name = "Shadow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 4),
	Size = UDim2.new(1, 64, 1, 64),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 0,
}, root)

local SHADOW_LAYERS = 7
local shadowLayers = {}
for i = 1, SHADOW_LAYERS do
	local inset = i * 3
	local target = 0.76 + (i - 1) * 0.028
	local layer = create("Frame", {
		Name = "ShadowLayer" .. i,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, i * 1.1),
		Size = UDim2.new(1, inset * 2 - 64, 1, inset * 2 - 64),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 0,
	}, shadowHolder)
	corner(layer, 14 + inset * 0.7)
	table.insert(shadowLayers, { layer = layer, target = target })
end

-- alpha 1 = sombra visível, alpha 0 = sombra invisível
local function fadeShadow(alpha, duration)
	for _, entry in ipairs(shadowLayers) do
		tween(entry.layer, duration, {
			BackgroundTransparency = 1 - (1 - entry.target) * alpha,
		})
	end
end

local function setShadowInstant(alpha)
	for _, entry in ipairs(shadowLayers) do
		cancelTweens(entry.layer)
		entry.layer.BackgroundTransparency = 1 - (1 - entry.target) * alpha
	end
end

local window = create("Frame", {
	Name = "Window",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = THEME.Background,
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true,
	ZIndex = 1,
}, root)
corner(window, 14)
stroke(window, 0.8)
sheen(window)

----------------------------------------------------------------------
-- Barra de título
----------------------------------------------------------------------

local titleBar = create("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, CONFIG.TitleBarHeight),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 3,
}, window)

local logo = create("TextLabel", {
	Name = "Logo",
	Position = UDim2.fromOffset(12, 9),
	Size = UDim2.fromOffset(24, 24),
	BackgroundColor3 = THEME.SurfaceActive,
	Text = "B",
	TextColor3 = THEME.TextDark,
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	BorderSizePixel = 0,
	ZIndex = 4,
}, titleBar)
corner(logo, 7)

create("TextLabel", {
	Name = "Title",
	Position = UDim2.fromOffset(44, 5),
	Size = UDim2.new(0, 200, 0, 18),
	BackgroundTransparency = 1,
	Text = CONFIG.Name,
	TextColor3 = THEME.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
}, titleBar)

create("TextLabel", {
	Name = "Version",
	Position = UDim2.fromOffset(44, 23),
	Size = UDim2.new(0, 200, 0, 12),
	BackgroundTransparency = 1,
	Text = CONFIG.Version,
	TextColor3 = THEME.TextMuted,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
}, titleBar)

local function windowButton(name, iconKind, order)
	local button = create("TextButton", {
		Name = name,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8 - (order * 38), 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = THEME.Surface,
		BackgroundTransparency = 0.25,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, titleBar)
	corner(button, 8)
	stroke(button, 0.88)

	local holder = create("Frame", {
		Name = "Icon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 6,
	}, button)

	local setIconColor = buildIcon(holder, iconKind)
	addButtonEffects(button, {
		normal = THEME.Surface,
		hover = THEME.SurfaceActive,
		normalTransparency = 0.25,
		hoverTransparency = 0,
		onHover = function(hovering)
			setIconColor(hovering and THEME.TextDark or THEME.Text)
		end,
	})

	return button, holder, function(kind)
		setIconColor = buildIcon(holder, kind)
	end
end

local closeButton = windowButton("Close", "close", 0)
local maximizeButton, _, setMaximizeIcon = windowButton("Maximize", "maximize", 1)
local minimizeButton, _, setMinimizeIcon = windowButton("Minimize", "minimize", 2)

local dragArea = create("Frame", {
	Name = "DragArea",
	Size = UDim2.new(1, -132, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 4,
}, titleBar)

local divider = create("Frame", {
	Name = "Divider",
	Position = UDim2.new(0, 12, 0, CONFIG.TitleBarHeight),
	Size = UDim2.new(1, -24, 0, 1),
	BackgroundColor3 = THEME.Border,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 3,
}, window)

----------------------------------------------------------------------
-- Corpo: sidebar + páginas
----------------------------------------------------------------------

local sidebarWidth = (viewport.X < 760 or viewport.Y < 460)
	and CONFIG.SidebarWidthSmall or CONFIG.SidebarWidth

local body = create("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(0, CONFIG.TitleBarHeight + 1),
	Size = UDim2.new(1, 0, 1, -(CONFIG.TitleBarHeight + 1)),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true,
	ZIndex = 2,
}, window)

local sidebar = create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, sidebarWidth, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
}, body)

local sidebarList = create("Frame", {
	Name = "SidebarList",
	Size = UDim2.new(1, 0, 1, -34),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
}, sidebar)
padding(sidebarList, 10)
create("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebarList)

create("TextLabel", {
	Name = "SidebarFooter",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 12, 1, -8),
	Size = UDim2.new(1, -24, 0, 16),
	BackgroundTransparency = 1,
	Text = CONFIG.Name .. " " .. CONFIG.Version,
	TextColor3 = THEME.TextMuted,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 2,
}, sidebar)

local pagesHolder = create("Frame", {
	Name = "Pages",
	Position = UDim2.fromOffset(sidebarWidth, 0),
	Size = UDim2.new(1, -sidebarWidth, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true,
	ZIndex = 2,
}, body)

local watermark = create("TextLabel", {
	Name = "Watermark",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -14, 1, -4),
	Size = UDim2.fromOffset(140, 48),
	BackgroundTransparency = 1,
	Text = CONFIG.Name,
	TextColor3 = THEME.Text,
	TextTransparency = 0.95,
	Font = Enum.Font.GothamBlack,
	TextSize = 40,
	TextXAlignment = Enum.TextXAlignment.Right,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 1,
}, pagesHolder)

-- Alça de redimensionar: pontinhos desenhados, área de toque maior
local resizeHandle = create("TextButton", {
	Name = "ResizeHandle",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -2, 1, -2),
	Size = UDim2.fromOffset(40, 40),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 7,
}, window)
local resizeEdgeRight = create("TextButton", {
	Name = "ResizeEdgeRight",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, CONFIG.TitleBarHeight),
	Size = UDim2.new(0, 16, 1, -CONFIG.TitleBarHeight - 40),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 7,
}, window)

local resizeEdgeBottom = create("TextButton", {
	Name = "ResizeEdgeBottom",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 0, 1, 0),
	Size = UDim2.new(1, -40, 0, 16),
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 7,
}, window)

local sizeIndicator = create("TextLabel", {
	Name = "SizeIndicator",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -10, 1, -48),
	Size = UDim2.fromOffset(84, 22),
	BackgroundColor3 = THEME.SurfaceActive,
	Text = "",
	TextColor3 = THEME.TextDark,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 8,
}, window)
corner(sizeIndicator, 11)

for row = 0, 2 do
	for col = 0, 2 - row do
		local dot = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -5 - col * 6, 1, -5 - row * 6),
			Size = UDim2.fromOffset(3, 3),
			BackgroundColor3 = THEME.TextMuted,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, resizeHandle)
		corner(dot, 2)
	end
end

----------------------------------------------------------------------
-- Estado da janela
----------------------------------------------------------------------

local updateFloatButton -- atribuído quando o botão flutuante é criado

local state = {
	minimized = false,
	maximized = false,
	visible = true,
	closed = false,
	animating = true, -- durante a animação de abertura
	savedPosition = nil,
	savedSize = nil,
	hiddenPosition = nil,
	restoredHeight = startHeight,
}

-- Geometria sempre pelo canto superior esquerdo: minimizar,
-- restaurar e redimensionar mudam só o tamanho, nunca a posição.
local function rootPos()
	return Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)
end

local function rootSize()
	return Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
end

local function setRootPos(pos)
	root.Position = UDim2.fromOffset(pos.X, pos.Y)
end

local function clampPos(pos, size)
	local vp = viewportSize()
	local minX = -(size.X - 90)
	return Vector2.new(
		math.clamp(pos.X, minX, math.max(minX, vp.X - 90)),
		math.clamp(pos.Y, topInset(), math.max(topInset(), vp.Y - CONFIG.TitleBarHeight))
	)
end

-- Como clampPos, mas também garante a janela inteira na tela
local function fitPos(pos, size)
	local vp = viewportSize()
	local fitted = clampPos(pos, size)
	local x, y = fitted.X, fitted.Y
	if size.X <= vp.X - 16 then
		x = math.clamp(x, 8, vp.X - size.X - 8)
	end
	if size.Y <= vp.Y - topInset() - 16 then
		y = math.clamp(y, topInset() + 8, math.max(topInset() + 8, vp.Y - size.Y - 8))
	end
	return Vector2.new(x, y)
end

local function centeredPos(size)
	local vp = viewportSize()
	return Vector2.new(
		(vp.X - size.X) / 2,
		math.max(topInset() + 8, (vp.Y - size.Y) / 2)
	)
end

local function updateChrome()
	local canResize = not state.minimized
	resizeHandle.Visible = canResize
	resizeEdgeRight.Visible = canResize
	resizeEdgeBottom.Visible = canResize
	divider.Visible = not state.minimized
end

local function minimize()
	if state.animating or state.closed then
		return
	end
	state.animating = true
	local size = rootSize()
	local vp = viewportSize()

	if not state.minimized then
		state.restoredHeight = size.Y
		state.minimized = true
		setMinimizeIcon("plus")
		updateChrome()
		local t = tween(root, 0.32, {
			Size = UDim2.fromOffset(size.X, CONFIG.TitleBarHeight + 1),
		})
		if t then
			t.Completed:Wait()
		end
		body.Visible = false
	else
		state.minimized = false
		setMinimizeIcon("minimize")
		body.Visible = true
		updateChrome()
		local targetHeight = math.min(state.restoredHeight, vp.Y - 16)
		local t = tween(root, 0.36, {
			Size = UDim2.fromOffset(size.X, targetHeight),
		})
		if t then
			t.Completed:Wait()
		end
	end

	updateChrome()
	state.animating = false
end

-- Geometria do maximizado: margem em volta, teto de tamanho e
-- centralizado no espaço útil (abaixo da topbar). Nunca fullscreen
-- colado nas bordas.
local function maximizedGeometry(vp)
	local margin = CONFIG.MaximizeMargin
	local top = topInset() + margin
	local availWidth = math.max(vp.X - margin * 2, 200)
	local availHeight = math.max(vp.Y - top - margin, 200)
	local width = math.min(availWidth, CONFIG.MaxWindowWidth)
	local height = math.min(availHeight, CONFIG.MaxWindowHeight)
	local pos = Vector2.new(
		(vp.X - width) / 2,
		top + math.max(0, (availHeight - height) / 2)
	)
	return pos, Vector2.new(width, height)
end

local function maximize()
	if state.animating or state.closed then
		return
	end
	if state.minimized then
		minimize()
		return
	end
	state.animating = true
	local vp = viewportSize()

	if not state.maximized then
		state.savedPosition = rootPos()
		state.savedSize = rootSize()
		state.maximized = true
		setMaximizeIcon("restore")
		if updateFloatButton then
			updateFloatButton()
		end
		local pos, size = maximizedGeometry(vp)
		tween(root, 0.38, {
			Position = UDim2.fromOffset(pos.X, pos.Y),
			Size = UDim2.fromOffset(size.X, size.Y),
		})
	else
		state.maximized = false
		setMaximizeIcon("maximize")
		if updateFloatButton then
			updateFloatButton()
		end
		local size = Vector2.new(
			math.min(state.savedSize.X, vp.X - 16),
			math.min(state.savedSize.Y, vp.Y - 16)
		)
		-- clampPos (não fitPos): restaurar volta EXATAMENTE à posição
		-- anterior, mesmo se ela estava parcialmente fora da tela
		local pos = clampPos(state.savedPosition, size)
		tween(root, 0.38, {
			Position = UDim2.fromOffset(pos.X, pos.Y),
			Size = UDim2.fromOffset(size.X, size.Y),
		})
	end

	updateChrome()
	task.wait(0.38 * animSpeed)
	state.animating = false
end

local function cleanup()
	for _, c in ipairs(connections) do
		c:Disconnect()
	end
	for i = #connections, 1, -1 do
		connections[i] = nil
	end
	sinkCount = 0
	pcall(function()
		ContextActionService:UnbindAction("BotInputSink")
	end)
	if env.__BotUICleanup then
		env.__BotUICleanup = nil
	end
	env.__BotToggle = nil
	gui:Destroy()
end
env.__BotUICleanup = cleanup

local function close()
	if state.closed then
		return
	end
	state.closed = true
	cancelTweens(root)
	fadeShadow(0, 0.25)
	local pos = rootPos()
	local t = tween(root, 0.25, {
		Position = UDim2.fromOffset(pos.X, pos.Y + 16),
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	if t then
		t.Completed:Wait()
	end
	cleanup()
end

local toastHolder -- declarado aqui, criado na seção de toasts

local function setVisible(visible)
	if state.closed or state.visible == visible then
		return
	end
	state.visible = visible
	if updateFloatButton then
		updateFloatButton()
	end
	if visible then
		root.Visible = true
		toastHolder.Visible = true
		local pos = state.hiddenPosition or rootPos()
		setRootPos(pos + Vector2.new(0, 12))
		setShadowInstant(0)
		if shadowEnabled then
			fadeShadow(1, 0.3)
		end
		tween(root, 0.3, {
			Position = UDim2.fromOffset(pos.X, pos.Y),
		})
	else
		state.hiddenPosition = rootPos()
		fadeShadow(0, 0.22)
		local pos = state.hiddenPosition
		local t = tween(root, 0.22, {
			Position = UDim2.fromOffset(pos.X, pos.Y + 12),
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if t then
			t.Completed:Wait()
		end
		if not state.visible and not state.closed then
			root.Visible = false
			toastHolder.Visible = false
			setRootPos(state.hiddenPosition)
		end
	end
end

connect(minimizeButton.MouseButton1Click, function()
	task.spawn(minimize)
end)
connect(maximizeButton.MouseButton1Click, function()
	task.spawn(maximize)
end)
connect(closeButton.MouseButton1Click, function()
	task.spawn(close)
end)
local lastTitleClick = 0
connect(dragArea.InputBegan, function(input)
	-- Clique duplo na barra de título alterna maximizar
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local now = os.clock()
		if now - lastTitleClick < 0.35 then
			lastTitleClick = 0
			task.spawn(maximize)
		else
			lastTitleClick = now
		end
	end
end)

connect(UserInputService.InputBegan, function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == CONFIG.ToggleKey then
		task.spawn(setVisible, not state.visible)
	end
end)

-- Botão flutuante para mostrar/esconder (essencial no celular)
local floatButton = create("TextButton", {
	Name = "BotFloatButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(64, 30),
	BackgroundColor3 = THEME.Background,
	BackgroundTransparency = 0.12,
	Text = "Bot",
	TextColor3 = THEME.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 40,
}, gui)
corner(floatButton, 15)
stroke(floatButton, 0.75)
addButtonEffects(floatButton, {
	normal = THEME.Background,
	hover = THEME.SurfaceActive,
	normalTransparency = 0.12,
	hoverTransparency = 0,
	normalText = THEME.Text,
	hoverText = THEME.TextDark,
})
connect(floatButton.MouseButton1Click, function()
	task.spawn(setVisible, not state.visible)
end)
-- Maximizada e visível: o botão flutuante sairia de dentro da janela.
-- Escondida (maximizada ou não): ele é o caminho de volta no celular.
updateFloatButton = function()
	floatButton.Visible = (not state.maximized) or (not state.visible)
end
updateFloatButton()
env.__BotToggle = function()
	task.spawn(setVisible, not state.visible)
end
emergencyButton:Destroy()

-- Tela mudou de tamanho: maximizado acompanha, janela comum não some
connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
	if state.closed then
		return
	end
	local vp = viewportSize()
	if state.maximized and not state.minimized then
		-- Mesmo durante a animação de maximizar: cancela o tween e
		-- aplica a geometria nova, senão o tween termina no tamanho
		-- da tela antiga (ex.: girar o celular maximizado)
		cancelTweens(root)
		local pos, size = maximizedGeometry(vp)
		root.Position = UDim2.fromOffset(pos.X, pos.Y)
		root.Size = UDim2.fromOffset(size.X, size.Y)
		state.animating = false
	elseif not state.maximized and not state.animating then
		local size = rootSize()
		local fitted = Vector2.new(
			math.min(size.X, vp.X - 16),
			state.minimized and size.Y or math.min(size.Y, vp.Y - 16)
		)
		if fitted ~= size then
			root.Size = UDim2.fromOffset(fitted.X, fitted.Y)
		end
		setRootPos(clampPos(rootPos(), fitted))
	end
end)

----------------------------------------------------------------------
-- Arrastar e redimensionar
----------------------------------------------------------------------

local function makeDraggable(handle, onDrag, onEnd)
	local dragging = false
	local dragStart, startValue

	connect(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			sinkGameInput(true)
			dragStart = input.Position
			startValue = onDrag(nil, true)
		end
	end)

	connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			onDrag(Vector2.new(delta.X, delta.Y), false, startValue)
		end
	end)

	connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then
				dragging = false
				sinkGameInput(false)
				if onEnd then
					onEnd()
				end
			end
		end
	end)
end

makeDraggable(dragArea, function(delta, isStart, start)
	if isStart then
		return { pos = rootPos(), restored = false }
	end
	if state.animating then
		return
	end
	if state.maximized then
		if delta.Magnitude < 6 then
			return
		end
		state.maximized = false
		setMaximizeIcon("maximize")
		if updateFloatButton then
			updateFloatButton()
		end
		root.Size = UDim2.fromOffset(state.savedSize.X, state.savedSize.Y)
		start.pos = state.savedPosition
		start.restored = true
		updateChrome()
	end
	setRootPos(clampPos(start.pos + delta, rootSize()))
end)

local sizeIndicatorToken = 0
local function showSizeIndicator(size)
	sizeIndicatorToken = sizeIndicatorToken + 1
	sizeIndicator.Text = string.format("%d × %d", math.floor(size.X + 0.5), math.floor(size.Y + 0.5))
	sizeIndicator.Visible = true
end
local function hideSizeIndicatorSoon()
	local token = sizeIndicatorToken
	task.delay(0.6, function()
		if token == sizeIndicatorToken then
			sizeIndicator.Visible = false
		end
	end)
end

local function makeResizable(handle, axisX, axisY)
	makeDraggable(handle, function(delta, isStart, startSize)
		if isStart then
			if state.maximized then
				state.maximized = false
				setMaximizeIcon("maximize")
				if updateFloatButton then
					updateFloatButton()
				end
				updateChrome()
			end
			return rootSize()
		end
		if state.minimized or state.animating then
			return
		end
		local vp = viewportSize()
		local pos = rootPos()
		local minWidth = math.min(CONFIG.MinWidth, vp.X - 16)
		local minHeight = math.min(CONFIG.MinHeight, vp.Y - 16)
		local maxWidth = math.max(minWidth, vp.X - math.max(pos.X, 0) - 8)
		local maxHeight = math.max(minHeight, vp.Y - math.max(pos.Y, 0) - 8)
		local newSize = Vector2.new(
			axisX and math.clamp(startSize.X + delta.X, minWidth, maxWidth) or startSize.X,
			axisY and math.clamp(startSize.Y + delta.Y, minHeight, maxHeight) or startSize.Y
		)
		root.Size = UDim2.fromOffset(newSize.X, newSize.Y)
		showSizeIndicator(newSize)
	end, hideSizeIndicatorSoon)
end

makeResizable(resizeHandle, true, true)
makeResizable(resizeEdgeRight, true, false)
makeResizable(resizeEdgeBottom, false, true)

-- Toque duplo no canto volta ao tamanho padrão (posição não muda)
local lastResizeTap = 0
connect(resizeHandle.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		local now = os.clock()
		if now - lastResizeTap < 0.35
			and not state.minimized and not state.animating then
			if state.maximized then
				state.maximized = false
				setMaximizeIcon("maximize")
				if updateFloatButton then
					updateFloatButton()
				end
				updateChrome()
			end
			local size = computeWindowSize(viewportSize())
			tween(root, 0.35, {
				Size = UDim2.fromOffset(size.X, size.Y),
			})
			showSizeIndicator(size)
			hideSizeIndicatorSoon()
		end
		lastResizeTap = now
	end
end)

----------------------------------------------------------------------
-- Notificações (toast)
----------------------------------------------------------------------

toastHolder = create("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.fromOffset(280, 400),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 20,
}, gui)
create("UIListLayout", {
	Padding = UDim.new(0, 8),
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, toastHolder)

local toastCount = 0
local activeToasts = {}

local function notify(title, message)
	-- No máximo 4 toasts: o mais antigo sai
	while #activeToasts >= 4 do
		local oldest = table.remove(activeToasts, 1)
		if oldest and oldest.Parent then
			oldest:Destroy()
		end
	end

	toastCount = toastCount + 1
	local textSize = TextService:GetTextSize(
		message, 11, Enum.Font.Gotham, Vector2.new(228, 200)
	)
	local height = math.clamp(36 + textSize.Y, 58, 112)

	local toast = create("Frame", {
		Name = "Toast",
		LayoutOrder = toastCount,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = THEME.Background,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 20,
	}, toastHolder)
	corner(toast, 12)
	stroke(toast, 0.78)
	sheen(toast)
	table.insert(activeToasts, toast)

	local toastOffset = create("UIPadding", { PaddingLeft = UDim.new(0, 24) }, toast)

	create("Frame", {
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.fromOffset(4, height - 24),
		BackgroundColor3 = THEME.SurfaceActive,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 21,
	}, toast)

	create("TextLabel", {
		Position = UDim2.fromOffset(18, 8),
		Size = UDim2.new(1, -28, 0, 18),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 21,
	}, toast)

	create("TextLabel", {
		Position = UDim2.fromOffset(18, 27),
		Size = UDim2.new(1, -28, 0, height - 34),
		BackgroundTransparency = 1,
		Text = message,
		TextColor3 = THEME.TextMuted,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 21,
	}, toast)

	task.spawn(function()
		tween(toastOffset, 0.38, { PaddingLeft = UDim.new(0, 12) })
		task.wait(3.2)
		if not toast.Parent then
			return
		end
		local t = tween(toastOffset, 0.25, { PaddingLeft = UDim.new(0, 24) },
			Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if t then
			t.Completed:Wait()
		end
		for i, other in ipairs(activeToasts) do
			if other == toast then
				table.remove(activeToasts, i)
				break
			end
		end
		toast:Destroy()
	end)
end

----------------------------------------------------------------------
-- Abas e componentes
----------------------------------------------------------------------

local Bot = {}
local tabs = {}
local activeTab = nil

local function selectTab(tab)
	if activeTab == tab then
		return
	end
	local previous = activeTab
	activeTab = tab

	for _, other in ipairs(tabs) do
		local isActive = other == tab
		tween(other.Button, 0.22, {
			BackgroundColor3 = isActive and THEME.SurfaceActive or THEME.Surface,
			BackgroundTransparency = isActive and 0 or 0.45,
			TextColor3 = isActive and THEME.TextDark or THEME.TextMuted,
		})
		tween(other.Indicator, 0.25, {
			Size = UDim2.fromOffset(3, isActive and 18 or 0),
		}, Enum.EasingStyle.Quint)
	end

	if previous then
		previous.Page.Visible = false
	end

	tab.Page.Visible = true
	tab.Page.Position = UDim2.fromOffset(8, 0)
	tween(tab.Page, 0.3, {
		Position = UDim2.fromOffset(0, 0),
	})
end

local function newCard(tab, height)
	tab.NextOrder = tab.NextOrder + 1
	local card = create("Frame", {
		Name = "Card" .. tab.NextOrder,
		LayoutOrder = tab.NextOrder,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = THEME.Surface,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 3,
	}, tab.List)
	corner(card, 10)
	local cardStroke = stroke(card, 0.88)
	connect(card.MouseEnter, function()
		tween(card, 0.18, { BackgroundTransparency = 0.02 })
		tween(cardStroke, 0.18, { Transparency = 0.68 })
	end)
	connect(card.MouseLeave, function()
		tween(card, 0.18, { BackgroundTransparency = 0.12 })
		tween(cardStroke, 0.18, { Transparency = 0.88 })
	end)
	return card
end

local function cardLabel(card, text, widthOffset)
	return create("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, widthOffset or -24, 1, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
	}, card)
end

local function layoutPages()
	-- Coluna central com teto que vale também maximizado. O teto
	-- antigo (840) era maior que a área de páginas do celular em
	-- landscape, então na prática nunca limitava os cards.
	local available = pagesHolder.AbsoluteSize.X
	if available < 10 then
		return
	end
	local width = math.min(available, CONFIG.MaxContentWidth)
	for _, tab in ipairs(tabs) do
		tab.List.Size = UDim2.new(0, width, 1, 0)
	end
end
connect(pagesHolder:GetPropertyChangedSignal("AbsoluteSize"), layoutPages)

-- Sidebar proporcional à largura da janela (124-176px): maximizado
-- ela não fica uma tirinha perdida, e na janela padrão não rouba
-- espaço do conteúdo. Roda a cada mudança de tamanho da janela,
-- inclusive durante os tweens de maximizar/restaurar.
local function layoutBody()
	local windowWidth = root.AbsoluteSize.X
	if windowWidth < 10 then
		windowWidth = rootSize().X
	end
	local width = math.clamp(
		math.floor(windowWidth * 0.2),
		CONFIG.SidebarWidthSmall,
		CONFIG.SidebarWidthMax
	)
	sidebar.Size = UDim2.new(0, width, 1, 0)
	pagesHolder.Position = UDim2.fromOffset(width, 0)
	pagesHolder.Size = UDim2.new(1, -width, 1, 0)
	for _, tab in ipairs(tabs) do
		tab.Button.TextSize = width >= 150 and 13 or 11
	end
	watermark.Visible = windowWidth >= 520
	layoutPages()
end
connect(root:GetPropertyChangedSignal("AbsoluteSize"), layoutBody)

function Bot:CreateTab(name)
	local order = #tabs + 1

	local button = create("TextButton", {
		Name = name .. "Tab",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = THEME.Surface,
		BackgroundTransparency = 0.45,
		Text = name,
		TextColor3 = THEME.TextMuted,
		Font = Enum.Font.GothamBold,
		TextSize = sidebarWidth == CONFIG.SidebarWidthSmall and 11 or 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, sidebarList)
	corner(button, 9)
	stroke(button, 0.9)
	create("UIPadding", { PaddingLeft = UDim.new(0, 20) }, button)

	local indicator = create("Frame", {
		Name = "Indicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -13, 0.5, 0),
		Size = UDim2.fromOffset(3, 0),
		BackgroundColor3 = THEME.TextDark,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	}, button)
	corner(indicator, 2)

	local page = create("Frame", {
		Name = name .. "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 2,
	}, pagesHolder)

	local list = create("ScrollingFrame", {
		Name = "List",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = THEME.SurfaceActive,
		ScrollBarImageTransparency = 0.55,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ZIndex = 2,
	}, page)
	padding(list, 12)
	local layout = create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	-- Canvas manual: AutomaticCanvasSize ignora o padding inferior
	local function updateCanvas()
		list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 24)
	end
	connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), updateCanvas)
	updateCanvas()

	local tab = {
		Name = name,
		Button = button,
		Indicator = indicator,
		Page = page,
		List = list,
		NextOrder = 0,
	}

	function tab:AddLabel(text)
		tab.NextOrder = tab.NextOrder + 1
		local holder = create("Frame", {
			Name = "Label" .. tab.NextOrder,
			LayoutOrder = tab.NextOrder,
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 3,
		}, list)
		local bar = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(3, 12),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 3,
		}, holder)
		corner(bar, 2)
		create("TextLabel", {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -10, 1, 0),
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = THEME.TextMuted,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, holder)
		return holder
	end

	function tab:AddButton(text, callback)
		local card = newCard(tab, 40)
		cardLabel(card, text, -96)
		local btn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(80, 30),
			BackgroundColor3 = THEME.SurfaceHover,
			Text = "Executar",
			TextColor3 = THEME.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, card)
		corner(btn, 8)
		stroke(btn, 0.82)
		addButtonEffects(btn, {
			normal = THEME.SurfaceHover,
			hover = THEME.SurfaceActive,
			normalText = THEME.Text,
			hoverText = THEME.TextDark,
		})
		connect(btn.MouseButton1Click, function()
			if callback then
				task.spawn(callback)
			end
		end)
		return btn
	end

	function tab:AddToggle(text, default, callback)
		local card = newCard(tab, 40)
		cardLabel(card, text, -76)
		local stateOn = default == true

		local track = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(48, 28),
			BackgroundColor3 = stateOn and THEME.SurfaceActive or THEME.Track,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, card)
		corner(track, 12)
		addPressScale(track)

		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, stateOn and 34 or 14, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = stateOn and THEME.TextDark or THEME.Text,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 5,
		}, track)
		corner(knob, 10)

		local function render()
			tween(track, 0.25, {
				BackgroundColor3 = stateOn and THEME.SurfaceActive or THEME.Track,
			})
			tween(knob, 0.25, {
				Position = UDim2.new(0, stateOn and 34 or 14, 0.5, 0),
				BackgroundColor3 = stateOn and THEME.TextDark or THEME.Text,
			}, Enum.EasingStyle.Quint)
		end

		connect(track.MouseButton1Click, function()
			stateOn = not stateOn
			render()
			if callback then
				task.spawn(callback, stateOn)
			end
		end)

		return {
			Get = function()
				return stateOn
			end,
			Set = function(_, value, fireCallback)
				stateOn = value == true
				render()
				if fireCallback and callback then
					task.spawn(callback, stateOn)
				end
			end,
		}
	end

	function tab:AddSlider(text, min, max, default, callback)
		local card = newCard(tab, 58)
		local label = cardLabel(card, text, -70)
		label.Size = UDim2.new(1, -70, 0, 30)

		local range = math.max(max - min, 1)
		local value = math.clamp(default or min, min, max)
		local valueLabel = create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 0),
			Size = UDim2.fromOffset(52, 30),
			BackgroundTransparency = 1,
			Text = tostring(math.floor(value)),
			TextColor3 = THEME.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4,
		}, card)

		-- Área de clique alta; a trilha visual fica no centro dela
		local hit = create("TextButton", {
			Position = UDim2.new(0, 12, 0, 27),
			Size = UDim2.new(1, -24, 0, 28),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, card)

		local track = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = THEME.Track,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, hit)
		corner(track, 3)

		local fill = create("Frame", {
			Size = UDim2.fromScale((value - min) / range, 1),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 5,
		}, track)
		corner(fill, 3)

		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale((value - min) / range, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, track)
		corner(knob, 7)
		stroke(knob, 0.55, THEME.TextDark)

		local dragging = false

		local function render()
			local scale = (value - min) / range
			fill.Size = UDim2.fromScale(scale, 1)
			knob.Position = UDim2.fromScale(scale, 0.5)
			valueLabel.Text = tostring(value)
		end

		local function setFromX(x)
			if track.AbsoluteSize.X <= 0 then
				return
			end
			local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
			local newValue = math.floor(min + range * alpha + 0.5)
			if newValue == value then
				return
			end
			value = newValue
			render()
			if callback then
				task.spawn(callback, value)
			end
		end

		connect(hit.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				sinkGameInput(true)
				tween(knob, 0.15, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Quint)
				setFromX(input.Position.X)
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				setFromX(input.Position.X)
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if dragging then
					dragging = false
					sinkGameInput(false)
					tween(knob, 0.15, { Size = UDim2.fromOffset(14, 14) })
				end
			end
		end)
		connect(hit.MouseEnter, function()
			if not dragging then
				tween(knob, 0.15, { Size = UDim2.fromOffset(16, 16) })
			end
		end)
		connect(hit.MouseLeave, function()
			if not dragging then
				tween(knob, 0.15, { Size = UDim2.fromOffset(14, 14) })
			end
		end)

		return {
			Get = function()
				return value
			end,
			Set = function(_, newValue, fireCallback)
				value = math.clamp(math.floor(newValue + 0.5), min, max)
				render()
				if fireCallback and callback then
					task.spawn(callback, value)
				end
			end,
		}
	end

	connect(button.MouseButton1Click, function()
		selectTab(tab)
	end)
	connect(button.MouseEnter, function()
		if activeTab ~= tab then
			tween(button, 0.18, { BackgroundTransparency = 0.15, TextColor3 = THEME.Text })
		end
	end)
	connect(button.MouseLeave, function()
		if activeTab ~= tab then
			tween(button, 0.18, { BackgroundTransparency = 0.45, TextColor3 = THEME.TextMuted })
		end
	end)
	addPressScale(button)

	table.insert(tabs, tab)
	layoutPages()
	return tab
end

function Bot:Notify(title, message)
	notify(title, message)
end

function Bot:Toggle()
	task.spawn(setVisible, not state.visible)
end

function Bot:Close()
	task.spawn(close)
end

----------------------------------------------------------------------
-- Conteúdo inicial (placeholder para as próximas etapas)
----------------------------------------------------------------------

local contentOk, contentErr = pcall(function()
local homeTab = Bot:CreateTab("Início")
homeTab:AddLabel("BOT — PAINEL PRINCIPAL")
homeTab:AddButton("Testar notificação", function()
	Bot:Notify("Bot", "A UI está funcionando.")
end)
homeTab:AddToggle("Exemplo de toggle", false, function(stateOn)
	Bot:Notify("Toggle", stateOn and "Ativado." or "Desativado.")
end)
homeTab:AddSlider("Exemplo de slider", 0, 100, 50, function() end)

local modulesTab = Bot:CreateTab("Módulos")
modulesTab:AddLabel("MÓDULOS — EM BREVE")
modulesTab:AddToggle("Módulo exemplo 1", false, function() end)
modulesTab:AddToggle("Módulo exemplo 2", false, function() end)
modulesTab:AddToggle("Módulo exemplo 3", false, function() end)

local settingsTab = Bot:CreateTab("Configurações")
settingsTab:AddLabel("INTERFACE")
settingsTab:AddToggle("Sombra da janela", true, function(stateOn)
	shadowEnabled = stateOn
	shadowHolder.Visible = stateOn
	if stateOn and state.visible then
		setShadowInstant(0)
		fadeShadow(1, 0.3)
	end
end)
settingsTab:AddSlider("Velocidade das animações (%)", 40, 200, 100, function(value)
	animSpeed = 100 / value
end)
settingsTab:AddButton("Centralizar janela", function()
	if state.maximized or state.animating then
		return
	end
	local pos = centeredPos(rootSize())
	tween(root, 0.38, {
		Position = UDim2.fromOffset(pos.X, pos.Y),
	})
end)

selectTab(homeTab)
updateChrome()
layoutBody()
end)
if not contentOk then
	warn("[Bot] Erro ao montar o conteúdo da UI: " .. tostring(contentErr))
	pcall(function()
		if tabs[1] then
			selectTab(tabs[1])
		end
		Bot:Notify("Bot", "Erro ao montar o conteúdo. Veja o console (F9).")
	end)
end

----------------------------------------------------------------------
-- Animação de abertura
----------------------------------------------------------------------

task.spawn(function()
	task.wait(0.05)
	local vp = viewportSize()
	local fitted = computeWindowSize(vp)
	if rootSize().X < 50 or rootSize().Y < 50
		or rootSize().X > vp.X - 16 or rootSize().Y > vp.Y - 16 then
		root.Size = UDim2.fromOffset(fitted.X, fitted.Y)
	end
	fadeShadow(1, 0.4)
	local pos = centeredPos(rootSize())
	local t = tween(root, 0.42, {
		Position = UDim2.fromOffset(pos.X, pos.Y),
	})
	if t then
		t.Completed:Wait()
	end
	state.animating = false
	Bot:Notify("Bot", "UI " .. CONFIG.Version .. " carregada. RightShift mostra/esconde.")
end)

-- Failsafe: aconteça o que acontecer na abertura, a janela aparece
task.delay(1, function()
	if state.closed or not state.visible then
		return
	end
	gui.Enabled = true
	root.Visible = true
	if updateFloatButton then
		updateFloatButton()
	else
		floatButton.Visible = true
	end
	local pos = rootPos()
	local vp = viewportSize()
	if pos.X < -rootSize().X + 40 or pos.X > vp.X - 40
		or pos.Y < 0 or pos.Y > vp.Y - 40 then
		setRootPos(centeredPos(rootSize()))
	else
		setRootPos(clampPos(pos, rootSize()))
	end
	if shadowEnabled then
		setShadowInstant(1)
	end
	state.animating = false
end)

return Bot
