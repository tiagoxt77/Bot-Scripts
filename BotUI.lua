--[[
	Bot — UI v0.8.0
	Tema preto e branco, janela arrastável e redimensionável,
	minimizar / maximizar / fechar, animações e transições.

	v0.8.0 — grade maximizada refeita + ícones v2:
		- Módulos/Configurações maximizados sem item órfão em meia
		  largura: a grade é por segmento de seção, slider também
		  empacota em 2 colunas e o item ímpar sozinho na linha
		  ocupa a linha inteira; alturas uniformes por linha
		  (bases alinhadas) e stretch-to-fill com teto acaba com
		  a metade inferior vazia em tela alta/PC sem inchar os
		  cards no celular (lá o conteúdo rola, como deve ser)
		- Configurações reais novas (persistem na sessão):
		  botão flutuante liga/desliga, transparência da janela,
		  escala da UI (85-115%), notificações liga/desliga,
		  tamanho padrão e restaurar configurações; centralizar
		  agora funciona também maximizado (restaura centralizado)
		- Módulos honesto: saem os "Módulo exemplo" falsos; entra
		  aviso "Nenhum módulo ainda", exemplos pareados (incl.
		  slider decimal) e seção de atalhos/uso
		- Todos os ícones refeitos na grade 24 (padrão Lucide):
		  traço único 2.0 com pontas/junções redondas de verdade
		  (segmento ganha +traço p/ a ponta centrar no extremo),
		  geometria calculada (engrenagem com 8 dentes regulares,
		  pin tangente à ponta, restaurar com oclusão), peso
		  óptico igual e piso de traço p/ 16px não sumir; novos
		  ícones semânticos no Sistema (bot, servidor, memória,
		  monitor, relógio, aparelho) acabam com a duplicação
		- Logo "B" desenhado com Frames (sem depender de fonte),
		  também no botão flutuante/emergência (pill 88x32);
		  toast ganha ícone de informação; chips da capa ganham
		  ponto de status; dots de resize com hover; barras de
		  seção/aba/toast unificadas (3px, canto 1.5)
		- Componente novo tab:AddNote(título, descrição, opts)

	v0.7.0 — responsivo de verdade (proporção ao maximizar):
		- Sistema de escala por breakpoints (Compacto/Normal/
		  Amplo-baixo/Amplo-alto) com fator quantizado: sidebar,
		  abas, título, paddings, raios, avatar, fontes, cards
		  e componentes acompanham o tamanho da janela
		- Reflow em grade no amplo: Início vira 2 colunas
		  (Perfil|Sistema, Mapa|FPS sobre PING), Módulos e
		  Configurações empacotam toggle/botão 2 por linha;
		  nada de card esticado com vazio ao maximizar
		- Sistema do Início refeito: grade com executor,
		  plataforma, Bot, servidor, memória Lua e resolução
		  (sessão migra p/ o perfil no amplo), tudo com
		  fallback e atualização só com a aba visível
		- Bugs do maximizar corrigidos (auditoria B1-B14):
		  coluna não congela mais encostada à esquerda (cache
		  de layout saturado), layout final garantido ao fim
		  do tween sem layout por frame, toque na alça não
		  desmaximiza, botões durante animação enfileiram a
		  intenção, mostrar maximizado restaura tamanho,
		  restaurar cabe na tela sem encolher o salvo,
		  rotação durante arrasto adia, CanvasPosition
		  clampado, chips da capa proporcionais, sombra/
		  watermark/toasts acompanham o maximizado
		- Teto do maximizado 1140x720 (acima disso a grade
		  não cresce e só sobrava vazio)

	v0.6.0 — scroll no celular, ícones novos e capa do mapa:
		- Scroll corrigido pela causa: cards viraram passivos
		  (Active=false) e quem sinka o gesto é a lista
		  (Active=true, barra 6px com inset, bounce sempre,
		  calha direita p/ scrollbar fora da alça de resize,
		  bordas de resize 12px); clique vira Activated com
		  guarda de deslocamento/duração (arrastar p/ rolar
		  não dispara botão/toggle/aba); slider com trava de
		  direção (vertical rola sem mudar o valor, horizontal
		  ajusta, toque aplica ao soltar); botão flutuante só
		  aparece com a janela escondida (não bloqueia a base
		  da lista; esconder no celular = minimizar)
		- Ícones redesenhados (traço único, caixa 20 escalável):
		  casa, grade, engrenagem, batimento, sinal, pin de
		  mapa, chip, minimizar/maximizar/restaurar/fechar
		- Capa do mapa no Início: banner 16:9 (teto 180px) com
		  nome sobreposto em degradê, chips MAPA ATUAL/servidor,
		  PlaceId e jogadores abaixo; fonte GameThumbnail
		  (GameId -> PlaceId) com fallback p/ ícone quadrado
		  (IconImageAssetId -> GameIcon) e placeholder honesto;
		  detecção PreloadAsync + IsLoaded + timeout, retry
		  com throttle de 30s, mapa local (Studio) sem tentar
		- Auditoria: timeout+throttle no nome do mapa e no
		  avatar, inicial do avatar em UTF-8, FPS não mistura
		  valor velho ao voltar, conexão do FPS fora da lista
		  global, tocar na aba ativa dispara retry, rótulos
		  curtos, altura de label pela largura real da lista

	v0.5.0 — abas com ícone e Início de verdade:
		- Cada aba da sidebar tem ícone desenhado com Frames (casa,
		  grade, engrenagem — sem glifo de fonte) + nome ao lado,
		  ativo branco / inativo grafite, nome com tamanho
		  adaptativo para "Configurações" não cortar em sidebar
		  estreita; CreateTab aceita ícone: CreateTab("Nome",
		  "home" | "grid" | "settings") ou { Name=, Icon= }
		- Aba Início vira dashboard do jogador: avatar (rbxthumb +
		  GetUserThumbnailAsync assíncrono, placeholder com a
		  inicial), apelido (DisplayName), @nickname e UserId;
		  mapa atual (GetProductInfo assíncrono com fallback),
		  PlaceId, jogadores no servidor e JobId curto; FPS e
		  ping ao vivo (atualização 4x/s, nunca por frame);
		  executor em uso, plataforma, versão do Bot e tempo de
		  sessão — tudo em pcall com fallback honesto ("—" /
		  "Desconhecido") se algum serviço falhar
		- Dashboard só atualiza com a aba Início visível e a
		  janela aberta: trocar de aba, minimizar, esconder ou
		  fechar desconecta o RenderStepped e para o tick (sem
		  custo escondido, sem vazamento ao reexecutar)
		- Componentes de exemplo saíram do Início e foram para
		  Módulos (seção "Exemplos de componentes")

	v0.4.0 — auditoria completa (geometria, input, ciclo de vida):
		- Girar a tela funciona em qualquer estado: normal, minimizado,
		  maximizado, minimizado+maximizado e escondido; girar durante
		  uma animação fica pendente e é reaplicado ao fim dela
		- Viewport pequeno (<300px) não estoura mais a margem: pisos de
		  tamanho proporcionais à tela; restaurar limita pelo espaço
		  que resta a partir da posição salva
		- Sair do maximizado arrastando ancora no ponto agarrado (sem
		  pulo); arrastar minimizado+maximizado mantém a altura do título
		- Animações com dono (token de geração): failsafe, minimizar,
		  maximizar, mostrar/esconder, fechar e abertura nunca limpam a
		  animação um do outro; spam mostrar/esconder não deriva a janela
		- Input com dono único: segundo dedo no mesmo handle é ignorado
		  (não vaza o sink de câmera), só o dedo dono move/encerra
		  drag/resize/slider, sink inclui botão direito e roda do mouse,
		  perder o foco da janela encerra arrastos, hover não fica preso
		  no touch, clique/toque duplo no título aceita Touch e o toque
		  duplo no canto cancela o resize em vez de brigar com ele
		- Slider validado (min/max/default inválidos não quebram), passo
		  decimal opcional, Set(nil) seguro; objetos aceitam obj.Set(v)
		  e obj:Set(v); labels com quebra de linha e altura dinâmica
		- Sidebar com rolagem (muitas abas alcançáveis); toasts cabem em
		  tela pequena, não bloqueiam o resize, Notify(nil) não erra,
		  mensagem longa trunca com reticências e toast não expira
		  enquanto a janela está escondida
		- Fechar + reexecutar não apaga o ambiente da cópia nova (cleanup
		  idempotente e por identidade), threads velhas não agem após o
		  cleanup, API após fechar é no-op, botão de emergência ganha
		  toggle mínimo assim que a janela existe (e mostra/esconde a
		  gui se a montagem falhar antes disso)
		- Compatibilidade de executor: nenhuma global de executor é
		  necessária para renderizar; getgenv/identifyexecutor só via
		  pcall + checagem de tipo (identifyexecutor é só diagnóstico
		  no print de carregamento, nunca muda comportamento)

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
		  resta na tela, indicador de tamanho ao arrastar e toque
		  duplo no canto volta ao tamanho padrão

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

	API (tudo aceita ":" ou "." — Bot.Notify(...) e Bot:Notify(...)
	funcionam igual; depois de fechar, chamadas viram no-op):
		local tab = Bot:CreateTab("Nome", "home") --> objeto aba (ou nil se fechado)
		                                          ícone opcional: "home", "grid",
		                                          "settings" (ou { Name=, Icon= })
		tab:AddLabel("Texto")                    --> Frame do rótulo de seção
		tab:AddNote("Título", "Descrição")       --> card de aviso (linha inteira);
			{ Pack = true } empacota em 2 colunas; título nil = só texto
		tab:AddButton("Texto", function() end)   --> TextButton "Executar"
		local t = tab:AddToggle("Texto", false, function(state) end)
			t.Get() / t:Get()                    --> boolean
			t.Set(true) / t:Set(true)            --> define (2º arg true dispara callback)
		local s = tab:AddSlider("Texto", 0, 100, 50, function(value) end)
			s.Get() / s:Get()                    --> número atual
			s.Set(80) / s:Set(80)                --> define (2º arg true dispara callback;
			                                         Set(nil) é ignorado)
			Passo decimal: 6º parâmetro opcional, número ou tabela:
			tab:AddSlider("Texto", 0, 1, 0.5, callback, 0.1)
			tab:AddSlider("Texto", 0, 1, 0.5, callback,
				{ Step = 0.05, Decimals = 2 })   --> Format = function(v) end também vale
		Bot:Notify("Título", "Mensagem")         --> toast (nil vira texto vazio)
		Bot:Toggle()                             --> mostrar/esconder
		Bot:Close()                              --> encerrar a UI
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
-- Serviços do dashboard (Início): opcionais de verdade — se um
-- ambiente estranho não entregar algum, o dashboard mostra fallback
-- em vez de impedir a UI de abrir.
local RunService = nil
pcall(function()
	RunService = game:GetService("RunService")
end)
local MarketplaceService = nil
pcall(function()
	MarketplaceService = game:GetService("MarketplaceService")
end)
local ContentProvider = nil
pcall(function()
	ContentProvider = game:GetService("ContentProvider")
end)

-- Guardas de arranque: sem LocalPlayer/PlayerGui não há onde desenhar.
-- Espera com timeout e avisa claro em vez de travar num WaitForChild
-- sem prazo ou quebrar com erro de nil antes do botão de emergência.
local player = Players.LocalPlayer
if not player then
	for _ = 1, 50 do
		task.wait(0.2)
		player = Players.LocalPlayer
		if player then
			break
		end
	end
end
if not player then
	warn("[Bot] LocalPlayer não apareceu em 10s; UI não carregada.")
	return nil
end
local playerGui = nil
pcall(function()
	playerGui = player:WaitForChild("PlayerGui", 10)
end)
if not playerGui then
	pcall(function()
		playerGui = player:FindFirstChild("PlayerGui")
	end)
end
if not playerGui then
	warn("[Bot] PlayerGui não apareceu em 10s; UI não carregada.")
	return nil
end

-- Ambiente global (executor ou _G) para limpar cópias anteriores.
-- Qualquer global de executor entra só via pcall + checagem de tipo:
-- executor sem getgenv (ou com getgenv que erra) cai para _G e a UI
-- renderiza igual — nenhuma global de executor é necessária.
local env = _G
pcall(function()
	if type(getgenv) == "function" then
		local candidate = getgenv()
		if type(candidate) == "table" then
			env = candidate
		end
	end
end)
-- Identidade desta execução: cleanup/threads só mexem no ambiente se
-- ele ainda apontar para ESTA cópia (fechar+reexecutar não apaga a nova).
local instanceId = {}
if type(env.__BotUICleanup) == "function" then
	pcall(env.__BotUICleanup)
end

-- Diagnóstico único: identifyexecutor só para o print e para o
-- dashboard, nunca para bifurcar comportamento (semântica varia
-- entre executores). getexecutorname é o nome antigo da mesma
-- função em alguns executores; tenta os dois, sempre em pcall.
local executorName = "desconhecido"
pcall(function()
	if type(identifyexecutor) == "function" then
		local name, version = identifyexecutor()
		if type(name) == "string" and name ~= "" then
			executorName = name
			if type(version) == "string" and version ~= "" then
				executorName = executorName .. " " .. version
			end
			return
		end
	end
	if type(getexecutorname) == "function" then
		local name = getexecutorname()
		if type(name) == "string" and name ~= "" then
			executorName = name
		end
	end
end)

----------------------------------------------------------------------
-- Configuração e tema
----------------------------------------------------------------------

local CONFIG = {
	Name = "Bot",
	Version = "v0.8.0",
	Width = 560,
	Height = 360,
	MinWidth = 340,
	MinHeight = 240,
	TitleBarHeight = 42, -- âncora Normal; o valor vivo é tokens.titleBarH
	SidebarWidthMin = 148, -- ícone + "Configurações" sem cortar
	SidebarWidthMax = 216,
	MaxContentWidth = 884, -- teto da grade ampla (2 colunas)
	MaximizeMargin = 12,
	MaxWindowWidth = 1140,
	MaxWindowHeight = 720,
	ToggleKey = Enum.KeyCode.RightShift,
}

----------------------------------------------------------------------
-- Sistema responsivo (v0.7.0)
-- Breakpoints pelo tamanho da JANELA; escala modesta com peso na
-- altura (é ela que limita fonte/card no celular maximizado) e a
-- largura vira COLUNA extra no amplo, não fonte gigante. Tokens são
-- âncoras por modo interpoladas pelo fator s quantizado — aplicar
-- tokens é trabalho de layout final/quantizado, nunca por frame.
----------------------------------------------------------------------

local TOKEN_ANCHORS = {
	-- s, titleBarH, logo, titleFont, versionFont, winBtn,
	-- sidebarPad, tabH, tabIcon, tabFont, tabGap,
	-- pad, gap, radius, sectionH, sectionFont,
	-- profileH, avatar, nameFont, nickFont, uidFont,
	-- sysLabel, sysValue, statTitle, statValue,
	-- coverCap, coverInset, mapNameFont, chipH, chipFont, infoFont,
	-- compH, sliderH, compFont, switchW, switchH
	{ s = 0.89, titleBarH = 40, logo = 24, titleFont = 15,
		versionFont = 10, winBtn = 32, sidebarPad = 10, tabH = 38,
		tabIcon = 18, tabFont = 12, tabGap = 6, pad = 12, gap = 8,
		radius = 10, sectionH = 18, sectionFont = 11, profileH = 80,
		avatar = 60, nameFont = 16, nickFont = 12, uidFont = 11,
		sysLabel = 11, sysValue = 12, statTitle = 11, statValue = 20,
		coverCap = 150, coverInset = 8, mapNameFont = 15, chipH = 20,
		chipFont = 10, infoFont = 11, compH = 38, sliderH = 54,
		compFont = 12, switchW = 44, switchH = 24, stretchCap = 12 },
	{ s = 1.00, titleBarH = 42, logo = 24, titleFont = 15,
		versionFont = 10, winBtn = 32, sidebarPad = 10, tabH = 40,
		tabIcon = 20, tabFont = 13, tabGap = 6, pad = 12, gap = 8,
		radius = 10, sectionH = 18, sectionFont = 11, profileH = 88,
		avatar = 68, nameFont = 18, nickFont = 13, uidFont = 11,
		sysLabel = 12, sysValue = 12, statTitle = 11, statValue = 22,
		coverCap = 180, coverInset = 8, mapNameFont = 17, chipH = 20,
		chipFont = 10, infoFont = 12, compH = 40, sliderH = 58,
		compFont = 13, switchW = 48, switchH = 26, stretchCap = 14 },
	{ s = 1.10, titleBarH = 44, logo = 26, titleFont = 16,
		versionFont = 11, winBtn = 34, sidebarPad = 12, tabH = 44,
		tabIcon = 22, tabFont = 14, tabGap = 8, pad = 10, gap = 10,
		radius = 12, sectionH = 18, sectionFont = 12, profileH = 88,
		avatar = 72, nameFont = 20, nickFont = 14, uidFont = 12,
		sysLabel = 11, sysValue = 13, statTitle = 12, statValue = 26,
		coverCap = 104, coverInset = 8, mapNameFont = 18, chipH = 22,
		chipFont = 11, infoFont = 12, compH = 44, sliderH = 62,
		compFont = 14, switchW = 52, switchH = 28, stretchCap = 16 },
	{ s = 1.30, titleBarH = 54, logo = 32, titleFont = 19,
		versionFont = 12, winBtn = 40, sidebarPad = 14, tabH = 52,
		tabIcon = 24, tabFont = 16, tabGap = 8, pad = 18, gap = 18,
		radius = 14, sectionH = 26, sectionFont = 13, profileH = 160,
		avatar = 108, nameFont = 27, nickFont = 17, uidFont = 13,
		sysLabel = 13, sysValue = 17, statTitle = 13, statValue = 42,
		coverCap = 240, coverInset = 10, mapNameFont = 24, chipH = 26,
		chipFont = 12, infoFont = 14, compH = 52, sliderH = 72,
		compFont = 16, switchW = 60, switchH = 32, stretchCap = 20 },
}

local function responsiveMode(w, h)
	if w < 540 then
		return "compact"
	elseif w < 820 then
		return "normal"
	elseif h < 460 then
		return "wideLow"
	end
	return "wideHigh"
end

-- Escala da UI (Configurações, 0.85-1.15): multiplica tokens de
-- tamanho/fonte, nunca sidebarW/gridCap (a grade não muda de
-- colunas por causa dela). Vive fora dos tokens p/ tokensFor ler.
local uiScale = 1

local function tokensFor(w, h)
	local s = math.clamp(0.75 * (h / 360) + 0.25 * (w / 560), 0.88, 1.30)
	s = math.floor(s / 0.02 + 0.5) * 0.02
	local mode = responsiveMode(w, h)
	-- Âncora do modo manda nos tokens estruturais (pad/gap/raio do
	-- amplo-baixo são trim de altura, não interpoláveis por s);
	-- dentro do modo, fontes/alturas respiram ± pelo s local.
	local anchorIndex = mode == "compact" and 1
		or mode == "normal" and 2
		or mode == "wideLow" and 3 or 4
	local a = TOKEN_ANCHORS[anchorIndex]
	local t = { mode = mode, s = s, wide = anchorIndex >= 3,
		columns = 1, uiScale = uiScale }
	for key, value in pairs(a) do
		if key ~= "s" then
			t[key] = value
		end
	end
	-- Respiro contínuo: janela maior dentro do modo ganha um pouco
	-- de fonte/avatar sem trocar de âncora (clamp p/ não invadir a
	-- âncora vizinha).
	local breathe = math.clamp(s / a.s, 1.0, 1.08)
	t.avatar = math.floor(t.avatar * breathe + 0.5)
	t.nameFont = math.floor(t.nameFont * breathe + 0.5)
	t.statValue = math.floor(t.statValue * breathe + 0.5)
	-- Escala da UI: tamanhos/fontes respiram ±15%; sidebar e teto
	-- da grade ficam (senão a escala mudaria as colunas).
	if uiScale ~= 1 then
		for key, value in pairs(t) do
			if type(value) == "number" and key ~= "s"
				and key ~= "uiScale" then
				t[key] = math.floor(value * uiScale + 0.5)
			end
		end
		-- Holders de ícone pares: traço de 1.5px em meio-pixel borra.
		for _, key in ipairs({ "logo", "tabIcon", "winBtn" }) do
			t[key] = math.max(14, math.floor(t[key] / 2 + 0.5) * 2)
		end
	end
	t.padR = t.pad + 8 -- calha da scrollbar fora da alça de resize
	t.gridCap = t.wide and 884 or 616
	t.sidebarW = w < 400 and math.max(72, math.floor(w * 0.38 + 0.5))
		or math.clamp(math.floor(w * 0.19 + 0.5), 148, 216)
	-- Colunas pela largura REAL da grade (v0.8.0), não pelo modo:
	-- Normal largo ganha 2 colunas; compacto empilha como sempre.
	local gridW = math.max(80, math.min(
		w - t.sidebarW - t.pad - t.padR - 8, t.gridCap))
	t.columns = gridW >= 520 and 2 or 1
	return t
end

-- Tokens vivos: começam no Normal e são trocados por
-- applyResponsive (definido na seção de layout) sempre que o
-- tamanho-alvo da janela muda de modo/escala.
local tokens = tokensFor(CONFIG.Width, CONFIG.Height)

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
local floatEnabled = true -- botão flutuante (Configurações)
local notificationsEnabled = true -- toasts comuns (Configurações)

local state = {
	minimized = false,
	maximized = false,
	visible = true,
	closed = false,
	animating = false,
	savedPosition = nil,
	savedSize = nil,
	hiddenPosition = nil,
	logicalPosition = nil, -- posição-alvo lógica (sem o offset de animação)
	restoredHeight = CONFIG.Height,
}
local cleaned = false
-- Dashboard (Início) registra aqui para ligar/desligar as
-- atualizações ao vivo quando aba/visibilidade/minimizado mudam.
local onUiStateChanged = nil
local uiStateWarned = false
local function notifyUiState()
	if onUiStateChanged then
		local ok, err = pcall(onUiStateChanged)
		if not ok and not uiStateWarned then
			uiStateWarned = true
			warn("[Bot] Erro no dashboard: " .. tostring(err))
		end
	end
end

local function alive()
	if state.closed or cleaned then
		return false
	end
	-- Outra cópia assumiu o ambiente: threads desta não agem mais.
	if env.__BotUIOwner ~= nil and env.__BotUIOwner ~= instanceId then
		return false
	end
	return true
end

----------------------------------------------------------------------
-- Tweens com cancelamento (animações nunca brigam pela mesma propriedade)
----------------------------------------------------------------------

local activeTweens = {} -- [objeto] = { [propriedade] = Tween }

local function pruneTweens(object)
	local perObject = activeTweens[object]
	if perObject and next(perObject) == nil then
		activeTweens[object] = nil
	end
end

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
	pruneTweens(object)
end

local function cancelAllTweens()
	local objects = {}
	for object in pairs(activeTweens) do
		table.insert(objects, object)
	end
	for _, object in ipairs(objects) do
		cancelTweens(object)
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
			pruneTweens(object)
		end
	end)
	t:Play()
	return t
end

----------------------------------------------------------------------
-- Dono da animação da janela (token de geração)
-- Quem começa uma animação recebe um token; só o dono limpa
-- state.animating. Failsafe/abertura têm token próprio e nunca
-- limpam a animação do usuário.
----------------------------------------------------------------------

local animCounter = 0
local animOwner = nil
local openingToken = nil
local openingPending = false
local pendingViewport = false
local pendingWindowAction = nil -- intenção enfileirada (B5)
local revalidateViewport -- definido na seção de geometria
local applyResponsive -- definido na seção de layout
local root -- atribuído na montagem

local function beginAnim()
	animCounter = animCounter + 1
	animOwner = animCounter
	state.animating = true
	return animCounter
end

local function endAnim(token)
	if animOwner ~= token then
		return false
	end
	animOwner = nil
	state.animating = false
	-- Layout final garantido (B1/B9): o tween não faz layout por
	-- frame; ao terminar, tokens/grade/coluna são aplicados uma
	-- vez com o tamanho real — nada fica encostado/cacheado errado.
	if applyResponsive and alive() and root then
		applyResponsive(root.AbsoluteSize.X, root.AbsoluteSize.Y, true)
	end
	if pendingViewport then
		pendingViewport = false
		if revalidateViewport and alive() then
			revalidateViewport()
		end
	end
	if pendingWindowAction and alive() then
		local action = pendingWindowAction
		pendingWindowAction = nil
		task.spawn(action)
	end
	return true
end

-- Assume a janela na hora (drag/resize/mostrar/fechar): invalida o
-- token de quem estava animando e cancela o tween da janela.
-- Sincroniza a posição lógica com a real (B3): sem isso, esconder/
-- mostrar ou maximizar de novo usava o alvo do tween interrompido
-- e a janela saltava / gravava posição salva errada.
local function supersedeAnim()
	animCounter = animCounter + 1
	animOwner = nil
	state.animating = false
	openingPending = false
	pendingWindowAction = nil
	if root then
		cancelTweens(root)
		state.logicalPosition = Vector2.new(
			root.Position.X.Offset, root.Position.Y.Offset)
	end
end

local function waitAnim(t, token)
	if t then
		t.Completed:Wait()
	end
	return animOwner == token and alive()
end

----------------------------------------------------------------------
-- Conexões, sink de input e hover
----------------------------------------------------------------------

local connections = {}

local function connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

-- Clique determinístico dentro de lista/sidebar: Activated (evento
-- multiplataforma) com guarda própria — arrastar para rolar por cima
-- de botão/toggle/aba NÃO dispara o callback, sem depender da
-- arbitragem nativa botão-vs-pan do engine. Toque/mouse que desloca
-- >16px ou dura >0.8s é gesto de rolagem, não clique. Gamepad e
-- teclado passam sem guarda. guard=false p/ botões da janela e
-- flutuante (fora de lista, sem pan para arbitrar).
local function connectTap(button, fn, guard)
	local startPos, startClock = nil, nil
	connect(button.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			startPos, startClock = input.Position, os.clock()
		end
	end)
	connect(button.Activated, function(input)
		if guard ~= false and input
			and (input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1) then
			if not startPos then
				return
			end
			if (input.Position - startPos).Magnitude > 16 then
				return
			end
			if os.clock() - startClock > 0.8 then
				return
			end
		end
		fn()
	end)
end

-- Enquanto arrasta janela/slider, o jogo não recebe o toque/mouse
-- (sem isso a câmera gira junto no celular e no PC). Nome único por
-- execução para não colidir com outra cópia/script.
local sinkName = "BotInputSink_" .. tostring(instanceId):gsub("[^%w]", "")
local sinkCount = 0
local function sinkGameInput(on)
	if on then
		sinkCount = sinkCount + 1
		if sinkCount == 1 then
			pcall(function()
				ContextActionService:BindActionAtPriority(
					sinkName,
					function()
						return Enum.ContextActionResult.Sink
					end,
					false,
					Enum.ContextActionPriority.High.Value,
					Enum.UserInputType.Touch,
					Enum.UserInputType.MouseMovement,
					Enum.UserInputType.MouseButton1,
					Enum.UserInputType.MouseButton2,
					Enum.UserInputType.MouseWheel
				)
			end)
		end
	else
		sinkCount = math.max(sinkCount - 1, 0)
		if sinkCount == 0 then
			pcall(function()
				ContextActionService:UnbindAction(sinkName)
			end)
		end
	end
end

local function resetSink()
	sinkCount = 0
	pcall(function()
		ContextActionService:UnbindAction(sinkName)
	end)
end

-- Dono único de input: só um drag/resize/slider por vez, e só o dedo
-- (InputObject) que começou move/encerra. Segundo dedo é ignorado —
-- sem isso o sink vazava e a câmera ficava presa para sempre.
local inputOwner = nil
local dragEnders = {} -- conjunto de funções que encerram arrastos ativos

local function endAllDrags()
	local enders = {}
	for fn in pairs(dragEnders) do
		table.insert(enders, fn)
	end
	for _, fn in ipairs(enders) do
		pcall(fn)
	end
	inputOwner = nil
	resetSink()
end

-- Hover/escala presos no touch: reset registrados, chamados ao
-- esconder, trocar de aba e perder o foco.
local hoverResets = {}
local function registerHoverReset(fn)
	table.insert(hoverResets, fn)
end
local function resetHover()
	for _, fn in ipairs(hoverResets) do
		pcall(fn)
	end
end

-- Perder o foco da janela (alt-tab, notificação) encerra arrastos:
-- sem isso o InputEnded nunca chega e o drag/sink ficam presos.
pcall(function()
	connect(UserInputService.WindowFocusReleased, function()
		endAllDrags()
		resetHover()
	end)
end)

----------------------------------------------------------------------
-- Helpers de construção
----------------------------------------------------------------------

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
	registerHoverReset(function()
		if hovering then
			hovering = false
			apply()
		end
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
	registerHoverReset(function()
		tween(scale, 0.15, { Scale = 1 })
	end)
end

-- Ícones de linha desenhados com Frames (sem glifo de fonte, sem imagem).
-- Sistema v2 (v0.8.0): grade de desenho 24x24, origem no canto
-- superior esquerdo, centro (12,12), padrão Lucide/Feather: traço
-- único T = 2.0 com pontas/junções redondas, área segura 2..22,
-- coordenadas = linha central do traço. Espessura física
-- Tpx = max(1.5, 2.0*k): o piso segura o 16px sem mover a linha
-- central. Exceções deliberadas: dentes da engrenagem 2.5 (lóbulo
-- sólido; 2.0 lê como sol em 16px) e logo B 2.8 (peso de marca).
-- buildIcon(holder, kind, size, bgColor) -> setIconColor(color,
-- instant, bgColor). bgColor é a cor atrás do ícone: só o
-- "restore" usa (oclusão do quadrado da frente sobre o de trás);
-- quem muda o fundo no hover passa a cor nova junto.
-- size opcional: sem ele, usa holder.AbsoluteSize.X; passe
-- explícito p/ determinismo. Holders sempre pares (16/18/20/22/
-- 24/30): traço de 1.5px centrado em meio-pixel borra.
local function buildIcon(holder, kind, size, bgColor)
	local old = {}
	for _, child in ipairs(holder:GetChildren()) do
		table.insert(old, child)
	end
	for _, child in ipairs(old) do
		child:Destroy()
	end
	if not size or size <= 0 then
		local ok, absX = pcall(function()
			return holder.AbsoluteSize.X
		end)
		size = (ok and absX and absX > 0) and absX or 20
	end
	local atan2 = math.atan2 or math.atan
	local k = size / 24
	local Tpx = math.max(1.5, 2.0 * k)
	local parts = {} -- { obj, isStroke, isOccluder }

	-- Segmento pill entre dois pontos da grade: Size ganha +Tpx p/
	-- as pontas redondas centrarem EXATAMENTE nos extremos (sem
	-- isso cada segmento encurta T/2 por ponta e a junção abre).
	local function seg(x1, y1, x2, y2, t)
		local thick = t and math.max(1.8, t * k) or Tpx
		local dx, dy = x2 - x1, y2 - y1
		local dist = math.sqrt(dx * dx + dy * dy)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, ((x1 + x2) / 2 - 12) * k,
				0.5, ((y1 + y2) / 2 - 12) * k),
			Size = UDim2.fromOffset(dist * k + thick, thick),
			Rotation = math.deg(atan2(dy, dx)),
			BackgroundColor3 = THEME.Text,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, holder)
		corner(f, thick / 2)
		table.insert(parts, { obj = f, isStroke = false })
		return f
	end

	-- Contorno: w/h = caixa da LINHA CENTRAL (UIStroke centrado na
	-- borda). Se o cliente não tiver BorderStrokePosition=Center,
	-- compensa Size/canto p/ a linha central não deslocar Tpx/2.
	local function box(w, h, cx, cy, radius)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, (cx - 12) * k,
				0.5, (cy - 12) * k),
			Size = UDim2.fromOffset(w * k, h * k),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, holder)
		local c = corner(f, radius * k)
		local strokeObj = create("UIStroke", {
			Color = THEME.Text,
			Thickness = Tpx,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, f)
		pcall(function()
			strokeObj.BorderStrokePosition =
				Enum.BorderStrokePosition.Center
		end)
		local position = nil
		pcall(function()
			position = strokeObj.BorderStrokePosition
		end)
		if position == Enum.BorderStrokePosition.Outer then
			f.Size = UDim2.fromOffset(w * k - Tpx, h * k - Tpx)
			c.CornerRadius = UDim.new(0,
				math.max(0, radius * k - Tpx / 2))
		elseif position == Enum.BorderStrokePosition.Inner then
			f.Size = UDim2.fromOffset(w * k + Tpx, h * k + Tpx)
			c.CornerRadius = UDim.new(0, radius * k + Tpx / 2)
		end
		table.insert(parts, { obj = strokeObj, isStroke = true })
		return f
	end

	local function ring(d, cx, cy)
		return box(d, d, cx, cy, d / 2)
	end

	-- Disco sólido de diâmetro d
	local function dot(d, cx, cy)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, (cx - 12) * k,
				0.5, (cy - 12) * k),
			Size = UDim2.fromOffset(d * k, d * k),
			BackgroundColor3 = THEME.Text,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, holder)
		corner(f, d * k / 2)
		table.insert(parts, { obj = f, isStroke = false })
		return f
	end

	-- Arco (elíptico) de a0 a a1 graus, y p/ baixo, em n segmentos.
	local function arcell(cx, cy, rx, ry, a0, a1, n, t)
		local px, py
		for i = 0, n do
			local a = math.rad(a0 + (a1 - a0) * i / n)
			local x = cx + rx * math.cos(a)
			local y = cy + ry * math.sin(a)
			if px then
				seg(px, py, x, y, t)
			end
			px, py = x, y
		end
	end
	local function arc(cx, cy, r, a0, a1, n, t)
		arcell(cx, cy, r, r, a0, a1, n, t)
	end

	-- Caixa sólida de oclusão (restore): cobre até a borda externa
	-- do traço da caixa da frente, na cor do fundo atrás do ícone.
	local function fillbox(w, h, cx, cy, radius)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, (cx - 12) * k,
				0.5, (cy - 12) * k),
			Size = UDim2.fromOffset((w + 2) * k, (h + 2) * k),
			BackgroundColor3 = bgColor or THEME.Surface,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, holder)
		corner(f, (radius + 1) * k)
		table.insert(parts, { obj = f, isOccluder = true })
		return f
	end

	if kind == "home" then
		-- Casa: telhado, paredes, piso e porta em U invertido
		seg(12, 3.1, 3.1, 10)
		seg(12, 3.1, 20.9, 10)
		seg(5.2, 8.8, 5.2, 20.9)
		seg(18.8, 8.8, 18.8, 20.9)
		seg(5.2, 20.9, 18.8, 20.9)
		seg(9.6, 14.2, 9.6, 20.9)
		seg(14.4, 14.2, 14.4, 20.9)
		seg(9.6, 14.2, 14.4, 14.2)
	elseif kind == "grid" then
		-- Grade 2x2: células 7x7, centros 6.5/17.5
		for _, cy in ipairs({ 6.5, 17.5 }) do
			for _, cx in ipairs({ 6.5, 17.5 }) do
				box(7, 7, cx, cy, 1.8)
			end
		end
	elseif kind == "settings" then
		-- Engrenagem: anel externo, 8 dentes radiais regulares
		-- (r 6.4->9.0 a cada 45° do topo), furo central
		ring(13.6, 12, 12)
		for i = 0, 7 do
			local a = math.rad(i * 45)
			seg(12 + 6.4 * math.sin(a), 12 - 6.4 * math.cos(a),
				12 + 9.0 * math.sin(a), 12 - 9.0 * math.cos(a), 2.5)
		end
		ring(5.6, 12, 12)
	elseif kind == "pulse" then
		-- Batimento (FPS)
		local pts = {
			{ 2.8, 12 }, { 7.2, 12 }, { 9.8, 5.2 },
			{ 14.2, 18.8 }, { 16.8, 12 }, { 21.2, 12 },
		}
		for i = 1, #pts - 1 do
			seg(pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2])
		end
	elseif kind == "signal" then
		-- Barras crescentes (ping), base comum em y = 20.4
		local tops = { 15.6, 12.4, 9.2, 6.0 }
		for i, x in ipairs({ 4.8, 9.6, 14.4, 19.2 }) do
			seg(x, tops[i], x, 20.4)
		end
	elseif kind == "map" then
		-- Pin: arco tangente à ponta (sem arco inferior dentro
		-- do V) + anel central (dot sólido pesava em 16px)
		arc(12, 10.2, 6.6, 36.11, -216.11, 24)
		seg(6.67, 14.09, 12, 21.4)
		seg(17.33, 14.09, 12, 21.4)
		ring(5.6, 12, 10.2)
	elseif kind == "cpu" then
		-- Chip (executor/sistema): corpo, núcleo, 2 pinos/lado
		box(14.4, 14.4, 12, 12, 2.2)
		box(6.0, 6.0, 12, 12, 1.6)
		for _, off in ipairs({ 9.1, 14.9 }) do
			seg(off, 3.0, off, 5.4)
			seg(off, 18.6, off, 21.0)
			seg(3.0, off, 5.4, off)
			seg(18.6, off, 21.0, off)
		end
	elseif kind == "user" then
		ring(7.0, 12, 7.2)
		arc(12, 24.5, 9.5, -139.28, -40.72, 16)
		seg(4.8, 18.30, 4.8, 20.8)
		seg(19.2, 18.30, 19.2, 20.8)
	elseif kind == "device" then
		-- Aparelho (plataforma): celular + traço da base
		box(11.2, 18.4, 12, 12, 2.6)
		seg(10.2, 18.2, 13.8, 18.2)
	elseif kind == "clock" then
		-- Relógio (sessão)
		ring(17.2, 12, 12)
		seg(12, 12, 12, 7.2)
		seg(12, 12, 15.4, 13.8)
	elseif kind == "bot" then
		-- Robô (Bot): antena, cabeça, olhos, boca
		dot(3.2, 12, 4.2)
		seg(12, 5.8, 12, 8.0)
		box(16.4, 12.8, 12, 14.4, 3.6)
		dot(2.8, 8.8, 14.0)
		dot(2.8, 15.2, 14.0)
		seg(9.8, 17.6, 14.2, 17.6)
	elseif kind == "server" then
		-- Servidor: duas unidades com ponto + ventilação
		for _, cy in ipairs({ 7.2, 16.8 }) do
			box(16.8, 5.6, 12, cy, 1.8)
			dot(2.4, 7.4, cy)
			seg(11.6, cy, 16.2, cy)
		end
	elseif kind == "memory" then
		-- Banco de dados (memória Lua): elipses empilhadas
		arcell(12, 6.4, 7.6, 2.8, 0, 360, 28)
		seg(4.4, 6.4, 4.4, 17.6)
		seg(19.6, 6.4, 19.6, 17.6)
		arcell(12, 12, 7.6, 2.8, 0, 180, 16)
		arcell(12, 17.6, 7.6, 2.8, 0, 180, 16)
	elseif kind == "monitor" then
		-- Monitor (resolução): tela, pé e base
		box(17.6, 12.8, 12, 10.4, 2.2)
		seg(12, 16.8, 12, 20.2)
		seg(8.2, 20.6, 15.8, 20.6)
	elseif kind == "info" then
		-- Informação (toast)
		ring(16.8, 12, 12)
		dot(2.6, 12, 8.0)
		seg(12, 11.6, 12, 16.4)
	elseif kind == "minimize" then
		seg(5.2, 12, 18.8, 12)
	elseif kind == "plus" then
		seg(5.2, 12, 18.8, 12)
		seg(12, 5.2, 12, 18.8)
	elseif kind == "maximize" then
		box(13.2, 13.2, 12, 12, 2.0)
	elseif kind == "restore" then
		-- Dois quadrados com oclusão: o da frente apaga o traço
		-- do de trás onde sobrepõe (sem isso vira blob cruzado)
		box(10.4, 10.4, 14.6, 9.4, 1.8)
		fillbox(10.4, 10.4, 9.4, 14.6, 1.8)
		box(10.4, 10.4, 9.4, 14.6, 1.8)
	elseif kind == "close" then
		seg(6.4, 6.4, 17.6, 17.6)
		seg(6.4, 17.6, 17.6, 6.4)
	elseif kind == "logoB" then
		-- Logo B desenhado (traço 2.8, sem fonte): haste, topo,
		-- barriga superior menor, meio, barriga inferior maior
		seg(7.6, 5.4, 7.6, 18.6, 2.8)
		seg(7.6, 5.4, 12.6, 5.4, 2.8)
		arc(12.6, 8.55, 3.15, -90, 90, 12, 2.8)
		seg(7.6, 11.7, 13.0, 11.7, 2.8)
		arc(13.0, 15.15, 3.45, -90, 90, 12, 2.8)
		seg(7.6, 18.6, 13.0, 18.6, 2.8)
	else
		-- Genérico p/ aba sem ícone conhecido: losango + ponto
		-- (caixa+ponto confundia com maximizar)
		seg(12, 3.6, 20.4, 12)
		seg(20.4, 12, 12, 20.4)
		seg(12, 20.4, 3.6, 12)
		seg(3.6, 12, 12, 3.6)
		dot(3.2, 12, 12)
	end

	return function(color, instant, newBgColor)
		for _, part in ipairs(parts) do
			if part.isOccluder then
				if newBgColor then
					if instant then
						part.obj.BackgroundColor3 = newBgColor
					else
						tween(part.obj, 0.18,
							{ BackgroundColor3 = newBgColor })
					end
				end
			elseif instant then
				if part.isStroke then
					part.obj.Color = color
				else
					part.obj.BackgroundColor3 = color
				end
			elseif part.isStroke then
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

-- Mesmo se o getgenv da cópia anterior era outro ambiente (inconsistente
-- entre execuções), a gui antiga sai da tela.
local old = playerGui:FindFirstChild("BotUI")
if old then
	old:Destroy()
end

local gui = create("ScreenGui", {
	Name = "BotUI",
	ResetOnSpawn = false,
	DisplayOrder = 10,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)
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
print(string.format("[Bot] Carregando UI %s | executor: %s",
	CONFIG.Version, executorName))

-- Toggle mínimo, disponível assim que a janela existe; a versão
-- completa (animação) substitui depois. O botão de emergência nunca
-- fica morto: sem janela, ele mostra/esconde a própria gui.
local toggleWindow = nil
local ownToggle = nil
local function publishToggle(fn)
	toggleWindow = fn
	ownToggle = fn
	env.__BotUIOwner = instanceId
	env.__BotToggle = fn
end

-- Pill "Bot" (emergência e flutuante): quadrado branco com o logo
-- B desenhado + texto. Devolve o label p/ o hover inverter a cor.
local function decorateBotPill(button)
	local square = create("Frame", {
		Name = "BotPillLogo",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = THEME.SurfaceActive,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 41,
	}, button)
	corner(square, 8)
	local holder = create("Frame", {
		Name = "BotPillIcon",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 42,
	}, square)
	buildIcon(holder, "logoB", 28)(THEME.TextDark, true)
	return create("TextLabel", {
		Name = "BotPillText",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 34, 0.5, 0),
		Size = UDim2.new(1, -38, 1, 0),
		BackgroundTransparency = 1,
		Text = CONFIG.Name,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 41,
	}, button)
end

-- Botão de emergência: nasce antes da janela, então mesmo se a
-- montagem falhar no meio ele fica na tela para mostrar/esconder.
local emergencyButton = create("TextButton", {
	Name = "BotEmergencyButton",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -14),
	Size = UDim2.fromOffset(88, 32),
	BackgroundColor3 = THEME.Background,
	BackgroundTransparency = 0.12,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	Visible = true,
	ZIndex = 40,
}, gui)
corner(emergencyButton, 16)
stroke(emergencyButton, 0.75)
decorateBotPill(emergencyButton)
emergencyButton.Activated:Connect(function()
	if toggleWindow then
		toggleWindow()
	elseif root then
		root.Visible = not root.Visible
		state.visible = root.Visible
	else
		gui.Enabled = not gui.Enabled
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

-- Pisos proporcionais: em viewport <224px o piso fixo de 200 quebrava
-- a margem; aqui o tamanho nunca passa do espaço disponível.
local function computeWindowSize(vp)
	local smallScreen = vp.X < 760 or vp.Y < 460
	local maxWidth = smallScreen and 500 or CONFIG.Width
	local maxHeight = smallScreen and 320 or CONFIG.Height
	return Vector2.new(
		math.max(math.min(maxWidth, vp.X - 16), math.min(120, vp.X)),
		math.max(math.min(maxHeight, vp.Y - 16), math.min(120, vp.Y))
	)
end

-- Altura da topbar DENTRO das coordenadas desta ScreenGui.
-- Com CoreUISafeInsets a origem já fica abaixo da topbar: inset = 0.
-- Se algum ambiente forçar IgnoreGuiInset (ou ScreenInsets virar
-- DeviceSafeInsets/Fullscreen), lê o PRIMEIRO retorno do
-- GetGuiInset() (top-left; o segundo é o bottom-right, ~0 — ler o
-- segundo foi o bug da v0.3.4). Lido na hora do uso, nunca cacheado:
-- girar o celular ou a topbar mudar invalida qualquer valor guardado.
local function topInset()
	local underTopBar = false
	pcall(function()
		if gui.IgnoreGuiInset == true then
			underTopBar = true
		end
	end)
	pcall(function()
		local insets = gui.ScreenInsets
		if insets == Enum.ScreenInsets.DeviceSafeInsets
			or insets == Enum.ScreenInsets.Fullscreen then
			underTopBar = true
		end
	end)
	if not underTopBar then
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
state.restoredHeight = startHeight

root = create("Frame", {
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
state.logicalPosition = Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)

-- Toggle mínimo já: se o resto da montagem falhar, o botão de
-- emergência mostra/esconde a janela de verdade.
publishToggle(function()
	if state.closed then
		return
	end
	state.visible = not state.visible
	root.Visible = state.visible
end)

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

-- alpha 1 = sombra visível, alpha 0 = sombra invisível.
-- Maximizado a sombra afina: com margem de 12px ela estendia além
-- da tela e era cortada reta nas bordas.
local function shadowFactor()
	return state.maximized and 0.45 or 1
end
local function fadeShadow(alpha, duration)
	alpha = alpha * shadowFactor()
	for _, entry in ipairs(shadowLayers) do
		tween(entry.layer, duration, {
			BackgroundTransparency = 1 - (1 - entry.target) * alpha,
		})
	end
end

local function setShadowInstant(alpha)
	alpha = alpha * shadowFactor()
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
local windowCorner = corner(window, 14)
stroke(window, 0.8)
sheen(window)

----------------------------------------------------------------------
-- Barra de título
----------------------------------------------------------------------

local titleBar = create("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, tokens.titleBarH),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 3,
}, window)

local logo = create("Frame", {
	Name = "Logo",
	Position = UDim2.fromOffset(12, 9),
	Size = UDim2.fromOffset(24, 24),
	BackgroundColor3 = THEME.SurfaceActive,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 4,
}, titleBar)
local logoCorner = corner(logo, 7)
local logoIconHolder = create("Frame", {
	Name = "LogoIcon",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 5,
}, logo)
local logoIconSize = 24
buildIcon(logoIconHolder, "logoB", logoIconSize)(THEME.TextDark, true)

local titleLabel = create("TextLabel", {
	Name = "Title",
	Position = UDim2.fromOffset(44, 5),
	Size = UDim2.new(1, -180, 0, 18),
	Active = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	BackgroundTransparency = 1,
	Text = CONFIG.Name,
	TextColor3 = THEME.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
}, titleBar)

local versionLabel = create("TextLabel", {
	Name = "Version",
	Position = UDim2.fromOffset(44, 23),
	Size = UDim2.new(1, -180, 0, 12),
	Active = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	BackgroundTransparency = 1,
	Text = CONFIG.Version,
	TextColor3 = THEME.TextMuted,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
}, titleBar)

local windowButtons = {}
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
		Active = true,
		ZIndex = 5,
	}, titleBar)
	local buttonCorner = corner(button, 8)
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

	local entry = { button = button, holder = holder, order = order,
		kind = iconKind, iconSize = 16, corner = nil }
	entry.corner = buttonCorner
	local setIconColor = buildIcon(holder, iconKind, 16, THEME.Surface)
	entry.setIconColor = function(color, instant)
		setIconColor(color, instant)
	end
	entry.rebuild = function(size)
		entry.iconSize = size
		holder.Size = UDim2.fromOffset(size, size)
		setIconColor = buildIcon(holder, entry.kind, size, THEME.Surface)
		setIconColor(THEME.Text, true, THEME.Surface)
	end
	table.insert(windowButtons, entry)
	addButtonEffects(button, {
		normal = THEME.Surface,
		hover = THEME.SurfaceActive,
		normalTransparency = 0.25,
		hoverTransparency = 0,
		onHover = function(hovering)
			-- Fundo inverte no hover: a oclusão do restore acompanha
			setIconColor(hovering and THEME.TextDark or THEME.Text,
				nil, hovering and THEME.SurfaceActive or THEME.Surface)
		end,
	})

	return button, holder, function(kind)
		entry.kind = kind
		setIconColor = buildIcon(holder, kind, entry.iconSize,
			THEME.Surface)
		setIconColor(THEME.Text, true, THEME.Surface)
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
	Position = UDim2.new(0, 12, 0, tokens.titleBarH),
	Size = UDim2.new(1, -24, 0, 1),
	BackgroundColor3 = THEME.Border,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 3,
}, window)

----------------------------------------------------------------------
-- Corpo: sidebar (com rolagem) + páginas
----------------------------------------------------------------------

local function sidebarWidthFor(windowWidth)
	-- v0.7.0: 19% da janela, piso 148 (ícone+"Configurações"),
	-- teto 216; janela estreita encolhe o piso p/ não roubar tudo.
	if windowWidth < 400 then
		return math.max(72, math.floor(windowWidth * 0.38 + 0.5))
	end
	return math.clamp(math.floor(windowWidth * 0.19 + 0.5),
		CONFIG.SidebarWidthMin, CONFIG.SidebarWidthMax)
end

local body = create("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(0, tokens.titleBarH + 1),
	Size = UDim2.new(1, 0, 1, -(tokens.titleBarH + 1)),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true,
	ZIndex = 2,
}, window)

local initialSidebarWidth = sidebarWidthFor(startWidth)
local sidebar = create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, initialSidebarWidth, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
}, body)

-- ScrollingFrame: com muitas abas, as de baixo continuam alcançáveis.
local sidebarList = create("ScrollingFrame", {
	Name = "SidebarList",
	Size = UDim2.new(1, 0, 1, -34),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = THEME.SurfaceActive,
	ScrollBarImageTransparency = 0.35,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollingEnabled = true,
	ElasticBehavior = Enum.ElasticBehavior.Always,
	VerticalScrollBarInset = Enum.ScrollBarInset.Always,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	Active = true,
	ZIndex = 2,
}, sidebar)
local sidebarPadding = padding(sidebarList, 10)
local sidebarLayout = create("UIListLayout", {
	Padding = UDim.new(0, 6),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebarList)

local sidebarFooter = create("TextLabel", {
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
	Active = false,
	ZIndex = 2,
}, sidebar)

-- Card de rodapé da sidebar (só Amplo-alto): avatar + apelido +
-- versão, preenchido pelo dashboard. Sem ele sobram ~450px vazios
-- na sidebar do PC maximizado.
local sidebarCard = create("Frame", {
	Name = "SidebarCard",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 14, 1, -14),
	Size = UDim2.new(1, -28, 0, 76),
	BackgroundColor3 = THEME.Surface,
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 2,
}, sidebar)
corner(sidebarCard, 12)
stroke(sidebarCard, 0.88)
local sidebarAvatarHolder = create("Frame", {
	Name = "SidebarAvatar",
	Position = UDim2.fromOffset(12, 14),
	Size = UDim2.fromOffset(48, 48),
	BackgroundColor3 = THEME.Track,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 3,
}, sidebarCard)
corner(sidebarAvatarHolder, 12)
local sidebarAvatarImage = create("ImageLabel", {
	Name = "SidebarAvatarImage",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = "",
	ScaleType = Enum.ScaleType.Crop,
	Active = false,
	ZIndex = 4,
}, sidebarAvatarHolder)
corner(sidebarAvatarImage, 12)
local sidebarCardName = create("TextLabel", {
	Name = "SidebarCardName",
	Position = UDim2.fromOffset(72, 14),
	Size = UDim2.new(1, -84, 0, 20),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = THEME.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Active = false,
	ZIndex = 3,
}, sidebarCard)
local sidebarCardNick = create("TextLabel", {
	Name = "SidebarCardNick",
	Position = UDim2.fromOffset(72, 34),
	Size = UDim2.new(1, -84, 0, 16),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = THEME.TextMuted,
	Font = Enum.Font.GothamMedium,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Active = false,
	ZIndex = 3,
}, sidebarCard)
create("TextLabel", {
	Name = "SidebarCardVersion",
	Position = UDim2.fromOffset(72, 50),
	Size = UDim2.new(1, -84, 0, 14),
	BackgroundTransparency = 1,
	Text = CONFIG.Name .. " " .. CONFIG.Version,
	TextColor3 = THEME.TextMuted,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Active = false,
	ZIndex = 3,
}, sidebarCard)

local pagesHolder = create("Frame", {
	Name = "Pages",
	Position = UDim2.fromOffset(initialSidebarWidth, 0),
	Size = UDim2.new(1, -initialSidebarWidth, 1, 0),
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
	TextTransparency = 0.96,
	Font = Enum.Font.GothamBlack,
	TextSize = 40,
	TextXAlignment = Enum.TextXAlignment.Right,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 1,
}, pagesHolder)

-- Alças de redimensionar: botões de verdade, área de toque maior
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
	Position = UDim2.new(1, 0, 0, tokens.titleBarH),
	Size = UDim2.new(0, 8, 1, -tokens.titleBarH - 40),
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
	Size = UDim2.new(1, -40, 0, 12),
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
	Active = false,
	ZIndex = 8,
}, window)
corner(sizeIndicator, 11)

local resizeDots = {}
for row = 0, 2 do
	for col = 0, 2 - row do
		local dot = create("Frame", {
			Name = "ResizeDot",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -5 - col * 5.8, 1, -5 - row * 5.8),
			Size = UDim2.fromOffset(3.4, 3.4),
			BackgroundColor3 = THEME.TextMuted,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, resizeHandle)
		corner(dot, 1.7)
		table.insert(resizeDots, dot)
	end
end
connect(resizeHandle.MouseEnter, function()
	for _, dot in ipairs(resizeDots) do
		tween(dot, 0.15, { BackgroundColor3 = THEME.Text })
	end
end)
local function resetResizeDots()
	for _, dot in ipairs(resizeDots) do
		tween(dot, 0.15, { BackgroundColor3 = THEME.TextMuted })
	end
end
connect(resizeHandle.MouseLeave, resetResizeDots)
registerHoverReset(resetResizeDots)

----------------------------------------------------------------------
-- Geometria e estado da janela
-- Sempre pelo canto superior esquerdo: minimizar, restaurar e
-- redimensionar mudam só o tamanho, nunca a posição sozinhos.
----------------------------------------------------------------------

local updateFloatButton -- atribuído quando o botão flutuante é criado
local toastHolder -- declarado aqui, criado na seção de toasts
local layoutToasts -- idem

local function rootPos()
	return Vector2.new(root.Position.X.Offset, root.Position.Y.Offset)
end

local function rootSize()
	return Vector2.new(root.Size.X.Offset, root.Size.Y.Offset)
end

local function setRootPos(pos)
	root.Position = UDim2.fromOffset(pos.X, pos.Y)
end

local function setLogicalPos(pos)
	state.logicalPosition = pos
	setRootPos(pos)
end

local function clampPos(pos, size)
	local vp = viewportSize()
	local grabX = math.min(90, size.X)
	local minX = -(size.X - grabX)
	local top = topInset()
	return Vector2.new(
		math.clamp(pos.X, minX, math.max(minX, vp.X - grabX)),
		math.clamp(pos.Y, top, math.max(top, vp.Y - tokens.titleBarH))
	)
end

-- Como clampPos, mas mantém a janela inteira na tela quando ela cabe
-- (rotação/mostrar): clampPos sozinho só garante um pedaço agarrável.
local function fitClampPos(pos, size)
	local vp = viewportSize()
	local clamped = clampPos(pos, size)
	local x, y = clamped.X, clamped.Y
	if size.X <= vp.X - 16 then
		x = math.clamp(x, 8, vp.X - size.X - 8)
	end
	if size.Y <= vp.Y - topInset() - 16 then
		y = math.clamp(y, topInset() + 8,
			math.max(topInset() + 8, vp.Y - size.Y - 8))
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
	body.Visible = not state.minimized
	notifyUiState()
end

-- Único lugar que liga/desliga o maximizado (ícone, flutuante, chrome).
local function setMaximized(value)
	state.maximized = value
	setMaximizeIcon(value and "restore" or "maximize")
	if shadowEnabled and state.visible and not state.closed then
		fadeShadow(1, 0.3)
	end
	if updateFloatButton then
		updateFloatButton()
	end
	updateChrome()
end

-- Geometria do maximizado: margem em volta, teto de tamanho e
-- centralizado no espaço útil (abaixo da topbar). Nunca fullscreen
-- colado nas bordas; piso proporcional em viewport pequeno.
local function maximizedGeometry(vp)
	-- Margem proporcional em viewport minúsculo: nunca zero/colado,
	-- nunca maior que o espaço permite.
	local margin = math.min(CONFIG.MaximizeMargin,
		math.max(4, math.floor(math.min(vp.X, vp.Y) / 20)))
	local top = topInset() + margin
	local availWidth = math.max(vp.X - margin * 2, math.min(120, vp.X))
	local availHeight = math.max(vp.Y - top - margin, math.min(120, vp.Y))
	local width = math.min(availWidth, CONFIG.MaxWindowWidth)
	local height = math.min(availHeight, CONFIG.MaxWindowHeight)
	local pos = Vector2.new(
		(vp.X - width) / 2,
		top + math.max(0, (availHeight - height) / 2)
	)
	return pos, Vector2.new(width, height)
end

-- Restaurar: posição/tamanho salvos EXATOS quando cabem; se a tela
-- encolheu, limita ao viewport e encaixa inteiro (fitClamp) em vez
-- de devolver pendurado fora da tela. O tamanho salvo NÃO é
-- reescrito pelo limite de tela (B7): encolher por falta de espaço
-- não vira o novo "salvo" permanente.
local function restoredGeometry()
	local vp = viewportSize()
	local savedSize = state.savedSize or computeWindowSize(vp)
	local savedPos = state.savedPosition or centeredPos(savedSize)
	local size = Vector2.new(
		math.max(math.min(savedSize.X, vp.X - 16), math.min(120, vp.X)),
		state.minimized and (tokens.titleBarH + 1)
			or math.max(math.min(savedSize.Y, vp.Y - 16),
				math.min(120, vp.Y))
	)
	local pos = fitClampPos(savedPos, size)
	return pos, size
end

-- Geometria final do estado atual (p/ snap ao interromper tween).
local function stateGeometry()
	local vp = viewportSize()
	if state.maximized then
		local pos, size = maximizedGeometry(vp)
		if state.minimized then
			size = Vector2.new(size.X, tokens.titleBarH + 1)
		end
		return pos, size
	end
	local size = rootSize()
	if state.minimized then
		size = Vector2.new(size.X, tokens.titleBarH + 1)
	end
	return state.logicalPosition or rootPos(), size
end

-- Tela mudou (girar/redimensionar): reaplica a geometria do estado
-- atual — inclusive minimizado+maximizado e escondido. Durante uma
-- animação, marca pendente e reaplica ao fim dela (endAnim).
revalidateViewport = function()
	if not alive() then
		return
	end
	if state.animating or inputOwner then
		-- Girar durante animação OU arrasto (B8): adia; aplicar no
		-- meio do gesto briga com a origem capturada e salta.
		pendingViewport = true
		return
	end
	local vp = viewportSize()
	if layoutToasts then
		layoutToasts()
	end
	if state.maximized then
		local pos, size = maximizedGeometry(vp)
		-- restoredHeight é a altura NORMAL salva; sobrescrever com
		-- a maximizada quebrava o arrastar p/ fora minimizado.
		local height = state.minimized and (tokens.titleBarH + 1) or size.Y
		root.Size = UDim2.fromOffset(size.X, height)
		setLogicalPos(pos)
		if not state.visible then
			state.hiddenPosition = pos
		end
	else
		local size = rootSize()
		local fitted = Vector2.new(
			math.max(math.min(size.X, vp.X - 16), math.min(120, vp.X)),
			state.minimized and size.Y
				or math.max(math.min(size.Y, vp.Y - 16), math.min(120, vp.Y))
		)
		if fitted ~= size then
			root.Size = UDim2.fromOffset(fitted.X, fitted.Y)
		end
		if not state.visible then
			-- Escondido girando: a posição guardada não pode ficar
			-- obsoleta fora da tela nova.
			local hidden = fitClampPos(state.hiddenPosition or state.logicalPosition
				or rootPos(), fitted)
			state.hiddenPosition = hidden
			setLogicalPos(hidden)
		else
			setLogicalPos(fitClampPos(state.logicalPosition or rootPos(), fitted))
		end
	end
	updateChrome()
	if applyResponsive then
		local size = rootSize()
		applyResponsive(size.X, state.minimized
			and state.restoredHeight or size.Y, true)
	end
	if updateFloatButton then
		updateFloatButton()
	end
end

local minimize, maximize -- recursão mútua (fila de intenção)
minimize = function()
	if state.closed then
		return
	end
	if state.animating then
		if animOwner == openingToken then
			supersedeAnim()
		else
			-- Intenção enfileirada (B5): executa ao fim do tween
			-- em vez de descartar o toque em silêncio.
			pendingWindowAction = minimize
			return
		end
	end
	local token = beginAnim()
	local size = rootSize()
	local vp = viewportSize()

	if not state.minimized then
		-- Só grava altura restaurável de verdade (não o título).
		if size.Y > tokens.titleBarH + 1 then
			state.restoredHeight = size.Y
		end
		state.minimized = true
		setMinimizeIcon("plus")
		updateChrome()
		local t = tween(root, 0.32, {
			Size = UDim2.fromOffset(size.X, tokens.titleBarH + 1),
		})
		waitAnim(t, token)
	else
		state.minimized = false
		setMinimizeIcon("minimize")
		body.Visible = true
		updateChrome()
		local targetPos, targetSize
		if state.maximized then
			targetPos, targetSize = maximizedGeometry(vp)
		else
			targetSize = Vector2.new(size.X,
				math.max(math.min(state.restoredHeight, vp.Y - 16),
					math.min(120, vp.Y)))
			-- Encaixa inteiro sem encolher o salvo: perto do fundo
			-- a janela sobe o necessário em vez de achatar (B7).
			targetPos = fitClampPos(rootPos(), targetSize)
		end
		if applyResponsive then
			applyResponsive(targetSize.X, targetSize.Y, true)
		end
		state.logicalPosition = targetPos
		local t = tween(root, 0.36, {
			Position = UDim2.fromOffset(targetPos.X, targetPos.Y),
			Size = UDim2.fromOffset(targetSize.X, targetSize.Y),
		})
		waitAnim(t, token)
	end

	if animOwner == token then
		updateChrome()
	end
	endAnim(token)
end

maximize = function()
	if state.closed then
		return
	end
	if state.animating then
		if animOwner == openingToken then
			supersedeAnim()
		else
			pendingWindowAction = maximize -- B5: enfileira, não descarta
			return
		end
	end
	local token = beginAnim()
	local vp = viewportSize()
	local pos, size
	-- Minimizado: o botão promete maximizar/restaurar — faz os dois
	-- numa animação só (B13), em vez de só desminimizar.
	local wasMinimized = state.minimized
	if wasMinimized then
		state.minimized = false
		setMinimizeIcon("minimize")
		body.Visible = true
	end
	if not state.maximized then
		state.savedPosition = state.logicalPosition or rootPos()
		local current = rootSize()
		state.savedSize = Vector2.new(current.X,
			wasMinimized and state.restoredHeight or current.Y)
		setMaximized(true)
		pos, size = maximizedGeometry(vp)
	else
		setMaximized(false)
		pos, size = restoredGeometry()
	end
	-- Tokens do tamanho-ALVO desde o início: o conteúdo reflui uma
	-- vez e a janela revela; sem layout por frame (A12/B9).
	if applyResponsive then
		applyResponsive(size.X, size.Y, true)
	end
	state.logicalPosition = pos
	local t = tween(root, 0.38, {
		Position = UDim2.fromOffset(pos.X, pos.Y),
		Size = UDim2.fromOffset(size.X, size.Y),
	})
	waitAnim(t, token)
	if animOwner == token then
		updateChrome()
	end
	endAnim(token)
end

-- Cleanup idempotente e por identidade: só limpa o ambiente se ele
-- ainda apontar para esta cópia; chamar de novo é no-op.
local cleanup
cleanup = function()
	if cleaned then
		return
	end
	cleaned = true
	state.closed = true
	notifyUiState()
	supersedeAnim()
	endAllDrags()
	cancelAllTweens()
	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	for i = #connections, 1, -1 do
		connections[i] = nil
	end
	resetSink()
	if env.__BotUICleanup == cleanup then
		env.__BotUICleanup = nil
	end
	if env.__BotToggle == ownToggle then
		env.__BotToggle = nil
	end
	if env.__BotUIOwner == instanceId then
		env.__BotUIOwner = nil
	end
	gui:Destroy()
end
env.__BotUICleanup = cleanup
env.__BotUIOwner = instanceId

local function close()
	if state.closed then
		return
	end
	state.closed = true
	notifyUiState()
	supersedeAnim()
	local token = beginAnim()
	fadeShadow(0, 0.25)
	local pos = state.logicalPosition or rootPos()
	local t = tween(root, 0.25, {
		Position = UDim2.fromOffset(pos.X, pos.Y + 16),
	}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	if t then
		t.Completed:Wait()
	end
	endAnim(token)
	cleanup()
end

-- Mostrar/esconder pela posição-alvo lógica: spam de toggle não
-- deriva +12px por ciclo, e interromper a animação não perde o alvo.
local function setVisible(visible)
	if state.closed or state.visible == visible then
		return
	end
	supersedeAnim()
	local token = beginAnim()
	state.visible = visible
	notifyUiState()
	if updateFloatButton then
		updateFloatButton()
	end
	if visible then
		-- Snap da geometria do estado (B4): esconder no meio do
		-- tween de maximizar/restaurar congelava o tamanho
		-- intermediário; mostrar aplica pos+size finais.
		local target, targetSize = stateGeometry()
		if not state.maximized then
			target = fitClampPos(state.hiddenPosition or target,
				targetSize)
		end
		root.Size = UDim2.fromOffset(targetSize.X, targetSize.Y)
		if applyResponsive then
			applyResponsive(targetSize.X,
				state.minimized and state.restoredHeight
					or targetSize.Y, true)
		end
		state.hiddenPosition = target
		state.logicalPosition = target
		root.Visible = true
		if toastHolder then
			toastHolder.Visible = true
		end
		setRootPos(target + Vector2.new(0, 12))
		setShadowInstant(0)
		if shadowEnabled then
			fadeShadow(1, 0.3)
		end
		local t = tween(root, 0.3, {
			Position = UDim2.fromOffset(target.X, target.Y),
		})
		waitAnim(t, token)
		if animOwner == token then
			setRootPos(target)
		end
	else
		resetHover()
		-- Snap antes de esconder: tamanho intermediário de tween
		-- interrompido não fica congelado p/ o próximo mostrar.
		local snapPos, snapSize = stateGeometry()
		root.Size = UDim2.fromOffset(snapSize.X, snapSize.Y)
		local target = state.maximized and snapPos
			or (state.logicalPosition or rootPos())
		state.hiddenPosition = target
		state.logicalPosition = target
		fadeShadow(0, 0.22)
		local t = tween(root, 0.22, {
			Position = UDim2.fromOffset(target.X, target.Y + 12),
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		waitAnim(t, token)
		if animOwner == token and not state.visible and not state.closed then
			root.Visible = false
			if toastHolder then
				toastHolder.Visible = false
			end
			setRootPos(target)
		end
	end
	endAnim(token)
end

connectTap(minimizeButton, function()
	task.spawn(minimize)
end, false)
connectTap(maximizeButton, function()
	task.spawn(maximize)
end, false)
connectTap(closeButton, function()
	task.spawn(close)
end, false)

local lastTitleClick = -10
connect(dragArea.InputBegan, function(input)
	-- Clique/toque duplo na barra de título alterna maximizar.
	-- Com um arrasto já ativo, isto é um segundo dedo: não conta.
	if inputOwner then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		local now = os.clock()
		if now - lastTitleClick < 0.35 then
			lastTitleClick = -10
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
	Size = UDim2.fromOffset(88, 32),
	BackgroundColor3 = THEME.Background,
	BackgroundTransparency = 0.12,
	Text = "",
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 40,
}, gui)
corner(floatButton, 16)
stroke(floatButton, 0.75)
local floatLabel = decorateBotPill(floatButton)
addButtonEffects(floatButton, {
	normal = THEME.Background,
	hover = THEME.SurfaceActive,
	normalTransparency = 0.12,
	hoverTransparency = 0,
	onHover = function(hovering)
		tween(floatLabel, 0.18, {
			TextColor3 = hovering and THEME.TextDark or THEME.Text,
		})
	end,
})
connectTap(floatButton, function()
	task.spawn(setVisible, not state.visible)
end, false)
-- Só com a janela escondida (v0.6.0, scroll): visível, ele ficava
-- sobre a base da lista no celular e o gesto ali não rolava (e um
-- toque escondia a UI). Esconder no celular = minimizar na titlebar;
-- escondida (RightShift/API), o flutuante é o caminho de volta.
updateFloatButton = function()
	floatButton.Visible = floatEnabled and not state.visible
end
updateFloatButton()
publishToggle(function()
	task.spawn(setVisible, not state.visible)
end)
emergencyButton:Destroy()

connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
	if alive() then
		revalidateViewport()
	end
end)

----------------------------------------------------------------------
-- Arrastar e redimensionar (dono único de input)
----------------------------------------------------------------------

local function isDragInput(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

-- O dedo dono é o InputObject que começou. Mouse é a exceção: o
-- InputChanged vem como MouseMovement (outro objeto), então para
-- mouse aceita movimento e encerra no MouseButton1.
local function ownerMoved(owner, input)
	if owner.UserInputType == Enum.UserInputType.Touch then
		return input == owner
	end
	return input.UserInputType == Enum.UserInputType.MouseMovement
end

local function ownerEnded(owner, input)
	if owner.UserInputType == Enum.UserInputType.Touch then
		return input == owner
	end
	return input.UserInputType == Enum.UserInputType.MouseButton1
end

-- onDrag(nil, true, input) captura o estado inicial;
-- onDrag(delta, false, start, input) move; retornar
-- { __recapture = true, value = novoStart } recaptura a origem
-- (arrasto capturado durante animação não salta depois).
local function makeDraggable(handle, onDrag, onEnd)
	local owner = nil
	local dragStart, startValue
	local controller = {}

	local function endDrag()
		if not owner then
			return
		end
		owner = nil
		if inputOwner == controller then
			inputOwner = nil
		end
		dragEnders[endDrag] = nil
		sinkGameInput(false)
		if onEnd then
			onEnd()
		end
		if pendingViewport and not state.animating then
			pendingViewport = false
			revalidateViewport()
		end
	end
	controller.cancel = endDrag
	controller.getOwner = function()
		return owner
	end

	connect(handle.InputBegan, function(input)
		if state.closed or owner or inputOwner then
			return -- segundo dedo (mesmo handle ou outro): ignorado
		end
		if isDragInput(input) then
			owner = input
			inputOwner = controller
			dragEnders[endDrag] = true
			sinkGameInput(true)
			dragStart = input.Position
			startValue = onDrag(nil, true, nil, input)
		end
	end)

	connect(UserInputService.InputChanged, function(input)
		if owner and ownerMoved(owner, input) then
			local delta = input.Position - dragStart
			local result = onDrag(Vector2.new(delta.X, delta.Y), false,
				startValue, input)
			if type(result) == "table" and result.__recapture then
				dragStart = input.Position
				startValue = result.value
			end
		end
	end)

	connect(UserInputService.InputEnded, function(input)
		if owner and ownerEnded(owner, input) then
			endDrag()
		end
	end)

	return controller
end

makeDraggable(dragArea, function(delta, isStart, start, input)
	if isStart then
		local pos = rootPos()
		local size = rootSize()
		return {
			pos = pos,
			size = size,
			inputPos = input.Position,
			-- fração horizontal do ponto agarrado, para ancorar ao
			-- sair do maximizado sem pulo
			grabRatioX = size.X > 0
				and math.clamp((input.Position.X - pos.X) / size.X, 0, 1) or 0.5,
			restored = false,
		}
	end
	if state.animating then
		if delta.Magnitude < 6 then
			return
		end
		-- Assumir durante a animação: cancela o tween e recaptura a
		-- origem aqui, senão a janela salta quando a animação acaba.
		supersedeAnim()
		local pos = rootPos()
		local size = rootSize()
		return {
			__recapture = true,
			value = {
				pos = pos,
				size = size,
				inputPos = input.Position,
				grabRatioX = size.X > 0
					and math.clamp((input.Position.X - pos.X) / size.X, 0, 1) or 0.5,
				restored = not state.maximized,
			},
		}
	end
	if state.maximized then
		if delta.Magnitude < 6 then
			return
		end
		setMaximized(false)
		local vp = viewportSize()
		local saved = state.savedSize or computeWindowSize(vp)
		local height = state.minimized and (tokens.titleBarH + 1)
			or math.min(saved.Y, math.max(vp.Y - 16, math.min(120, vp.Y)))
		if state.minimized then
			-- Minimizado+maximizado: mantém só o título, sem body.
			state.restoredHeight = math.min(saved.Y,
				math.max(vp.Y - 16, math.min(120, vp.Y)))
		end
		local width = math.min(saved.X, math.max(vp.X - 16, math.min(120, vp.X)))
		root.Size = UDim2.fromOffset(width, height)
		if applyResponsive then
			applyResponsive(width, state.minimized
				and state.restoredHeight or height, true)
		end
		-- Ancora proporcional ao ponto agarrado: o cursor continua
		-- sobre o mesmo ponto relativo da barra de título.
		local currentX = start.inputPos.X + delta.X
		start.pos = Vector2.new(
			currentX - start.grabRatioX * width,
			start.pos.Y + delta.Y
		)
		start.restored = true
		updateChrome()
		setLogicalPos(clampPos(start.pos, rootSize()))
		return
	end
	setLogicalPos(clampPos(start.pos + delta, rootSize()))
end, function()
	-- Soltou o título: se um tween foi interrompido no caminho, a
	-- geometria do estado é aplicada (nada de tamanho intermediário
	-- congelado) e o layout final roda uma vez.
	if state.maximized and not state.animating then
		local pos, size = stateGeometry()
		root.Size = UDim2.fromOffset(size.X, size.Y)
		setLogicalPos(pos)
	end
	if applyResponsive and not state.animating then
		local size = rootSize()
		applyResponsive(size.X, state.minimized
			and state.restoredHeight or size.Y, true)
	end
end)

local sizeIndicatorToken = 0
local function showSizeIndicator(size)
	sizeIndicatorToken = sizeIndicatorToken + 1
	sizeIndicator.Text = string.format("%d × %d",
		math.floor(size.X + 0.5), math.floor(size.Y + 0.5))
	sizeIndicator.Visible = true
end
local function hideSizeIndicatorSoon()
	local token = sizeIndicatorToken
	task.delay(0.6, function()
		if token == sizeIndicatorToken and alive() then
			sizeIndicator.Visible = false
		end
	end)
end

local function makeResizable(handle, axisX, axisY)
	local activated = false
	local activationOffset = Vector2.new(0, 0)
	return makeDraggable(handle, function(delta, isStart, startSize)
		if isStart then
			activated = false
			activationOffset = Vector2.new(0, 0)
			-- NÃO desmaximiza no toque (B2): toque acidental na
			-- borda/canto mantinha a geometria maximizada como
			-- "normal" e quebrava o ciclo maximizar/restaurar.
			return rootSize()
		end
		if state.minimized then
			return
		end
		if not activated then
			if delta.Magnitude < 6 then
				return
			end
			activated = true
			if state.animating then
				supersedeAnim()
			end
			if state.maximized then
				setMaximized(false)
				updateChrome()
			end
			-- Desconta o limiar: sem pulo, e o resto do mesmo
			-- movimento já redimensiona.
			activationOffset = Vector2.new(delta.X * 6 / delta.Magnitude,
				delta.Y * 6 / delta.Magnitude)
		end
		delta = delta - activationOffset
		local vp = viewportSize()
		local pos = rootPos()
		local minWidth = math.min(CONFIG.MinWidth,
			math.max(vp.X - 16, math.min(120, vp.X)))
		local minHeight = math.min(CONFIG.MinHeight,
			math.max(vp.Y - 16, math.min(120, vp.Y)))
		local maxWidth = math.max(minWidth, vp.X - math.max(pos.X, 0) - 8)
		local maxHeight = math.max(minHeight, vp.Y - math.max(pos.Y, 0) - 8)
		local newSize = Vector2.new(
			math.floor((axisX and math.clamp(
				startSize.X + delta.X, minWidth, maxWidth)
				or startSize.X) + 0.5),
			math.floor((axisY and math.clamp(
				startSize.Y + delta.Y, minHeight, maxHeight)
				or startSize.Y) + 0.5)
		)
		root.Size = UDim2.fromOffset(newSize.X, newSize.Y)
		showSizeIndicator(newSize)
		-- Layout quantizado durante o resize manual (A12): só
		-- reaplica quando o tamanho anda de verdade; o fim do
		-- gesto força o layout final.
		if applyResponsive then
			applyResponsive(newSize.X, newSize.Y, false)
		end
	end, function()
		hideSizeIndicatorSoon()
		if activated and applyResponsive then
			local size = rootSize()
			applyResponsive(size.X, size.Y, true)
		end
		activated = false
	end)
end

local cornerController = makeResizable(resizeHandle, true, true)
makeResizable(resizeEdgeRight, true, false)
makeResizable(resizeEdgeBottom, false, true)

-- Toque duplo no canto volta ao tamanho padrão (posição não muda).
-- Cancela o resize que o segundo toque acabou de começar e zera o
-- relógio para um terceiro toque não redisparar.
local lastResizeTap = -10
connect(resizeHandle.InputBegan, function(input)
	if not isDragInput(input) or state.closed then
		return
	end
	-- Só conta o toque que o resize aceitou (segundo dedo, não).
	if cornerController.getOwner() ~= input then
		return
	end
	local now = os.clock()
	if now - lastResizeTap < 0.35
		and not state.minimized and not state.animating then
		lastResizeTap = -10
		cornerController.cancel()
		if state.maximized then
			setMaximized(false)
		end
		-- Tamanho padrão CENTRALIZADO (B13): antes animava na
		-- posição maximizada, sem atualizar a posição salva.
		local size = computeWindowSize(viewportSize())
		local pos = centeredPos(size)
		state.savedSize = size
		state.savedPosition = pos
		state.logicalPosition = pos
		if applyResponsive then
			applyResponsive(size.X, size.Y, true)
		end
		local token = beginAnim()
		task.spawn(function()
			local t = tween(root, 0.35, {
				Position = UDim2.fromOffset(pos.X, pos.Y),
				Size = UDim2.fromOffset(size.X, size.Y),
			})
			waitAnim(t, token)
			endAnim(token)
		end)
		showSizeIndicator(size)
		hideSizeIndicatorSoon()
	else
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

layoutToasts = function()
	local vp = viewportSize()
	-- Largura acompanha a escala; maximizado, sobe p/ não cobrir o
	-- canto de resize/indicador de tamanho (B12).
	local targetWidth = math.floor(280 * math.clamp(tokens.s, 0.9, 1.2) * tokens.uiScale)
	local width = math.min(targetWidth,
		math.max(vp.X - 32, math.min(160, vp.X - 16)))
	local height = math.min(400, math.max(vp.Y - 32, math.min(160, vp.Y - 16)))
	toastHolder.Size = UDim2.fromOffset(width, height)
	toastHolder.Position = UDim2.new(1, -16, 1,
		state.maximized and -64 or -16)
end
layoutToasts()

local toastCount = 0
local activeToasts = {}

local function truncateText(text, maxLength)
	if #text <= maxLength then
		return text
	end
	local cut = maxLength - 3
	-- Não corta no meio de um caractere UTF-8 quando dá para saber.
	local ok, len = pcall(function()
		return utf8.len(text:sub(1, cut))
	end)
	if ok and not len then
		while cut > 0 and not utf8.len(text:sub(1, cut)) do
			cut = cut - 1
		end
	end
	return text:sub(1, cut) .. "…"
end

local function removeToast(toast)
	for i, other in ipairs(activeToasts) do
		if other == toast then
			table.remove(activeToasts, i)
			break
		end
	end
	if toast.Parent then
		toast:Destroy()
	end
end

local function clearToasts()
	while #activeToasts > 0 do
		removeToast(activeToasts[1])
	end
end

-- force = erro/aviso importante: aparece mesmo com as
-- notificações desligadas em Configurações.
local function notify(title, message, force)
	if state.closed then
		return
	end
	if not notificationsEnabled and not force then
		return
	end
	title = truncateText(title == nil and "Bot" or tostring(title), 60)
	message = truncateText(message == nil and "" or tostring(message), 240)

	layoutToasts()
	-- No máximo 4 toasts: o mais antigo sai
	while #activeToasts >= 4 do
		removeToast(activeToasts[1])
	end

	toastCount = toastCount + 1
	local holderWidth = toastHolder.Size.X.Offset
	local textWidth = math.max(holderWidth - 80, 60)
	local textHeight = 16
	pcall(function()
		textHeight = TextService:GetTextSize(
			message, 11, Enum.Font.Gotham, Vector2.new(textWidth, 200)
		).Y
	end)
	local vp = viewportSize()
	local maxToastHeight = math.max(math.min(112, vp.Y - 48), 58)
	local height = math.clamp(36 + textHeight, 58, maxToastHeight)

	local toast = create("Frame", {
		Name = "Toast",
		LayoutOrder = toastCount,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = THEME.Background,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = false, -- não bloqueia resize/clique embaixo dele
		ZIndex = 20,
	}, toastHolder)
	corner(toast, tokens.radius)
	stroke(toast, 0.78)
	sheen(toast)
	table.insert(activeToasts, toast)

	local toastOffset = create("UIPadding", { PaddingLeft = UDim.new(0, 24) }, toast)

	local toastBar = create("Frame", {
		Name = "ToastBar",
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.fromOffset(3, height - 24),
		BackgroundColor3 = THEME.SurfaceActive,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 21,
	}, toast)
	corner(toastBar, 1.5)
	local toastIcon = create("Frame", {
		Name = "ToastIcon",
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 21,
	}, toast)
	buildIcon(toastIcon, "info", 18)(THEME.TextMuted, true)

	create("TextLabel", {
		Name = "ToastTitle",
		Position = UDim2.fromOffset(40, 8),
		Size = UDim2.new(1, -50, 0, 18),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamBold,
		TextSize = math.floor(13 * math.clamp(tokens.s, 0.92, 1.2) * tokens.uiScale),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 21,
	}, toast)

	create("TextLabel", {
		Name = "ToastMessage",
		Position = UDim2.fromOffset(40, 27),
		Size = UDim2.new(1, -50, 0, height - 34),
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

	tween(toastOffset, 0.38, { PaddingLeft = UDim.new(0, 12) })
	-- Expira só com a janela visível: toast escondido não some sem ver.
	local remaining = 3.2
	local function expireStep()
		if not alive() or not toast.Parent then
			return
		end
		if not state.visible then
			task.delay(0.25, expireStep)
			return
		end
		remaining = remaining - 0.25
		if remaining > 0 then
			task.delay(0.25, expireStep)
			return
		end
		tween(toastOffset, 0.25, { PaddingLeft = UDim.new(0, 24) },
			Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.25, function()
			if alive() then
				removeToast(toast)
			end
		end)
	end
	task.delay(0.25, expireStep)
end

----------------------------------------------------------------------
-- Abas e componentes
----------------------------------------------------------------------

local Bot = {}
local tabs = {}
local activeTab = nil

local layoutPages -- definido abaixo, usado por selectTab
local function selectTab(tab)
	if state.closed then
		return
	end
	if activeTab == tab then
		-- Re-tap na aba ativa: retry do dashboard (com throttle) e
		-- canvas recalculado, sem trocar de aba nem rolar ao topo.
		if tab.UpdateCanvas then
			tab.UpdateCanvas()
		end
		notifyUiState()
		return
	end
	resetHover()
	local previous = activeTab
	activeTab = tab

	for _, other in ipairs(tabs) do
		local isActive = other == tab
		other.IsActive = isActive
		tween(other.Button, 0.22, {
			BackgroundColor3 = isActive and THEME.SurfaceActive or THEME.Surface,
			BackgroundTransparency = isActive and 0 or 0.45,
		})
		if other.Label then
			tween(other.Label, 0.22, {
				TextColor3 = isActive and THEME.TextDark or THEME.TextMuted,
			})
		end
		if other.SetIconColor then
			other.SetIconColor(isActive and THEME.TextDark or THEME.TextMuted)
		end
		tween(other.Indicator, 0.25, {
			Size = UDim2.fromOffset(3, isActive and math.floor(tokens.tabH * 0.45) or 0),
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
	if layoutPages then
		layoutPages(true)
	end
	if tab.UpdateCanvas then
		tab.UpdateCanvas()
	end
	notifyUiState()
end

-- Altura dinâmica simples para label longo: quebra de linha ligada e
-- card mais alto conforme o tamanho do texto (sem truncar).
local function estimatedLines(text, charsPerLine, tab, reserve, fontSize)
	local str = tostring(text or "")
	local length = #str
	pcall(function()
		length = utf8.len(str) or length
	end)
	-- Largura real da lista quando conhecida: na coluna 640 sobrava
	-- altura vazia; em card estreito o texto vazava p/ o próximo.
	if tab and tab.List then
		local listWidth = 0
		pcall(function()
			listWidth = tab.List.AbsoluteSize.X
		end)
		if listWidth and listWidth > 80 then
			local usable = math.min(listWidth, CONFIG.MaxContentWidth)
				- (reserve or 48)
			local perChar = (fontSize or 13) * 0.52
			charsPerLine = math.clamp(
				math.floor(usable / perChar), 10, 110)
		end
	end
	return math.max(1, math.min(5, math.ceil(length / charsPerLine)))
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
		-- Passivo (v0.6.0): card Active cobria ~90% da lista e
		-- sinkava o gesto de rolagem no celular. Quem sinka é a
		-- lista; janela/body Active seguram o input do jogo.
		Active = false,
		ZIndex = 3,
	}, tab.List)
	local cardCorner = corner(card, tokens.radius)
	local cardStroke = stroke(card, 0.88)
	connect(card.MouseEnter, function()
		tween(card, 0.18, { BackgroundTransparency = 0.02 })
		tween(cardStroke, 0.18, { Transparency = 0.68 })
	end)
	local function resetCard()
		tween(card, 0.18, { BackgroundTransparency = 0.12 })
		tween(cardStroke, 0.18, { Transparency = 0.88 })
	end
	connect(card.MouseLeave, resetCard)
	registerHoverReset(resetCard)
	return card, cardCorner
end

local function cardLabel(card, text, widthOffset, height)
	return create("TextLabel", {
		Name = "CardLabel",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, widthOffset or -24, 0, height or card.Size.Y.Offset),
		BackgroundTransparency = 1,
		Text = tostring(text or ""),
		TextColor3 = THEME.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = tokens.compFont,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Active = false,
		ZIndex = 4,
	}, card)
end

----------------------------------------------------------------------
-- Layout responsivo (v0.7.0)
-- applyResponsive(w, h, force) é o ÚNICO caminho de layout:
-- tokens do tamanho-alvo -> chrome -> sidebar/abas -> grade ->
-- dashboard/componentes de TODAS as abas -> canvas clampado.
-- Chamado: no início do tween (tamanho-alvo), no fim do tween
-- (force, tamanho real), quantizado no resize manual e ao girar.
-- NUNCA por frame do tween (A12) e sem cache saturado (B1: a
-- chave antiga era min(available,640), que congelava a coluna
-- encostada à esquerda quando o tween cruzava a faixa 626-640).
----------------------------------------------------------------------

local function linesFor(text, usableWidth, fontSize)
	local str = tostring(text or "")
	local length = #str
	pcall(function()
		length = utf8.len(str) or length
	end)
	local perChar = (fontSize or 13) * 0.52
	local charsPerLine = math.clamp(
		math.floor(math.max(usableWidth, 40) / perChar), 8, 140)
	return math.max(1, math.min(5, math.ceil(length / charsPerLine)))
end

-- Registro de componentes p/ relayout (B6) e grade: cada item
-- sabe se redesenhar p/ (largura, tokens, alturaForçada?) e
-- devolve a altura natural. Layout fn idempotente (chamada 2x).
local function registerItem(tab, kind, card, layoutFn)
	local item = { kind = kind, card = card, layout = layoutFn }
	table.insert(tab.Items, item)
	if tab.LayoutItems then
		tab.LayoutItems()
	end
	return item
end

-- Grade v0.8.0 (Módulos/Configurações maximizados sem estranheza):
-- segmentos por seção; packable = toggle/botão/slider/info (slider
-- também empacota — linha inteira destoava e quebrava o par);
-- item ímpar sozinho na linha ocupa a LINHA INTEIRA, nunca meia
-- largura com vazio ao lado; alturas uniformes por linha (passe 1
-- natural, passe 2 com altura forçada e bloco centrado); respiro
-- extra antes de seção; stretch-to-fill com teto por linha mata a
-- metade inferior vazia em tela alta/PC sem inchar o celular
-- (conteúdo maior que o viewport => stretch 0 e rola).
-- item.layout(cardW, tokens, rowH?) precisa ser idempotente:
-- é chamado 2x por layout (só seta Size/Position/TextSize).
local PACKABLE = { toggle = true, button = true, slider = true,
	info = true }
local function layoutTabItems(tab, gridW, viewportH)
	if tab.DashboardLayout then
		tab.DashboardLayout(gridW, tokens)
		return
	end
	local gap = tokens.gap
	local colW = math.floor((gridW - gap) / 2)
	local col2W = gridW - colW - gap -- 2ª coluna absorve o pixel ímpar
	local rows, segment = {}, {}
	local function flush()
		if tokens.columns == 1 then
			for _, item in ipairs(segment) do
				rows[#rows + 1] = { stretch = true,
					items = { { item, 0, gridW } } }
			end
		else
			for i = 1, #segment, 2 do
				if segment[i + 1] then
					rows[#rows + 1] = { stretch = true, items = {
						{ segment[i], 0, colW },
						{ segment[i + 1], colW + gap, col2W } } }
				else -- órfão: linha inteira, nunca meia largura
					rows[#rows + 1] = { stretch = true,
						items = { { segment[i], 0, gridW } } }
				end
			end
		end
		segment = {}
	end
	for _, item in ipairs(tab.Items) do
		if PACKABLE[item.kind] then
			segment[#segment + 1] = item
		else
			flush()
			rows[#rows + 1] = { stretch = item.kind == "note",
				section = item.kind == "label",
				items = { { item, 0, gridW } } }
		end
	end
	flush()
	-- Passe 1: alturas naturais
	local total = 0
	for index, row in ipairs(rows) do
		row.topExtra = (row.section and index > 1) and gap or 0
		row.height = 0
		for _, entry in ipairs(row.items) do
			row.height = math.max(row.height,
				entry[1].layout(entry[3], tokens))
		end
		total = total + row.height + row.topExtra
	end
	total = total + gap * math.max(0, #rows - 1)
	-- Stretch-to-fill com teto por linha
	local extra = (viewportH or 0) - tokens.pad * 2 - total
	if extra >= 8 then
		local candidates = {}
		for _, row in ipairs(rows) do
			if row.stretch then
				candidates[#candidates + 1] = row
			end
		end
		if #candidates > 0 then
			local add = math.min(extra / #candidates,
				tokens.stretchCap or 0)
			for _, row in ipairs(candidates) do
				row.height = row.height + add
			end
		end
	end
	-- Passe 2: altura forçada + holders reutilizados (pool)
	for index, row in ipairs(rows) do
		local holder = tab.Rows[index]
		if not holder then
			holder = create("Frame", {
				Name = "Row" .. index,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 3,
			}, tab.List)
			tab.Rows[index] = holder
		end
		holder.Visible = true
		holder.LayoutOrder = index
		holder.Size = UDim2.fromOffset(gridW, row.height + row.topExtra)
		for col, entry in ipairs(row.items) do
			local item, x, w = entry[1], entry[2], entry[3]
			item.layout(w, tokens, row.height)
			item.card.Parent = holder
			item.card.LayoutOrder = col
			item.card.Position = UDim2.fromOffset(x, row.topExtra)
			item.card.Size = UDim2.fromOffset(w, row.height)
		end
	end
	for index = #rows + 1, #tab.Rows do
		tab.Rows[index].Visible = false
		tab.Rows[index].Size = UDim2.fromOffset(gridW, 0)
	end
end

local function applyChrome()
	titleBar.Size = UDim2.new(1, 0, 0, tokens.titleBarH)
	windowCorner.CornerRadius = UDim.new(0, tokens.radius + 4)
	local logoSize = tokens.logo
	logo.Position = UDim2.fromOffset(12,
		math.floor((tokens.titleBarH - logoSize) / 2))
	logo.Size = UDim2.fromOffset(logoSize, logoSize)
	if logoIconSize ~= logoSize then
		logoIconSize = logoSize
		buildIcon(logoIconHolder, "logoB", logoSize)(THEME.TextDark, true)
	end
	logoCorner.CornerRadius = UDim.new(0, math.floor(logoSize * 0.3))
	local textX = 12 + logoSize + 8
	local buttonsW = 3 * (tokens.winBtn + 6) + 10
	titleLabel.Position = UDim2.fromOffset(textX,
		math.floor(tokens.titleBarH * 0.12))
	titleLabel.Size = UDim2.new(1, -(textX + buttonsW), 0,
		math.ceil(tokens.titleFont * 1.25))
	titleLabel.TextSize = tokens.titleFont
	versionLabel.Position = UDim2.fromOffset(textX,
		math.floor(tokens.titleBarH * 0.12)
			+ math.ceil(tokens.titleFont * 1.25))
	versionLabel.Size = UDim2.new(1, -(textX + buttonsW), 0,
		math.ceil(tokens.versionFont * 1.3))
	versionLabel.TextSize = tokens.versionFont
	local iconSize = math.clamp(tokens.winBtn - 16, 14, 22)
	for _, entry in ipairs(windowButtons) do
		entry.button.AnchorPoint = Vector2.new(1, 0.5)
		entry.button.Position = UDim2.new(1,
			-8 - entry.order * (tokens.winBtn + 6), 0.5, 0)
		entry.button.Size = UDim2.fromOffset(tokens.winBtn, tokens.winBtn)
		entry.corner.CornerRadius = UDim.new(0,
			math.floor(tokens.winBtn * 0.25))
		if entry.iconSize ~= iconSize then
			entry.rebuild(iconSize)
		end
	end
	dragArea.Size = UDim2.new(1, -(buttonsW + 8), 1, 0)
	divider.Position = UDim2.new(0, 12, 0, tokens.titleBarH)
	body.Position = UDim2.fromOffset(0, tokens.titleBarH + 1)
	body.Size = UDim2.new(1, 0, 1, -(tokens.titleBarH + 1))
	resizeEdgeRight.Position = UDim2.new(1, 0, 0, tokens.titleBarH)
	resizeEdgeRight.Size = UDim2.new(0, 8, 1, -tokens.titleBarH - 40)
	sizeIndicator.TextSize = tokens.versionFont + 1
end

local function applySidebarAndTabs()
	sidebar.Size = UDim2.new(0, tokens.sidebarW, 1, 0)
	pagesHolder.Position = UDim2.fromOffset(tokens.sidebarW, 0)
	pagesHolder.Size = UDim2.new(1, -tokens.sidebarW, 1, 0)
	sidebarPadding.PaddingTop = UDim.new(0, tokens.sidebarPad)
	sidebarPadding.PaddingBottom = UDim.new(0, tokens.sidebarPad)
	sidebarPadding.PaddingLeft = UDim.new(0, tokens.sidebarPad)
	sidebarPadding.PaddingRight = UDim.new(0, tokens.sidebarPad + 6)
	sidebarLayout.Padding = UDim.new(0, tokens.tabGap)
	local wideHigh = tokens.mode == "wideHigh"
	sidebarCard.Visible = wideHigh
	sidebarFooter.Visible = not wideHigh
	sidebarFooter.Position = UDim2.new(0, tokens.sidebarPad + 2, 1, -8)
	sidebarFooter.TextSize = tokens.versionFont
	sidebarList.Size = UDim2.new(1, 0, 1, wideHigh and -104 or -34)
	for _, tab in ipairs(tabs) do
		tab.Button.Size = UDim2.new(1, 0, 0, tokens.tabH)
		if tab.ButtonCorner then
			tab.ButtonCorner.CornerRadius = UDim.new(0,
				math.max(7, tokens.radius - 2))
		end
		local iconX = math.max(8, tokens.sidebarPad)
		tab.IconHolder.Position = UDim2.new(0, iconX, 0.5, 0)
		if tab.IconSize ~= tokens.tabIcon then
			tab.IconSize = tokens.tabIcon
			tab.IconHolder.Size = UDim2.fromOffset(
				tokens.tabIcon, tokens.tabIcon)
			tab.SetIconColor = buildIcon(tab.IconHolder,
				tab.Icon, tokens.tabIcon)
			tab.SetIconColor(tab.IsActive and THEME.TextDark
				or THEME.TextMuted, true)
		end
		local labelX = iconX + tokens.tabIcon + 8
		tab.Label.Position = UDim2.new(0, labelX, 0.5, 0)
		tab.Label.Size = UDim2.new(1, -(labelX + 8), 0,
			math.ceil(tokens.tabFont * 1.5))
		tab.Label.TextSize = tokens.tabFont
		if tab.LabelConstraint then
			tab.LabelConstraint.MaxTextSize = tokens.tabFont
			tab.LabelConstraint.MinTextSize = 9
		end
		tab.Indicator.Position = UDim2.new(0,
			-(tokens.sidebarPad + 3), 0.5, 0)
		tab.Indicator.Size = UDim2.fromOffset(3,
			tab.IsActive and math.floor(tokens.tabH * 0.45) or 0)
	end
	sidebarList.CanvasSize = UDim2.fromOffset(0,
		#tabs * (tokens.tabH + tokens.tabGap) + tokens.sidebarPad * 2)
	local maxCanvasY = math.max(0,
		sidebarList.CanvasSize.Y.Offset - sidebarList.AbsoluteSize.Y)
	if sidebarList.CanvasPosition.Y > maxCanvasY then
		sidebarList.CanvasPosition = Vector2.new(0, maxCanvasY)
	end
end

local lastResponsiveKey = nil
local lastGridW = nil
applyResponsive = function(w, h, force)
	if state.closed or not w or w < 10 or not h or h < 10 then
		return
	end
	local nextTokens = tokensFor(w, h)
	local pagesW = w - nextTokens.sidebarW
	-- -8: calha externa p/ scrollbar não ficar sob a alça de
	-- resize da borda direita.
	local gridW = math.max(80, math.min(
		pagesW - nextTokens.pad - nextTokens.padR - 8,
		nextTokens.gridCap))
	local key = string.format("%s|%.2f|%d|%d|%d|%.2f",
		nextTokens.mode, nextTokens.s, nextTokens.sidebarW,
		math.floor(gridW / 4), math.floor(h / 8), uiScale)
	if not force and key == lastResponsiveKey then
		return -- quantizado: resize manual não refaz layout por px
	end
	lastResponsiveKey = key
	lastGridW = gridW
	tokens = nextTokens
	applyChrome()
	applySidebarAndTabs()
	local listW = gridW + tokens.pad + tokens.padR
	for _, tab in ipairs(tabs) do
		-- Lista sempre centrada na área de páginas: gutter simétrico
		-- dos dois lados, nunca encostada à esquerda (B1).
		tab.List.AnchorPoint = Vector2.new(0.5, 0)
		tab.List.Position = UDim2.new(0.5, -4, 0, 0)
		tab.List.Size = UDim2.new(0, listW, 1, 0)
		if tab.Padding then
			tab.Padding.PaddingTop = UDim.new(0, tokens.pad)
			tab.Padding.PaddingBottom = UDim.new(0, tokens.pad)
			tab.Padding.PaddingLeft = UDim.new(0, tokens.pad)
			tab.Padding.PaddingRight = UDim.new(0, tokens.padR)
		end
		if tab.ListLayout then
			tab.ListLayout.Padding = UDim.new(0, tokens.gap)
		end
		layoutTabItems(tab, gridW, h - tokens.titleBarH - 1)
		if tab.UpdateCanvas then
			tab.UpdateCanvas()
		end
	end
	watermark.Visible = tokens.wide
	if tokens.wide then
		local wmSize = math.floor(40 * tokens.s)
		watermark.Size = UDim2.fromOffset(
			math.floor(140 * tokens.s), math.floor(48 * tokens.s))
		watermark.TextSize = wmSize
		-- Longe dos dots de resize (canto inferior direito).
		watermark.Position = UDim2.new(1, -(tokens.padR + 26), 1, -6)
	end
	if layoutToasts then
		layoutToasts()
	end
end

-- Compat: selectTab/opening chamam layoutPages/layoutBody.
layoutPages = function(force)
	local size = rootSize()
	applyResponsive(size.X,
		state.minimized and state.restoredHeight or size.Y, force)
end
local function layoutBody(force)
	layoutPages(force)
end
-- Sinal de tamanho: durante tween/arrasto NÃO faz layout (A12/B9);
-- o fim do tween (endAnim) e o fim do gesto aplicam o final.
connect(root:GetPropertyChangedSignal("AbsoluteSize"), function()
	if state.animating or inputOwner then
		return
	end
	layoutBody(false)
end)

local function updateSidebarCanvas()
	sidebarList.CanvasSize = UDim2.fromOffset(0,
		#tabs * (tokens.tabH + tokens.tabGap) + tokens.sidebarPad * 2)
end
connect(sidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"),
	function()
		local contentY = sidebarLayout.AbsoluteContentSize.Y
		if contentY and contentY > 0 then
			sidebarList.CanvasSize = UDim2.fromOffset(0,
				contentY + tokens.sidebarPad * 2)
		end
	end)

function Bot.CreateTab(a, b, c)
	-- Aceita CreateTab("Nome"), CreateTab("Nome", "home"),
	-- Bot.CreateTab("Nome", "grid") e CreateTab({ Name=, Icon= }).
	local name, iconKind
	if a == Bot then
		name, iconKind = b, c
	else
		name, iconKind = a, b
	end
	if type(name) == "table" then
		iconKind = name.Icon or name.icon or iconKind
		name = name.Name or name.name
	end
	if state.closed then
		return nil
	end
	name = tostring(name or "Aba")
	iconKind = type(iconKind) == "string" and iconKind or "generic"
	local order = #tabs + 1

	-- Botão da aba: ícone desenhado (Frames) + nome ao lado. O texto
	-- do botão fica vazio; quem mostra o nome é o TabLabel, para o
	-- ícone não deslocar o texto nem depender de glifo de fonte.
	local button = create("TextButton", {
		Name = name .. "Tab",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, tokens.tabH),
		BackgroundColor3 = THEME.Surface,
		BackgroundTransparency = 0.45,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 3,
	}, sidebarList)
	local buttonCorner = corner(button, math.max(7, tokens.radius - 2))
	stroke(button, 0.9)

	local iconHolder = create("Frame", {
		Name = "TabIcon",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(tokens.tabIcon, tokens.tabIcon),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	}, button)
	local setIconColor = buildIcon(iconHolder, iconKind, tokens.tabIcon)
	setIconColor(THEME.TextMuted, true)

	local label = create("TextLabel", {
		Name = "TabLabel",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 36, 0.5, 0),
		Size = UDim2.new(1, -44, 0, 20),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = THEME.TextMuted,
		Font = Enum.Font.GothamBold,
		TextSize = tokens.tabFont,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Active = false,
		ZIndex = 4,
	}, button)
	-- Tamanho adaptativo com piso/teto: "Configurações" encolhe em
	-- sidebar estreita em vez de cortar, e não estoura maximizado.
	local labelConstraint = nil
	pcall(function()
		labelConstraint = create("UITextSizeConstraint", {
			MinTextSize = 9,
			MaxTextSize = tokens.tabFont,
		}, label)
	end)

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
	corner(indicator, 1.5)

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
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = THEME.SurfaceActive,
		ScrollBarImageTransparency = 0.35,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = true,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		VerticalScrollBarInset = Enum.ScrollBarInset.Always,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		-- A lista sinka o gesto (cards passivos dentro dela):
		-- pan nativo + câmera/thumbstick parados, sem CAS sink
		-- de scroll (sink de Touch mataria o pan/botões).
		Active = true,
		ZIndex = 2,
	}, page)
	local listPadding = padding(list, tokens.pad)
	listPadding.PaddingRight = UDim.new(0, tokens.padR)
	local layout = create("UIListLayout", {
		Padding = UDim.new(0, tokens.gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)
	-- Canvas manual (+24 de respiro inferior); AutomaticCanvasSize.Y
	-- fica como rede de segurança (AbsoluteCanvasSize = maior dos dois).
	local function updateCanvas()
		local contentY = layout.AbsoluteContentSize.Y
		local canvasY = contentY + tokens.pad * 2
		list.CanvasSize = UDim2.fromOffset(0, canvasY)
		-- Clamp (B11): maximizar rolado até o fim não abre com
		-- vazio; scrollbar some quando o conteúdo cabe.
		local viewportY = list.AbsoluteSize.Y
		local maxY = math.max(0, canvasY - viewportY)
		if list.CanvasPosition.Y > maxY then
			list.CanvasPosition = Vector2.new(0, maxY)
		end
		list.ScrollBarImageTransparency =
			(viewportY > 0 and canvasY <= viewportY + 1) and 1 or 0.35
	end
	connect(layout:GetPropertyChangedSignal("AbsoluteContentSize"), updateCanvas)
	updateCanvas()

	local tab = {
		Name = name,
		Icon = iconKind,
		Button = button,
		ButtonCorner = buttonCorner,
		Label = label,
		LabelConstraint = labelConstraint,
		IconHolder = iconHolder,
		IconSize = tokens.tabIcon,
		SetIconColor = setIconColor,
		Indicator = indicator,
		Page = page,
		List = list,
		Padding = listPadding,
		ListLayout = layout,
		UpdateCanvas = updateCanvas,
		Items = {},
		Rows = {},
		NextOrder = 0,
		IsActive = false,
	}
	tab.LayoutItems = function()
		local gridW = lastGridW or math.max(80,
			list.AbsoluteSize.X - tokens.pad - tokens.padR)
		layoutTabItems(tab, gridW, list.AbsoluteSize.Y)
		updateCanvas()
	end

	function tab.AddLabel(a2, b2)
		local text = a2 == tab and b2 or a2
		if state.closed then
			return nil
		end
		tab.NextOrder = tab.NextOrder + 1
		local holder = create("Frame", {
			Name = "Label" .. tab.NextOrder,
			LayoutOrder = tab.NextOrder,
			Size = UDim2.new(1, 0, 0, tokens.sectionH),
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
		corner(bar, 1.5)
		local labelText = create("TextLabel", {
			Name = "SectionLabel",
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -10, 1, 0),
			BackgroundTransparency = 1,
			Text = tostring(text or ""),
			TextColor3 = THEME.TextMuted,
			Font = Enum.Font.GothamBold,
			TextSize = tokens.sectionFont,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			Active = false,
			ZIndex = 3,
		}, holder)
		registerItem(tab, "label", holder, function(cardW, tk)
			local lines = linesFor(text, cardW - 10, tk.sectionFont)
			local height = tk.sectionH
				+ (lines - 1) * math.ceil(tk.sectionFont * 1.4)
			bar.Size = UDim2.fromOffset(3,
				math.floor(height * 0.62))
			labelText.TextSize = tk.sectionFont
			labelText.Size = UDim2.new(1, -10, 0, height)
			return height
		end)
		return holder
	end

	-- Aviso/informação (v0.8.0): card passivo título+descrição.
	-- AddNote("Título", "Descrição") = linha inteira com barra de
	-- destaque; { Pack = true } = empacota em 2 colunas (info);
	-- título nil = só texto muted sem card (notetext).
	function tab.AddNote(a2, b2, c2, d2)
		local title, description, opts
		if a2 == tab then
			title, description, opts = b2, c2, d2
		else
			title, description, opts = a2, b2, c2
		end
		if state.closed then
			return nil
		end
		local pack = type(opts) == "table"
			and (opts.Pack == true or opts.pack == true)
		local kind = title == nil and "notetext"
			or pack and "info" or "note"
		local card, cardCorner
		if kind == "notetext" then
			tab.NextOrder = tab.NextOrder + 1
			card = create("Frame", {
				Name = "NoteText" .. tab.NextOrder,
				LayoutOrder = tab.NextOrder,
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 3,
			}, list)
		else
			card, cardCorner = newCard(tab, 56)
		end
		local bar = nil
		if kind == "note" then
			bar = create("Frame", {
				Name = "NoteBar",
				Position = UDim2.fromOffset(8, 10),
				Size = UDim2.fromOffset(3, 36),
				BackgroundColor3 = THEME.SurfaceActive,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 4,
			}, card)
			corner(bar, 1.5)
		end
		local titleLabel = nil
		if title ~= nil then
			titleLabel = create("TextLabel", {
				Name = "NoteTitle",
				BackgroundTransparency = 1,
				Text = tostring(title),
				TextColor3 = THEME.Text,
				Font = Enum.Font.GothamBold,
				TextSize = tokens.compFont,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Active = false,
				ZIndex = 4,
			}, card)
		end
		local descLabel = create("TextLabel", {
			Name = "NoteDescription",
			BackgroundTransparency = 1,
			Text = tostring(description or ""),
			TextColor3 = THEME.TextMuted,
			Font = Enum.Font.Gotham,
			TextSize = tokens.compFont - 2,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Active = false,
			ZIndex = 4,
		}, card)
		registerItem(tab, kind, card, function(cardW, tk, rowH)
			local noteFont = tk.compFont - 2
			local textX = kind == "note" and (tk.pad + 6)
				or kind == "info" and tk.pad or 2
			local usable = cardW - textX - tk.pad
			if kind == "notetext" then
				local lines = linesFor(description, cardW - 4, noteFont)
				local height = lines * math.ceil(noteFont * 1.35) + 4
				descLabel.Position = UDim2.fromOffset(2,
					rowH and (rowH - height) / 2 + 2 or 2)
				descLabel.Size = UDim2.new(1, -4, 0,
					lines * math.ceil(noteFont * 1.35))
				descLabel.TextSize = noteFont
				return height
			end
			local titleLines = linesFor(title, usable, tk.compFont)
			local titleH = titleLines * math.ceil(tk.compFont * 1.25)
			local descLines = linesFor(description, usable, noteFont)
			local descH = descLines * math.ceil(noteFont * 1.35)
			local padY = math.max(8, tk.pad - 2)
			local height = padY * 2 + titleH + 3 + descH
			local offsetY = rowH and (rowH - height) / 2 or 0
			if cardCorner then
				cardCorner.CornerRadius = UDim.new(0, tk.radius)
			end
			if bar then
				bar.Position = UDim2.fromOffset(8, padY + offsetY)
				bar.Size = UDim2.fromOffset(3,
					(rowH or height) - padY * 2)
			end
			titleLabel.Position = UDim2.fromOffset(textX,
				padY + offsetY)
			titleLabel.Size = UDim2.new(1, -(textX + tk.pad), 0, titleH)
			titleLabel.TextSize = tk.compFont
			descLabel.Position = UDim2.fromOffset(textX,
				padY + offsetY + titleH + 3)
			descLabel.Size = UDim2.new(1, -(textX + tk.pad), 0, descH)
			descLabel.TextSize = noteFont
			return height
		end)
		return card
	end

	function tab.AddButton(a2, b2, c2)
		local text, callback
		if a2 == tab then
			text, callback = b2, c2
		else
			text, callback = a2, b2
		end
		if state.closed then
			return nil
		end
		local card, cardCorner = newCard(tab, tokens.compH)
		local label = cardLabel(card, text, -96)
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
			Active = true,
			ZIndex = 4,
		}, card)
		local btnCorner = corner(btn, 8)
		stroke(btn, 0.82)
		addButtonEffects(btn, {
			normal = THEME.SurfaceHover,
			hover = THEME.SurfaceActive,
			normalText = THEME.Text,
			hoverText = THEME.TextDark,
		})
		connectTap(btn, function()
			if callback and not state.closed then
				task.spawn(callback)
			end
		end)
		registerItem(tab, "button", card, function(cardW, tk, rowH)
			local btnW = math.floor(80 * tk.s * tk.uiScale)
			local btnH = tk.compH - 10
			local lines = linesFor(text,
				cardW - btnW - 32, tk.compFont)
			local height = tk.compH
				+ (lines - 1) * math.ceil(tk.compFont * 1.3)
			cardCorner.CornerRadius = UDim.new(0, tk.radius)
			label.Position = UDim2.fromOffset(tk.pad, 0)
			label.Size = UDim2.new(1, -(btnW + tk.pad + 16), 0,
				rowH or height)
			label.TextSize = tk.compFont
			btn.Position = UDim2.new(1, -8, 0.5, 0)
			btn.Size = UDim2.fromOffset(btnW, btnH)
			btn.TextSize = tk.compFont - 1
			btnCorner.CornerRadius = UDim.new(0,
				math.max(6, tk.radius - 2))
			return height
		end)
		return btn
	end

	function tab.AddToggle(a2, b2, c2, d2)
		local text, default, callback
		if a2 == tab then
			text, default, callback = b2, c2, d2
		else
			text, default, callback = a2, b2, c2
		end
		if state.closed then
			return nil
		end
		local card, cardCorner = newCard(tab, tokens.compH)
		local label = cardLabel(card, text, -76)
		local stateOn = default == true

		local track = create("TextButton", {
			Name = "ToggleTrack",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(48, 28),
			BackgroundColor3 = stateOn and THEME.SurfaceActive or THEME.Track,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 4,
		}, card)
		local trackCorner = corner(track, 12)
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
		local knobCorner = corner(knob, 10)
		local knobTravel = 20 -- recalculado no layout
		local knobOff = 14

		local function render()
			tween(track, 0.25, {
				BackgroundColor3 = stateOn and THEME.SurfaceActive or THEME.Track,
			})
			tween(knob, 0.25, {
				Position = UDim2.new(0,
					stateOn and (knobOff + knobTravel) or knobOff, 0.5, 0),
				BackgroundColor3 = stateOn and THEME.TextDark or THEME.Text,
			}, Enum.EasingStyle.Quint)
		end

		connectTap(track, function()
			if state.closed then
				return
			end
			stateOn = not stateOn
			render()
			if callback then
				task.spawn(callback, stateOn)
			end
		end)

		registerItem(tab, "toggle", card, function(cardW, tk, rowH)
			local lines = linesFor(text,
				cardW - tk.switchW - 36, tk.compFont)
			local height = tk.compH
				+ (lines - 1) * math.ceil(tk.compFont * 1.3)
			cardCorner.CornerRadius = UDim.new(0, tk.radius)
			label.Position = UDim2.fromOffset(tk.pad, 0)
			label.Size = UDim2.new(1,
				-(tk.switchW + tk.pad + 14), 0, rowH or height)
			label.TextSize = tk.compFont
			track.Size = UDim2.fromOffset(tk.switchW, tk.switchH)
			trackCorner.CornerRadius = UDim.new(0, tk.switchH / 2)
			local knobSize = tk.switchH - 8
			knob.Size = UDim2.fromOffset(knobSize, knobSize)
			knobCorner.CornerRadius = UDim.new(0, knobSize / 2)
			knobTravel = tk.switchW - knobSize - 8
			knobOff = math.floor(knobSize / 2) + 4
			knob.Position = UDim2.new(0,
				stateOn and (knobOff + knobTravel) or knobOff, 0.5, 0)
			return height
		end)

		local obj = {}
		function obj.Get()
			return stateOn
		end
		function obj.Set(x, y, z)
			local value, fireCallback
			if x == obj then
				value, fireCallback = y, z
			else
				value, fireCallback = x, y
			end
			if state.closed or value == nil then
				return
			end
			stateOn = value == true
			render()
			if fireCallback and callback then
				task.spawn(callback, stateOn)
			end
		end
		return obj
	end

	function tab.AddSlider(...)
		local args = { ... }
		if args[1] == tab then
			table.remove(args, 1)
		end
		local text, minValue, maxValue, default, callback, opts =
			args[1], args[2], args[3], args[4], args[5], args[6]
		if state.closed then
			return nil
		end

		-- Validação: entrada inválida vira padrão seguro, nunca quebra.
		local function validNumber(v, fallback)
			if type(v) ~= "number" or v ~= v
				or v == math.huge or v == -math.huge then
				return fallback
			end
			return v
		end
		minValue = validNumber(minValue, 0)
		maxValue = validNumber(maxValue, 100)
		if maxValue < minValue then
			minValue, maxValue = maxValue, minValue
		end
		if maxValue == minValue then
			maxValue = minValue + 1
		end
		local step = 1
		local decimals = nil
		local formatFn = nil
		if type(opts) == "number" then
			step = opts
		elseif type(opts) == "table" then
			step = opts.Step or opts.step or step
			decimals = opts.Decimals or opts.decimals
			formatFn = opts.Format or opts.format
		end
		step = validNumber(step, 1)
		if step <= 0 then
			step = 1
		end
		if decimals == nil then
			if step >= 1 then
				decimals = 0
			else
				decimals = math.max(0, math.min(6,
					math.ceil(-math.log(step) / math.log(10))))
			end
		end
		decimals = math.clamp(math.floor(validNumber(decimals, 0)), 0, 6)

		local range = maxValue - minValue
		local function snap(v)
			v = validNumber(v, minValue)
			v = math.clamp(v, minValue, maxValue)
			v = minValue + math.floor((v - minValue) / step + 0.5) * step
			return math.clamp(v, minValue, maxValue)
		end
		local function formatValue(v)
			if type(formatFn) == "function" then
				local ok, result = pcall(formatFn, v)
				if ok and result ~= nil then
					return tostring(result)
				end
			end
			if decimals > 0 then
				return string.format("%." .. decimals .. "f", v)
			end
			return tostring(math.floor(v + 0.5))
		end

		local value = snap(default == nil and minValue or default)

		local card, cardCorner = newCard(tab, tokens.sliderH)
		local label = cardLabel(card, text, -70, 30)
		label.TextYAlignment = Enum.TextYAlignment.Center

		local valueLabel = create("TextLabel", {
			Name = "SliderValue",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 0),
			Size = UDim2.fromOffset(64, 30),
			BackgroundTransparency = 1,
			Text = formatValue(value),
			TextColor3 = THEME.Text,
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			Active = false,
			ZIndex = 4,
		}, card)

		-- Área de clique alta; a trilha visual fica no centro dela
		local hit = create("TextButton", {
			Name = "SliderHit",
			Position = UDim2.new(0, 12, 0, 27),
			Size = UDim2.new(1, -24, 0, 28),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 4,
		}, card)

		local track = create("Frame", {
			Name = "SliderTrack",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = THEME.Track,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, hit)
		local trackCorner = corner(track, 3)

		local fill = create("Frame", {
			Size = UDim2.fromScale((value - minValue) / range, 1),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 5,
		}, track)
		local fillCorner = corner(fill, 3)

		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale((value - minValue) / range, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 6,
		}, track)
		local knobCorner = corner(knob, 7)
		stroke(knob, 0.55, THEME.TextDark)
		local knobBase = 14

		local function render()
			local scale = (value - minValue) / range
			fill.Size = UDim2.fromScale(scale, 1)
			knob.Position = UDim2.fromScale(scale, 0.5)
			valueLabel.Text = formatValue(value)
		end

		local function applyValue(newValue, fireCallback)
			newValue = snap(newValue)
			if newValue == value then
				render()
				return
			end
			value = newValue
			render()
			if fireCallback and callback then
				task.spawn(callback, value)
			end
		end

		local function setFromX(x)
			if track.AbsoluteSize.X <= 0 then
				return
			end
			local alpha = math.clamp(
				(x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
			applyValue(minValue + range * alpha, true)
		end

		-- Trava de direção (v0.6.0, scroll): não captura nem sinka no
		-- InputBegan. Após 8px decide: horizontal = slider (sink +
		-- setFromX); vertical = rolagem manual da lista via
		-- CanvasPosition, sem mudar o valor (sem momentum nesse
		-- caminho). Toque sem arrasto aplica no release. Dono único:
		-- segundo dedo ignorado, foco perdido encerra sem aplicar.
		local sliderOwner = nil
		local sliderController = {}
		local sliderMode = nil -- nil | "slider" | "scroll"
		local sliderStartPos = nil
		local sliderStartCanvasY = 0
		local sliderSinkOn = false
		local function endSlider(applyTap, endPos)
			if not sliderOwner then
				return
			end
			local mode = sliderMode
			sliderOwner = nil
			sliderMode = nil
			sliderStartPos = nil
			if inputOwner == sliderController then
				inputOwner = nil
			end
			dragEnders[endSlider] = nil
			if sliderSinkOn then
				sliderSinkOn = false
				sinkGameInput(false)
			end
			tween(knob, 0.15, { Size = UDim2.fromOffset(knobBase, knobBase) })
			if applyTap and mode == nil and endPos then
				setFromX(endPos.X)
			end
		end
		local function captureSlider()
			sliderMode = "slider"
			sliderSinkOn = true
			sinkGameInput(true)
			tween(knob, 0.15, { Size = UDim2.fromOffset(knobBase + 4, knobBase + 4) },
				Enum.EasingStyle.Quint)
		end

		connect(hit.InputBegan, function(input)
			if state.closed or sliderOwner or inputOwner then
				return
			end
			if isDragInput(input) then
				sliderOwner = input
				inputOwner = sliderController
				dragEnders[endSlider] = true
				sliderMode = nil
				sliderStartPos = input.Position
				pcall(function()
					sliderStartCanvasY = tab.List.CanvasPosition.Y
				end)
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if not sliderOwner or not ownerMoved(sliderOwner, input) then
				return
			end
			if sliderMode == "slider" then
				setFromX(input.Position.X)
			elseif sliderMode == "scroll" then
				local maxY = math.max(0,
					tab.List.CanvasSize.Y.Offset
						- tab.List.AbsoluteSize.Y)
				local targetY = math.clamp(
					sliderStartCanvasY
						+ (sliderStartPos.Y - input.Position.Y),
					0, maxY)
				tab.List.CanvasPosition = Vector2.new(0, targetY)
			elseif sliderStartPos then
				local dx = input.Position.X - sliderStartPos.X
				local dy = input.Position.Y - sliderStartPos.Y
				if math.sqrt(dx * dx + dy * dy) > 8 then
					if math.abs(dx) >= math.abs(dy) then
						captureSlider()
						setFromX(input.Position.X)
					else
						sliderMode = "scroll"
					end
				end
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if sliderOwner and ownerEnded(sliderOwner, input) then
				endSlider(true, input.Position)
			end
		end)
		connect(hit.MouseEnter, function()
			if not sliderOwner then
				tween(knob, 0.15, { Size = UDim2.fromOffset(knobBase + 2, knobBase + 2) })
			end
		end)
		local function resetKnob()
			if not sliderOwner then
				tween(knob, 0.15, { Size = UDim2.fromOffset(knobBase, knobBase) })
			end
		end
		connect(hit.MouseLeave, resetKnob)
		registerHoverReset(resetKnob)

		registerItem(tab, "slider", card, function(cardW, tk, rowH)
			local lines = linesFor(text, cardW - 100, tk.compFont)
			local extra = (lines - 1) * math.ceil(tk.compFont * 1.3)
			local height = tk.sliderH + extra
			local offsetY = rowH and (rowH - height) / 2 or 0
			cardCorner.CornerRadius = UDim.new(0, tk.radius)
			label.Position = UDim2.fromOffset(tk.pad, offsetY)
			label.Size = UDim2.new(1, -(64 + tk.pad + 12), 0, 30 + extra)
			label.TextSize = tk.compFont
			valueLabel.Position = UDim2.new(1, -tk.pad, 0, offsetY)
			valueLabel.Size = UDim2.fromOffset(64, 30 + extra)
			valueLabel.TextSize = tk.compFont
			hit.Position = UDim2.new(0, tk.pad, 0, 27 + extra + offsetY)
			hit.Size = UDim2.new(1, -tk.pad * 2, 0, 28)
			local trackH = math.max(5, math.floor(6 * tk.s))
			track.Size = UDim2.new(1, 0, 0, trackH)
			trackCorner.CornerRadius = UDim.new(0, trackH / 2)
			fillCorner.CornerRadius = UDim.new(0, trackH / 2)
			knobBase = math.floor(14 * tk.s * tk.uiScale)
			knob.Size = UDim2.fromOffset(knobBase, knobBase)
			knobCorner.CornerRadius = UDim.new(0, knobBase / 2)
			return height
		end)

		local obj = {}
		function obj.Get()
			return value
		end
		function obj.Set(x, y, z)
			local newValue, fireCallback
			if x == obj then
				newValue, fireCallback = y, z
			else
				newValue, fireCallback = x, y
			end
			if state.closed or newValue == nil
				or type(newValue) ~= "number" then
				return
			end
			applyValue(newValue, fireCallback)
		end
		return obj
	end

	connectTap(button, function()
		selectTab(tab)
	end)
	connect(button.MouseEnter, function()
		if not tab.IsActive then
			tween(button, 0.18, { BackgroundTransparency = 0.15 })
			tween(label, 0.18, { TextColor3 = THEME.Text })
			setIconColor(THEME.Text)
		end
	end)
	local function resetTabButton()
		if not tab.IsActive then
			tween(button, 0.18, { BackgroundTransparency = 0.45 })
			tween(label, 0.18, { TextColor3 = THEME.TextMuted })
			setIconColor(THEME.TextMuted)
		end
	end
	connect(button.MouseLeave, resetTabButton)
	registerHoverReset(resetTabButton)
	addPressScale(button)

	table.insert(tabs, tab)
	updateSidebarCanvas()
	-- Aba nova já nasce no tamanho certo mesmo sem ser a ativa.
	layoutPages(true)
	return tab
end

function Bot.Notify(a, b, c)
	local title, message
	if a == Bot then
		title, message = b, c
	else
		title, message = a, b
	end
	notify(title, message)
end

function Bot.Toggle()
	if not state.closed then
		task.spawn(setVisible, not state.visible)
	end
end

function Bot.Close()
	if not state.closed then
		task.spawn(close)
	end
end

----------------------------------------------------------------------
-- Dashboard da aba Início (avatar, mapa, FPS, ping, executor...)
----------------------------------------------------------------------

-- Tudo aqui é defensivo: serviço que falha vira fallback honesto
-- ("—", "Desconhecido"), nunca erro que derruba a UI. Atualizações
-- ao vivo só com a aba Início visível e a janela aberta: fora disso
-- o RenderStepped desconecta e o tick para (sem custo escondido).
local function buildDashboard(homeTab)
	local function safe(fn, fallback)
		local ok, value = pcall(fn)
		if ok and value ~= nil then
			return value
		end
		return fallback
	end
	local function dashText(parent, name, pos, size, text, textSize, font, color, align)
		return create("TextLabel", {
			Name = name,
			Position = pos,
			Size = size,
			BackgroundTransparency = 1,
			Text = text,
			TextColor3 = color or THEME.Text,
			Font = font or Enum.Font.GothamMedium,
			TextSize = textSize or 13,
			TextXAlignment = align or Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Active = false,
			ZIndex = 4,
		}, parent)
	end
	local function dashHolder(height)
		homeTab.NextOrder = homeTab.NextOrder + 1
		return create("Frame", {
			Name = "DashHolder" .. homeTab.NextOrder,
			LayoutOrder = homeTab.NextOrder,
			Size = UDim2.new(1, 0, 0, height),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 3,
		}, homeTab.List)
	end
	local cardCorners = {}
	local function dashCard(parent, pos, size)
		local card = create("Frame", {
			Position = pos,
			Size = size,
			BackgroundColor3 = THEME.Surface,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			-- Passivo: dashboard é quase só cards; Active aqui
			-- sinkava o gesto de rolagem (causa do scroll ruim).
			Active = false,
			ZIndex = 3,
		}, parent)
		cardCorners[card] = corner(card, tokens.radius)
		stroke(card, 0.88)
		return card
	end
	local function infoRow(card, y, labelText, valueName, initial)
		local nameLabel = dashText(card, "RowLabel",
			UDim2.fromOffset(14, y), UDim2.new(0.40, -14, 0, 20),
			labelText, 12, Enum.Font.GothamMedium, THEME.TextMuted)
		local valueLabel = dashText(card, valueName,
			UDim2.new(0.40, 0, 0, y), UDim2.new(0.60, -14, 0, 20),
			initial, 12, Enum.Font.GothamBold, THEME.Text,
			Enum.TextXAlignment.Right)
		return valueLabel, nameLabel
	end
	local function cardHeader(card, iconKind, title)
		local holder = create("Frame", {
			Name = "CardIcon",
			Position = UDim2.fromOffset(12, 9),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, card)
		local header = { iconHolder = holder, iconSize = 18 }
		header.setIconColor = buildIcon(holder, iconKind, 18)
		header.setIconColor(THEME.TextMuted, true)
		header.title = dashText(card, "CardTitle",
			UDim2.fromOffset(38, 8), UDim2.new(1, -52, 0, 20),
			title, 11, Enum.Font.GothamBold, THEME.TextMuted)
		return header
	end

	-- Dados do jogador (lidos uma vez, com fallback)
	local displayName = safe(function()
		return tostring(player.DisplayName)
	end, "Jogador")
	if displayName == "" then
		displayName = "Jogador"
	end
	local nickname = safe(function()
		return tostring(player.Name)
	end, "desconhecido")
	local userId = safe(function()
		return tonumber(player.UserId)
	end, 0) or 0
	local placeId = safe(function()
		return tonumber(game.PlaceId)
	end, 0) or 0
	local gameId = safe(function()
		return tonumber(game.GameId)
	end, 0) or 0

	local headerHolder = homeTab:AddLabel("INÍCIO — VISÃO GERAL")

	-- Linhas da grade: estreito empilha (perfil, FPS|PING, mapa,
	-- sistema); amplo reflui 2 colunas (Perfil|Sistema e
	-- Mapa|FPS sobre PING). Cards são reparentados p/ a linha do
	-- modo atual pelo layout — nada estica com vazio ao maximizar.
	local rowA = dashHolder(88)
	local rowB = dashHolder(68)
	local rowC = dashHolder(246)
	local rowD = dashHolder(160)

	-- Perfil: avatar + apelido + nickname + UserId (+ sessão no amplo)
	local profile = dashCard(rowA, UDim2.fromOffset(0, 0),
		UDim2.new(1, 0, 1, 0))
	local avatarHolder = create("Frame", {
		Name = "AvatarHolder",
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(68, 68),
		BackgroundColor3 = THEME.Track,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 4,
	}, profile)
	local avatarCorner = corner(avatarHolder, 14)
	stroke(avatarHolder, 0.8)
	-- Placeholder elegante: inicial do apelido atrás da imagem;
	-- se o thumbnail não carregar, é ele que aparece.
	-- Inicial em UTF-8: sub(1,1) é byte e quebrava acento/emoji.
	local avatarInitial = "J"
	pcall(function()
		local secondByte = utf8.offset(displayName, 2)
		local first = secondByte
			and string.sub(displayName, 1, secondByte - 1)
			or displayName
		if first ~= "" then
			avatarInitial = string.upper(first)
		end
	end)
	local avatarInitialLabel = dashText(avatarHolder, "AvatarInitial",
		UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0), avatarInitial,
		30, Enum.Font.GothamBlack, THEME.TextMuted,
		Enum.TextXAlignment.Center)
	avatarInitialLabel.TextYAlignment = Enum.TextYAlignment.Center
	local avatarImage = create("ImageLabel", {
		Name = "AvatarImage",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = userId > 0 and string.format(
			"rbxthumb://type=AvatarHeadShot&id=%.0f&w=150&h=150", userId) or "",
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		ZIndex = 5,
	}, avatarHolder)
	local avatarImageCorner = corner(avatarImage, 14)
	local displayNameLabel = dashText(profile, "DisplayName",
		UDim2.fromOffset(94, 12), UDim2.new(1, -108, 0, 26),
		displayName, 18, Enum.Font.GothamBlack)
	local nicknameLabel = dashText(profile, "Nickname",
		UDim2.fromOffset(94, 40), UDim2.new(1, -108, 0, 18),
		"@" .. nickname, 13, Enum.Font.GothamMedium, THEME.TextMuted)
	local userIdLabel = dashText(profile, "UserIdValue",
		UDim2.fromOffset(94, 60), UDim2.new(1, -108, 0, 16),
		userId > 0 and string.format("UserId: %.0f", userId)
			or "UserId: —", 11, Enum.Font.Gotham, THEME.TextMuted)
	local profileSessionLabel = dashText(profile, "ProfileSessionLabel",
		UDim2.new(1, -104, 0, 14), UDim2.fromOffset(90, 14),
		"SESSÃO", 11, Enum.Font.GothamBold, THEME.TextMuted,
		Enum.TextXAlignment.Right)
	local profileSessionValue = dashText(profile, "ProfileSessionValue",
		UDim2.new(1, -104, 0, 30), UDim2.fromOffset(90, 28),
		"00:00", 20, Enum.Font.GothamBlack, THEME.Text,
		Enum.TextXAlignment.Right)
	profileSessionLabel.Visible = false
	profileSessionValue.Visible = false

	-- Sidebar Amplo-alto: mesmo avatar/nome no card de rodapé.
	sidebarCardName.Text = displayName
	sidebarCardNick.Text = "@" .. nickname
	if avatarImage.Image ~= "" then
		sidebarAvatarImage.Image = avatarImage.Image
	end

	-- FPS / PING: título, valor, subtítulo e barra (Amplo-alto)
	local function statCard(iconKind, title, valueName, subtitle)
		local card = dashCard(rowB, UDim2.fromOffset(0, 0),
			UDim2.new(0.5, -4, 1, 0))
		local holder = create("Frame", {
			Name = "StatIcon",
			Position = UDim2.fromOffset(12, 10),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, card)
		local stat = { card = card, iconHolder = holder,
			iconKind = iconKind, iconSize = 18 }
		stat.setIconColor = buildIcon(holder, iconKind, 18)
		stat.setIconColor(THEME.TextMuted, true)
		stat.title = dashText(card, "StatTitle",
			UDim2.fromOffset(38, 9), UDim2.new(1, -50, 0, 18),
			title, 11, Enum.Font.GothamBold, THEME.TextMuted)
		stat.value = dashText(card, valueName,
			UDim2.fromOffset(14, 30), UDim2.new(1, -28, 0, 30),
			"—", 22, Enum.Font.GothamBlack)
		stat.subtitle = dashText(card, "StatSubtitle",
			UDim2.new(1, -114, 0, 30), UDim2.fromOffset(100, 30),
			subtitle, 11, Enum.Font.Gotham, THEME.TextMuted,
			Enum.TextXAlignment.Right)
		stat.subtitle.Visible = false
		stat.barTrack = create("Frame", {
			Name = "StatBarTrack",
			Position = UDim2.new(0, 14, 1, -20),
			Size = UDim2.new(1, -28, 0, 6),
			BackgroundColor3 = THEME.Track,
			BorderSizePixel = 0,
			Active = false,
			Visible = false,
			ZIndex = 4,
		}, card)
		corner(stat.barTrack, 3)
		stat.barFill = create("Frame", {
			Name = "StatBarFill",
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 5,
		}, stat.barTrack)
		corner(stat.barFill, 3)
		return stat
	end
	local fpsStat = statCard("pulse", "FPS", "FpsValue", "quadros/s")
	local pingStat = statCard("signal", "PING", "PingValue", "latência")
	local fpsValue = fpsStat.value
	local pingValue = pingStat.value

	-- Mapa atual: capa + nome sobre degradê + chips proporcionais;
	-- PlaceId/Jogadores abaixo. Tudo Active=false (scroll livre).
	local mapCard = dashCard(rowC, UDim2.fromOffset(0, 0),
		UDim2.new(1, 0, 1, 0))
	local banner = create("Frame", {
		Name = "MapBanner",
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 180),
		BackgroundColor3 = THEME.Track,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = false,
		ZIndex = 3,
	}, mapCard)
	local bannerCorner = corner(banner, 8)
	stroke(banner, 0.85)
	local coverPlaceholder = create("Frame", {
		Name = "CoverPlaceholder",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = THEME.Track,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	}, banner)
	local coverPlaceholderCorner = corner(coverPlaceholder, 8)
	local coverIconHolder = create("Frame", {
		Name = "CoverIcon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -14),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 2,
	}, coverPlaceholder)
	buildIcon(coverIconHolder, "map", 30)(THEME.TextMuted, true)
	local coverStatus = dashText(coverPlaceholder, "CoverStatus",
		UDim2.new(0.5, -110, 0.5, 6), UDim2.fromOffset(220, 16),
		"Carregando capa…", 11, Enum.Font.GothamMedium,
		THEME.TextMuted, Enum.TextXAlignment.Center)
	coverStatus.ZIndex = 2
	local bannerImage = create("ImageLabel", {
		Name = "MapCover",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		Active = false,
		ZIndex = 2,
	}, banner)
	local bannerImageCorner = corner(bannerImage, 8)
	local bannerGradient = create("Frame", {
		Name = "MapGradient",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 3,
	}, banner)
	local bannerGradientCorner = corner(bannerGradient, 8)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.6),
			NumberSequenceKeypoint.new(1, 0.18),
		}),
	}, bannerGradient)
	local function bannerChip(name, anchorX, posX, width, text)
		local chip = create("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(anchorX, 0),
			Position = UDim2.new(anchorX, posX, 0, 8),
			Size = UDim2.fromOffset(width, 20),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, banner)
		local chipCorner = corner(chip, 10)
		stroke(chip, 0.8)
		local dot = create("Frame", {
			Name = name .. "Dot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, 0),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = THEME.SurfaceActive,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 5,
		}, chip)
		corner(dot, 2.5)
		local label = dashText(chip, name .. "Text",
			UDim2.fromOffset(21, 0), UDim2.new(1, -29, 1, 0), text, 10,
			Enum.Font.GothamBold, THEME.Text,
			Enum.TextXAlignment.Center)
		label.ZIndex = 5
		return chip, label, chipCorner
	end
	local mapChip, mapChipText, mapChipCorner =
		bannerChip("MapChip", 0, 8, 107, "MAPA ATUAL")
	local jobId = safe(function()
		return tostring(game.JobId or "")
	end, "")
	local jobChip, jobChipText, jobChipCorner =
		bannerChip("JobChip", 1, -8, 161,
			jobId ~= "" and ("Servidor: " .. string.sub(jobId, 1, 8) .. "…")
				or "Servidor: local")
	local mapName = dashText(banner, "MapName",
		UDim2.new(0, 12, 1, -10), UDim2.new(1, -24, 0, 24),
		placeId > 0 and "Carregando mapa…" or "Mapa local (Studio)",
		17, Enum.Font.GothamBlack)
	mapName.AnchorPoint = Vector2.new(0, 1)
	mapName.ZIndex = 5
	mapName.TextStrokeTransparency = 0.55
	local placeValue, placeLabel = infoRow(mapCard, 196, "PlaceId",
		"PlaceIdValue", placeId > 0 and string.format("%.0f", placeId)
			or "—")
	local playersValue, playersLabel = infoRow(mapCard, 218,
		"Jogadores", "PlayersValue", "—")

	-- Sistema (v0.7.0): grade de itens ícone+rótulo+valor.
	-- Estreito: 6 linhas. Amplo-baixo: 2x2 linha única (sessão vai
	-- p/ o perfil). Amplo-alto: 2x3 rótulo-sobre-valor com ícones.
	-- Memória Lua e resolução só onde cabem sem poluir; servidor é
	-- o JobId curto (ou "local"). Tudo com fallback honesto.
	local systemCard = dashCard(rowD, UDim2.fromOffset(0, 0),
		UDim2.new(1, 0, 1, 0))
	local systemHeader = cardHeader(systemCard, "cpu", "SISTEMA")
	local executorDisplay = executorName == "desconhecido"
		and "Desconhecido" or executorName
	local serverDisplay = jobId ~= ""
		and (string.sub(jobId, 1, 8) .. "…") or "local"
	local sysDefs = {
		{ key = "executor", label = "Executor", icon = "cpu",
			value = executorDisplay },
		{ key = "platform", label = "Plataforma", icon = "device",
			value = "—" },
		{ key = "bot", label = "Bot", icon = "bot",
			value = CONFIG.Version },
		{ key = "session", label = "Sessão", icon = "clock",
			value = "00:00" },
		{ key = "server", label = "Servidor", icon = "server",
			value = serverDisplay },
		{ key = "memory", label = "Memória Lua", icon = "memory",
			value = "—" },
		{ key = "resolution", label = "Resolução", icon = "monitor",
			value = "—" },
	}
	local sysCells = {}
	for _, def in ipairs(sysDefs) do
		local iconHolder = create("Frame", {
			Name = "SysIcon",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			Visible = false,
			ZIndex = 4,
		}, systemCard)
		local cell = {
			key = def.key, iconKind = def.icon, iconSize = 16,
			iconHolder = iconHolder,
			label = dashText(systemCard, "SysLabel_" .. def.key,
				UDim2.fromOffset(14, 34), UDim2.fromOffset(100, 18),
				def.label, 12, Enum.Font.GothamMedium, THEME.TextMuted),
			value = dashText(systemCard,
				def.key == "executor" and "ExecutorValue"
					or def.key == "platform" and "PlatformValue"
					or def.key == "bot" and "BotVersionValue"
					or def.key == "session" and "SessionValue"
					or def.key == "server" and "ServerValue"
					or def.key == "memory" and "MemoryValue"
					or "ResolutionValue",
				UDim2.fromOffset(14, 34), UDim2.fromOffset(100, 18),
				def.value, 12, Enum.Font.GothamBold, THEME.Text,
				Enum.TextXAlignment.Right),
		}
		cell.setIconColor = buildIcon(iconHolder, def.icon, 16)
		cell.setIconColor(THEME.TextMuted, true)
		sysCells[def.key] = cell
	end
	local systemDivider = create("Frame", {
		Name = "SystemDivider",
		BackgroundColor3 = THEME.Border,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		Active = false,
		Visible = false,
		ZIndex = 3,
	}, systemCard)
	local sessionValue = sysCells.session.value
	local platformValue = sysCells.platform.value

	-- Layout do dashboard: chamado por applyResponsive com a
	-- largura da grade e os tokens vivos. Ícones só reconstróem
	-- quando o tamanho muda de âncora.
	local function layoutDashboard(gridW, tk)
		local gap = tk.gap
		local colW = math.floor((gridW - gap) / 2)
		local innerPad = math.max(10, tk.pad)
		headerHolder.Size = UDim2.fromOffset(gridW, tk.sectionH)
		-- Cabeçalho de seção do AddLabel acompanha os tokens.
		local headerItem = homeTab.Items[1]
		if headerItem and headerItem.kind == "label" then
			headerItem.layout(gridW, tk)
		end

		local function placeCard(card, holder, x, y, w, h)
			card.Parent = holder
			card.Position = UDim2.fromOffset(x, y)
			card.Size = UDim2.fromOffset(w, h)
			if cardCorners[card] then
				cardCorners[card].CornerRadius = UDim.new(0, tk.radius)
			end
		end
		local function layoutProfile(cardW, cardH)
			local avatar = tk.avatar
			local avatarY = math.floor((cardH - avatar) / 2)
			avatarHolder.Position = UDim2.fromOffset(innerPad, avatarY)
			avatarHolder.Size = UDim2.fromOffset(avatar, avatar)
			local avatarRadius = math.floor(avatar * 0.2)
			avatarCorner.CornerRadius = UDim.new(0, avatarRadius)
			avatarImageCorner.CornerRadius = UDim.new(0, avatarRadius)
			avatarInitialLabel.TextSize = math.floor(avatar * 0.44)
			local textX = innerPad + avatar + 14
			local sessionW = tk.wide and 104 or 0
			local textW = math.max(cardW - textX - innerPad - sessionW, 60)
			local nameH = math.ceil(tk.nameFont * 1.35)
			local nickH = math.ceil(tk.nickFont * 1.35)
			local uidH = math.ceil(tk.uidFont * 1.4)
			local blockH = nameH + nickH + uidH
			local y = math.floor((cardH - blockH) / 2)
			displayNameLabel.Position = UDim2.fromOffset(textX, y)
			displayNameLabel.Size = UDim2.fromOffset(textW, nameH)
			displayNameLabel.TextSize = tk.nameFont
			nicknameLabel.Position = UDim2.fromOffset(textX, y + nameH)
			nicknameLabel.Size = UDim2.fromOffset(textW, nickH)
			nicknameLabel.TextSize = tk.nickFont
			userIdLabel.Position = UDim2.fromOffset(
				textX, y + nameH + nickH)
			userIdLabel.Size = UDim2.fromOffset(textW, uidH)
			userIdLabel.TextSize = tk.uidFont
			profileSessionLabel.Visible = tk.wide
			profileSessionValue.Visible = tk.wide
			if tk.wide then
				profileSessionLabel.Position = UDim2.new(
					1, -(innerPad + 90), 0, y + 2)
				profileSessionLabel.TextSize = tk.sysLabel
				profileSessionValue.Position = UDim2.new(
					1, -(innerPad + 90), 0, y + 18)
				profileSessionValue.Size = UDim2.fromOffset(90,
					math.ceil(tk.nameFont * 1.35))
				profileSessionValue.TextSize = tk.nameFont
			end
		end
		local function layoutStat(stat, cardW, cardH)
			local iconSize = tk.mode == "wideHigh" and 20
				or tk.mode == "wideLow" and 18 or 16
			if stat.iconSize ~= iconSize then
				stat.iconSize = iconSize
				stat.iconHolder.Size = UDim2.fromOffset(iconSize, iconSize)
				stat.setIconColor = buildIcon(
					stat.iconHolder, stat.iconKind, iconSize)
				stat.setIconColor(THEME.TextMuted, true)
			end
			stat.iconHolder.Position = UDim2.fromOffset(
				innerPad, math.floor(innerPad * 0.8))
			stat.title.Position = UDim2.fromOffset(
				innerPad + iconSize + 8, math.floor(innerPad * 0.8) - 1)
			stat.title.Size = UDim2.new(1,
				-(innerPad + iconSize + 20), 0,
				math.ceil(tk.statTitle * 1.5))
			stat.title.TextSize = tk.statTitle
			local valueH = math.ceil(tk.statValue * 1.3)
			local valueY = cardH - valueH
				- (tk.mode == "wideHigh" and 30 or innerPad - 2)
			stat.value.Position = UDim2.fromOffset(innerPad, valueY)
			stat.value.Size = UDim2.new(1, -innerPad * 2, 0, valueH)
			stat.value.TextSize = tk.statValue
			stat.subtitle.Visible = tk.wide
			if tk.wide then
				stat.subtitle.Position = UDim2.new(
					1, -(innerPad + 100), 0, valueY)
				stat.subtitle.Size = UDim2.fromOffset(100, valueH)
				stat.subtitle.TextSize = tk.sysLabel
			end
			stat.barTrack.Visible = tk.mode == "wideHigh"
			if tk.mode == "wideHigh" then
				stat.barTrack.Position = UDim2.new(
					0, innerPad, 1, -20)
				stat.barTrack.Size = UDim2.new(1, -innerPad * 2, 0, 6)
			end
		end
		local function layoutMap(cardW)
			local inset = tk.coverInset
			local coverW = cardW - inset * 2
			local coverH = math.min(
				math.floor(coverW * 9 / 16 + 0.5), tk.coverCap)
			coverH = math.max(coverH, 72)
			banner.Position = UDim2.fromOffset(inset, inset)
			banner.Size = UDim2.fromOffset(coverW, coverH)
			local bannerRadius = math.max(6, tk.radius - 2)
			bannerCorner.CornerRadius = UDim.new(0, bannerRadius)
			coverPlaceholderCorner.CornerRadius =
				UDim.new(0, bannerRadius)
			bannerImageCorner.CornerRadius = UDim.new(0, bannerRadius)
			bannerGradientCorner.CornerRadius =
				UDim.new(0, bannerRadius)
			coverStatus.Size = UDim2.fromOffset(
				math.min(220, coverW - 16), 16)
			coverStatus.Position = UDim2.new(0.5,
				-math.floor(math.min(220, coverW - 16) / 2), 0.5, 6)
			-- Chips proporcionais; servidor some em capa estreita
			-- p/ não sobrepor o chip do mapa (B12).
			local chipH = tk.chipH
			local mapChipW = math.min(math.floor(107 * tk.s * tk.uiScale),
				math.floor(coverW * 0.38))
			mapChip.Position = UDim2.new(0, 8, 0, 8)
			mapChip.Size = UDim2.fromOffset(mapChipW, chipH)
			mapChipCorner.CornerRadius = UDim.new(0, chipH / 2)
			mapChipText.TextSize = tk.chipFont
			local jobChipW = math.min(math.floor(161 * tk.s * tk.uiScale),
				math.floor(coverW * 0.48))
			jobChip.Visible = coverW >= 320
			jobChip.Position = UDim2.new(1, -8, 0, 8)
			jobChip.Size = UDim2.fromOffset(jobChipW, chipH)
			jobChipCorner.CornerRadius = UDim.new(0, chipH / 2)
			jobChipText.TextSize = tk.chipFont
			mapName.Position = UDim2.new(0, 12, 1, -8)
			mapName.Size = UDim2.new(1, -24, 0,
				math.ceil(tk.mapNameFont * 1.35))
			mapName.TextSize = tk.mapNameFont
			local infoY = inset + coverH + 6
			local infoH = math.ceil(tk.infoFont * 1.5)
			if tk.mode == "wideLow" then
				-- Uma linha: PlaceId à esquerda, Jogadores à direita.
				placeLabel.Position = UDim2.fromOffset(innerPad, infoY)
				placeLabel.Size = UDim2.fromOffset(
					math.floor(cardW * 0.24), infoH)
				placeValue.Position = UDim2.fromOffset(
					innerPad + math.floor(cardW * 0.24), infoY)
				placeValue.Size = UDim2.fromOffset(
					math.floor(cardW * 0.26), infoH)
				placeValue.TextXAlignment = Enum.TextXAlignment.Left
				playersLabel.Position = UDim2.new(1,
					-(innerPad + math.floor(cardW * 0.42)), 0, infoY)
				playersLabel.Size = UDim2.fromOffset(
					math.floor(cardW * 0.24), infoH)
				playersLabel.TextXAlignment = Enum.TextXAlignment.Right
				playersValue.Position = UDim2.new(1,
					-(innerPad + math.floor(cardW * 0.18)), 0, infoY)
				playersValue.Size = UDim2.fromOffset(
					math.floor(cardW * 0.18), infoH)
				playersValue.TextXAlignment = Enum.TextXAlignment.Right
				for _, label in ipairs({ placeLabel, placeValue,
					playersLabel, playersValue }) do
					label.TextSize = tk.infoFont
				end
				return infoY + infoH + innerPad - 4
			end
			placeLabel.Position = UDim2.fromOffset(innerPad, infoY)
			placeLabel.Size = UDim2.fromOffset(
				math.floor(cardW * 0.4) - innerPad, infoH)
			placeValue.Position = UDim2.new(0.4, 0, 0, infoY)
			placeValue.Size = UDim2.new(0.6, -innerPad, 0, infoH)
			placeValue.TextXAlignment = Enum.TextXAlignment.Right
			playersLabel.Position = UDim2.fromOffset(
				innerPad, infoY + infoH + 2)
			playersLabel.Size = UDim2.fromOffset(
				math.floor(cardW * 0.4) - innerPad, infoH)
			playersLabel.TextXAlignment = Enum.TextXAlignment.Left
			playersValue.Position = UDim2.new(
				0.4, 0, 0, infoY + infoH + 2)
			playersValue.Size = UDim2.new(0.6, -innerPad, 0, infoH)
			playersValue.TextXAlignment = Enum.TextXAlignment.Right
			for _, label in ipairs({ placeLabel, placeValue,
				playersLabel, playersValue }) do
				label.TextSize = tk.infoFont
			end
			return infoY + infoH * 2 + 2 + innerPad - 4
		end
		local function layoutSystem(cardW, cardH)
			local headerIcon = tk.mode == "wideHigh" and 20 or 18
			systemHeader.iconHolder.Position = UDim2.fromOffset(
				innerPad, math.floor(innerPad * 0.75))
			if systemHeader.iconSize ~= headerIcon then
				systemHeader.iconSize = headerIcon
				systemHeader.iconHolder.Size =
					UDim2.fromOffset(headerIcon, headerIcon)
				systemHeader.setIconColor = buildIcon(
					systemHeader.iconHolder, "cpu", headerIcon)
				systemHeader.setIconColor(THEME.TextMuted, true)
			end
			systemHeader.title.Position = UDim2.fromOffset(
				innerPad + headerIcon + 8,
				math.floor(innerPad * 0.75) - 1)
			systemHeader.title.Size = UDim2.new(1,
				-(innerPad + headerIcon + 20), 0,
				math.ceil(tk.statTitle * 1.5))
			systemHeader.title.TextSize = tk.statTitle
			local headerH = math.floor(innerPad * 0.75) + headerIcon + 4
			local function setCell(cell, x, y, w, mode)
				cell.label.Visible = true
				cell.value.Visible = true
				cell.label.TextSize = tk.sysLabel
				cell.value.TextSize = tk.sysValue
				if mode == "row" then
					-- Linha única: rótulo esquerda, valor direita.
					cell.iconHolder.Visible = false
					local rowH = math.ceil(tk.sysValue * 1.55)
					cell.label.Position = UDim2.fromOffset(x, y)
					cell.label.Size = UDim2.fromOffset(
						math.floor(w * 0.42), rowH)
					cell.label.TextXAlignment =
						Enum.TextXAlignment.Left
					cell.value.Position = UDim2.fromOffset(
						x + math.floor(w * 0.42), y)
					cell.value.Size = UDim2.fromOffset(
						w - math.floor(w * 0.42), rowH)
					cell.value.TextXAlignment =
						Enum.TextXAlignment.Right
					return rowH
				elseif mode == "cell" then
					-- Linha única compacta (Amplo-baixo 2x2).
					cell.iconHolder.Visible = false
					local rowH = math.ceil(tk.sysValue * 1.5)
					local labelW = math.floor(w * 0.38)
					cell.label.Position = UDim2.fromOffset(x, y)
					cell.label.Size = UDim2.fromOffset(labelW, rowH)
					cell.label.TextXAlignment =
						Enum.TextXAlignment.Left
					cell.value.Position = UDim2.fromOffset(
						x + labelW + 4, y)
					cell.value.Size = UDim2.fromOffset(
						w - labelW - 4, rowH)
					cell.value.TextXAlignment =
						Enum.TextXAlignment.Right
					return rowH
				end
				-- Rótulo sobre valor com ícone (Amplo-alto).
				local iconSize = 16
				cell.iconHolder.Visible = true
				cell.iconHolder.Position = UDim2.fromOffset(x, y + 1)
				if cell.iconSize ~= iconSize then
					cell.iconSize = iconSize
					cell.iconHolder.Size =
						UDim2.fromOffset(iconSize, iconSize)
					cell.setIconColor = buildIcon(
						cell.iconHolder, cell.iconKind, iconSize)
					cell.setIconColor(THEME.TextMuted, true)
				end
				local labelH = math.ceil(tk.sysLabel * 1.25)
				local valueH = math.ceil(tk.sysValue * 1.25)
				cell.label.Position = UDim2.fromOffset(
					x + iconSize + 6, y)
				cell.label.Size = UDim2.fromOffset(
					w - iconSize - 6, labelH)
				cell.label.TextXAlignment = Enum.TextXAlignment.Left
				cell.value.Position = UDim2.fromOffset(
					x + iconSize + 6, y + labelH)
				cell.value.Size = UDim2.fromOffset(
					w - iconSize - 6, valueH)
				cell.value.TextXAlignment = Enum.TextXAlignment.Left
				return labelH + valueH
			end
			local function hideCell(cell)
				cell.label.Visible = false
				cell.value.Visible = false
				cell.iconHolder.Visible = false
			end
			systemDivider.Visible = tk.wide
			if not tk.wide then
				local order = { "executor", "platform", "bot",
					"session", "server", "memory" }
				hideCell(sysCells.resolution)
				local y = headerH + 2
				for _, key in ipairs(order) do
					y = y + setCell(sysCells[key], innerPad, y,
						cardW - innerPad * 2, "row") + 2
				end
				return y + innerPad - 6
			elseif tk.mode == "wideLow" then
				hideCell(sysCells.session)
				hideCell(sysCells.memory)
				hideCell(sysCells.resolution)
				local cellW = math.floor((cardW - innerPad * 2 - 14) / 2)
				local y = headerH + 2
				local rowH = setCell(sysCells.executor, innerPad, y,
					cellW, "cell")
				setCell(sysCells.platform, innerPad + cellW + 14, y,
					cellW, "cell")
				y = y + rowH + 4
				setCell(sysCells.bot, innerPad, y, cellW, "cell")
				setCell(sysCells.server, innerPad + cellW + 14, y,
					cellW, "cell")
				systemDivider.Position = UDim2.fromOffset(
					innerPad + cellW + 7, headerH + 2)
				systemDivider.Size = UDim2.fromOffset(1,
					math.max(cardH - headerH - innerPad - 2, 10))
				return cardH
			end
			hideCell(sysCells.session)
			-- 3 linhas cabem no card de 160: header enxuto + gap 5.
			headerH = headerH - 8
			local cellW = math.floor((cardW - innerPad * 2 - 18) / 2)
			local rows = {
				{ "executor", "platform" },
				{ "bot", "server" },
				{ "memory", "resolution" },
			}
			local y = headerH + 2
			for _, row in ipairs(rows) do
				local rowH = setCell(sysCells[row[1]], innerPad, y,
					cellW, "stack")
				setCell(sysCells[row[2]], innerPad + cellW + 18, y,
					cellW, "stack")
				y = y + rowH + 5
			end
			systemDivider.Position = UDim2.fromOffset(
				innerPad + cellW + 9, headerH + 4)
			systemDivider.Size = UDim2.fromOffset(1,
				math.max(cardH - headerH - innerPad - 4, 10))
			return cardH
		end

		if not tk.wide then
			local profileH = tk.profileH
			rowA.Size = UDim2.fromOffset(gridW, profileH)
			placeCard(profile, rowA, 0, 0, gridW, profileH)
			layoutProfile(gridW, profileH)
			local statH = tk.mode == "compact" and 64 or 68
			rowB.Size = UDim2.fromOffset(gridW, statH)
			placeCard(fpsStat.card, rowB, 0, 0, colW, statH)
			placeCard(pingStat.card, rowB, colW + gap, 0,
				gridW - colW - gap, statH)
			layoutStat(fpsStat, colW, statH)
			layoutStat(pingStat, gridW - colW - gap, statH)
			local mapH = layoutMap(gridW)
			rowC.Size = UDim2.fromOffset(gridW, mapH)
			placeCard(mapCard, rowC, 0, 0, gridW, mapH)
			local systemH = layoutSystem(gridW, 0)
			rowD.Size = UDim2.fromOffset(gridW, systemH)
			placeCard(systemCard, rowD, 0, 0, gridW, systemH)
		else
			local profileH = tk.profileH
			rowA.Size = UDim2.fromOffset(gridW, profileH)
			placeCard(profile, rowA, 0, 0, colW, profileH)
			placeCard(systemCard, rowA, colW + gap, 0,
				gridW - colW - gap, profileH)
			layoutProfile(colW, profileH)
			layoutSystem(gridW - colW - gap, profileH)
			local mapH = layoutMap(colW)
			rowB.Size = UDim2.fromOffset(gridW, mapH)
			placeCard(mapCard, rowB, 0, 0, colW, mapH)
			local statH = math.floor((mapH - gap) / 2)
			placeCard(fpsStat.card, rowB, colW + gap, 0,
				gridW - colW - gap, statH)
			placeCard(pingStat.card, rowB, colW + gap, statH + gap,
				gridW - colW - gap, mapH - statH - gap)
			layoutStat(fpsStat, gridW - colW - gap, statH)
			layoutStat(pingStat, gridW - colW - gap,
				mapH - statH - gap)
			rowC.Size = UDim2.fromOffset(gridW, 0)
			rowD.Size = UDim2.fromOffset(gridW, 0)
		end
	end
	homeTab.DashboardLayout = layoutDashboard

	-- Plataforma: GetPlatform é RobloxScriptSecurity (executor pode
	-- conseguir, LocalScript não) — pcall e fallback honesto pelo
	-- tipo de input, sem fingir que sabe o sistema operacional.
	local function platformText()
		local platform = safe(function()
			return UserInputService:GetPlatform()
		end, nil)
		if platform and platform.Name and platform.Name ~= "None" then
			return tostring(platform.Name)
		end
		local preferred = safe(function()
			return UserInputService.PreferredInput
		end, nil)
		if preferred and preferred.Name then
			local name = tostring(preferred.Name)
			if string.find(name, "Touch") then
				return "Toque (mobile)"
			elseif string.find(name, "Gamepad") then
				return "Controle"
			elseif string.find(name, "Mouse") or string.find(name, "Keyboard") then
				return "Teclado e mouse"
			end
		end
		if safe(function() return UserInputService.TouchEnabled end, false)
			and not safe(function() return UserInputService.KeyboardEnabled end, false) then
			return "Toque (mobile)"
		end
		if safe(function() return UserInputService.KeyboardEnabled end, false) then
			return "Teclado e mouse"
		end
		if safe(function() return UserInputService.GamepadEnabled end, false) then
			return "Controle"
		end
		return "Desconhecida"
	end
	platformValue.Text = platformText()

	-- Avatar assíncrono: o rbxthumb direto já está na imagem (a
	-- engine carrega sozinha); GetUserThumbnailAsync confirma a URL
	-- pronta sem travar a abertura. Falha = placeholder continua.
	local avatarState = "idle" -- idle | loading | loaded | failed
	local avatarAttempt = 0
	local avatarFailedAt = -math.huge
	local function ensureAvatar()
		if avatarState == "loading" or avatarState == "loaded"
			or userId <= 0 then
			return
		end
		if avatarState == "failed"
			and os.clock() - avatarFailedAt < 30 then
			return
		end
		avatarState = "loading"
		avatarAttempt = avatarAttempt + 1
		local attempt = avatarAttempt
		task.delay(10, function()
			if attempt == avatarAttempt
				and avatarState == "loading" and alive() then
				avatarState = "failed"
				avatarFailedAt = os.clock()
			end
		end)
		task.spawn(function()
			local ok, content, isReady = pcall(function()
				return Players:GetUserThumbnailAsync(userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size150x150)
			end)
			if not alive() then
				return
			end
			if ok and isReady and type(content) == "string"
				and content ~= "" then
				-- Sucesso tardio (após timeout) ainda aplica.
				avatarState = "loaded"
				avatarAttempt = avatarAttempt + 1
				avatarImage.Image = content
				sidebarAvatarImage.Image = content
			elseif attempt == avatarAttempt
				and avatarState == "loading" then
				avatarState = "failed"
				avatarFailedAt = os.clock()
			end
		end)
	end

	-- Capa do mapa: GameThumbnail 16:9 primeiro (GameId da doc
	-- atual, PlaceId da antiga/uso real); ícone quadrado só como
	-- fallback (IconImageAssetId do produto, depois GameIcon).
	-- Detecção redundante por tentativa (PreloadAsync + IsLoaded
	-- + timeout 7s, token de geração): cada sinal sozinho mente
	-- às vezes. Falha do PreloadAsync ganha graça de 1.5s p/
	-- IsLoaded confirmar antes de desistir da fonte. Placeholder
	-- genérico do Roblox que "carrega" não dá p/ distinguir de
	-- capa real pela API: aceita, nome/chips dão o contexto.
	local coverState = "idle" -- idle | loading | loaded | failed
	local coverIconId = 0
	local coverTried = {}
	local coverAttempt = 0
	local coverFailedAt = -math.huge
	local function coverCandidates()
		local list = {}
		local function add(uri)
			if uri and not coverTried[uri] then
				table.insert(list, uri)
			end
		end
		if gameId > 0 then
			add(string.format(
				"rbxthumb://type=GameThumbnail&id=%.0f&w=768&h=432",
				gameId))
		end
		if placeId > 0 and placeId ~= gameId then
			add(string.format(
				"rbxthumb://type=GameThumbnail&id=%.0f&w=768&h=432",
				placeId))
		end
		if coverIconId > 0 then
			add(string.format("rbxassetid://%.0f", coverIconId))
		end
		if gameId > 0 then
			add(string.format(
				"rbxthumb://type=GameIcon&id=%.0f&w=150&h=150", gameId))
		end
		return list
	end
	local tryCoverCandidate
	tryCoverCandidate = function(candidates, index)
		local uri = candidates[index]
		if not uri then
			-- Fonte nova pode ter chegado durante a cadeia (ícone
			-- via GetProductInfoAsync): tenta o que falta antes
			-- de declarar falha total.
			local fresh = coverCandidates()
			if #fresh > 0 then
				tryCoverCandidate(fresh, 1)
				return
			end
			coverState = "failed"
			coverFailedAt = os.clock()
			coverStatus.Text = "Sem capa disponível"
			return
		end
		coverTried[uri] = true
		coverAttempt = coverAttempt + 1
		local attempt = coverAttempt
		bannerImage.Image = uri
		bannerImage.ImageTransparency = 1
		local settled = false
		local loadedConn = nil
		local function finish(ok)
			if settled or attempt ~= coverAttempt or not alive() then
				return
			end
			settled = true
			if loadedConn then
				-- Conexão direta (fora da lista global): desconecta
				-- aqui, não vaza a cada tentativa/ativação.
				pcall(function()
					loadedConn:Disconnect()
				end)
				loadedConn = nil
			end
			if ok then
				coverState = "loaded"
				coverPlaceholder.Visible = false
				tween(bannerImage, 0.35, { ImageTransparency = 0 })
			else
				tryCoverCandidate(candidates, index + 1)
			end
		end
		pcall(function()
			loadedConn = bannerImage:GetPropertyChangedSignal("IsLoaded")
				:Connect(function()
					if bannerImage.IsLoaded then
						finish(true)
					end
				end)
		end)
		if bannerImage.IsLoaded then
			finish(true)
			return
		end
		if ContentProvider then
			task.spawn(function()
				pcall(function()
					ContentProvider:PreloadAsync({ bannerImage },
						function(_, status)
							if status
								== Enum.AssetFetchStatus.Success then
								finish(true)
							else
								task.delay(1.5, function()
										finish(bannerImage.IsLoaded == true)
									end)
							end
						end)
				end)
			end)
		end
		task.delay(7, function()
			finish(bannerImage.IsLoaded == true)
		end)
	end
	local function ensureCover()
		if coverState == "loading" or coverState == "loaded" then
			return
		end
		if coverState == "failed"
			and os.clock() - coverFailedAt >= 30 then
			-- Retry de verdade após o throttle: fontes mortas
			-- podem ter sido falha transitória de rede.
			coverTried = {}
		end
		local candidates = coverCandidates()
		if #candidates == 0 then
			if coverState ~= "failed" then
				coverState = "failed"
				coverFailedAt = os.clock()
			end
			coverStatus.Text = (placeId <= 0 and gameId <= 0)
				and "Sem capa (mapa local)"
				or "Sem capa disponível"
			return
		end
		-- Falha total recente só bloqueia repetir as mesmas
		-- fontes; fonte nova (ícone) tenta na hora.
		coverState = "loading"
		coverStatus.Text = "Carregando capa…"
		tryCoverCandidate(candidates, 1)
	end

	-- Nome do mapa assíncrono, uma vez (retry ao reabrir a aba se
	-- falhar): GetProductInfoAsync é o atual; GetProductInfo é o
	-- nome antigo (deprecated) de alguns ambientes.
	local mapState = "idle" -- idle | loading | loaded | failed
	local mapAttempt = 0
	local mapFailedAt = -math.huge
	local function ensureMapName()
		if mapState == "loading" or mapState == "loaded" then
			return
		end
		if mapState == "failed"
			and os.clock() - mapFailedAt < 30 then
			return
		end
		if placeId <= 0 then
			mapState = "failed"
			mapFailedAt = os.clock()
			mapName.Text = "Mapa local (Studio)"
			return
		end
		if not MarketplaceService then
			mapState = "failed"
			mapFailedAt = os.clock()
			mapName.Text = "Mapa desconhecido"
			return
		end
		mapState = "loading"
		mapAttempt = mapAttempt + 1
		local attempt = mapAttempt
		mapName.Text = "Carregando mapa…"
		-- Timeout: GetProductInfoAsync pendurado não trava o
		-- estado em "loading" p/ sempre; resultado tardio de
		-- sucesso ainda aplica (token invalida o resto).
		task.delay(10, function()
			if attempt == mapAttempt and mapState == "loading"
				and alive() then
				mapState = "failed"
				mapFailedAt = os.clock()
				mapName.Text = "Mapa desconhecido"
			end
		end)
		task.spawn(function()
			local ok, info = pcall(function()
				if type(MarketplaceService.GetProductInfoAsync) == "function" then
					return MarketplaceService:GetProductInfoAsync(placeId)
				end
				return MarketplaceService:GetProductInfo(placeId)
			end)
			if not alive() then
				return
			end
			if ok and type(info) == "table" then
				local iconId = tonumber(info.IconImageAssetId)
				if iconId and iconId > 0 then
					coverIconId = iconId
				end
				ensureCover()
			end
			if ok and type(info) == "table"
				and type(info.Name) == "string" and info.Name ~= "" then
				mapState = "loaded"
				mapAttempt = mapAttempt + 1
				mapName.Text = info.Name
			elseif attempt == mapAttempt and mapState == "loading" then
				mapState = "failed"
				mapFailedAt = os.clock()
				mapName.Text = "Mapa desconhecido"
			end
		end)
	end

	-- Ping: GetNetworkPing (segundos) é a API oficial; Stats
	-- "Data Ping" (ms) é caminho interno não documentado, só como
	-- fallback com a cadeia inteira em pcall/FindFirstChild.
	local statsService = nil
	local function pingMs()
		local seconds = safe(function()
			return player:GetNetworkPing()
		end, nil)
		if type(seconds) == "number" and seconds > 0 and seconds < 10 then
			return math.floor(seconds * 1000 + 0.5)
		end
		if not statsService then
			-- Sem latch: se falhar agora, tenta de novo no
			-- próximo tick (só cacheia o sucesso).
			statsService = safe(function()
				return game:GetService("Stats")
			end, nil)
		end
		local value = safe(function()
			local network = statsService:FindFirstChild("Network")
			local server = network and network:FindFirstChild("ServerStatsItem")
			local item = server and server:FindFirstChild("Data Ping")
			return item and item:GetValue()
		end, nil)
		if type(value) == "number" and value > 0 and value < 10000 then
			return math.floor(value + 0.5)
		end
		return nil
	end

	local dash = {
		active = false,
		generation = 0,
		fpsConnection = nil,
		frames = 0,
		frameTime = 0,
		fps = nil,
		ticks = 0,
		startedAt = os.clock(),
	}

	local function updateValues()
		-- FPS da janela acumulada (frames/tempo), com suavização
		if dash.frameTime > 0.05 and dash.frames > 0 then
			local instant = dash.frames / dash.frameTime
			dash.fps = dash.fps and (dash.fps * 0.6 + instant * 0.4)
				or instant
			fpsValue.Text = tostring(math.floor(dash.fps + 0.5))
			fpsStat.barFill.Size = UDim2.fromScale(
				math.clamp(dash.fps / 60, 0, 1), 1)
		end
		dash.frames = 0
		dash.frameTime = 0

		local ping = pingMs()
		pingValue.Text = ping and (ping .. " ms") or "—"
		pingStat.barFill.Size = UDim2.fromScale(
			ping and math.clamp(1 - ping / 200, 0, 1) or 0, 1)

		dash.ticks = dash.ticks + 1
		if dash.ticks % 4 == 1 then
			-- Memória Lua (gcinfo/collectgarbage em pcall) e
			-- resolução: 1x/s, só com a aba visível, fallback "—".
			local memKb = safe(function()
				if type(gcinfo) == "function" then
					return gcinfo()
				end
				return collectgarbage("count")
			end, nil)
			sysCells.memory.value.Text =
				(type(memKb) == "number" and memKb > 0)
				and string.format("%.1f MB", memKb / 1024) or "—"
			local vp = viewportSize()
			sysCells.resolution.value.Text = string.format(
				"%d × %d", math.floor(vp.X + 0.5),
				math.floor(vp.Y + 0.5))
			local count = safe(function()
				return #Players:GetPlayers()
			end, nil)
			local maxPlayers = safe(function()
				return tonumber(Players.MaxPlayers)
			end, nil)
			if count then
				playersValue.Text = (maxPlayers and maxPlayers > 0)
					and (count .. " / " .. maxPlayers) or tostring(count)
			else
				playersValue.Text = "—"
			end
		end

		local elapsed = math.max(0, math.floor(os.clock() - dash.startedAt))
		local hours = math.floor(elapsed / 3600)
		local minutes = math.floor((elapsed % 3600) / 60)
		local seconds = elapsed % 60
		local sessionText = hours > 0
			and string.format("%d:%02d:%02d", hours, minutes, seconds)
			or string.format("%02d:%02d", minutes, seconds)
		sessionValue.Text = sessionText
		profileSessionValue.Text = sessionText
	end

	local function tick(generation)
		if not dash.active or generation ~= dash.generation
			or not alive() then
			return
		end
		updateValues()
		task.delay(0.25, function()
			tick(generation)
		end)
	end

	local function setActive(on)
		if on == dash.active then
			if on then
				ensureAvatar()
				ensureMapName()
				ensureCover()
			end
			return
		end
		dash.active = on
		dash.generation = dash.generation + 1
		if on then
			dash.frames = 0
			dash.frameTime = 0
			dash.fps = nil -- não mistura FPS de antes da pausa
			if RunService and not dash.fpsConnection then
				local signal = safe(function()
					return RunService.RenderStepped
				end, nil) or safe(function()
					return RunService.Heartbeat
				end, nil)
				if signal then
					-- Conexão direta, fora da lista global: pausar
					-- desconecta aqui; registrar via connect()
					-- vazava referência morta a cada ativação.
					pcall(function()
						dash.fpsConnection = signal:Connect(function(dt)
							if type(dt) == "number" and dt > 0 and dt <= 1 then
								dash.frames = dash.frames + 1
								dash.frameTime = dash.frameTime + dt
							end
						end)
					end)
				end
			end
			ensureAvatar()
			ensureMapName()
			ensureCover()
			updateValues()
			local generation = dash.generation
			task.delay(0.25, function()
				tick(generation)
			end)
		else
			if dash.fpsConnection then
				pcall(function()
					dash.fpsConnection:Disconnect()
				end)
				dash.fpsConnection = nil
			end
			dash.frames = 0
			dash.frameTime = 0
			dash.fps = nil
		end
	end

	onUiStateChanged = function()
		setActive(alive() and activeTab == homeTab and state.visible
			and not state.minimized and not state.closed)
	end
end

----------------------------------------------------------------------
-- Conteúdo inicial
----------------------------------------------------------------------

local contentOk, contentErr = pcall(function()
	local homeTab = Bot:CreateTab("Início", "home")
	buildDashboard(homeTab)
	if homeTab.UpdateCanvas then
		homeTab.UpdateCanvas()
	end

	local modulesTab = Bot:CreateTab("Módulos", "grid")
	modulesTab:AddLabel("MÓDULOS")
	modulesTab:AddNote("Nenhum módulo ainda",
		"Os módulos vão aparecer aqui quando forem adicionados. "
			.. "Nada nesta aba afeta o jogo por enquanto.")
	modulesTab:AddLabel("EXEMPLOS DE COMPONENTES")
	modulesTab:AddButton("Testar notificação", function()
		if notificationsEnabled then
			Bot:Notify("Bot", "A UI está funcionando.")
		else
			notify("Notificações desligadas",
				"Ative em Configurações para receber avisos.", true)
		end
	end)
	modulesTab:AddToggle("Exemplo de toggle", false, function(stateOn)
		Bot:Notify("Toggle", stateOn and "Ativado." or "Desativado.")
	end)
	modulesTab:AddSlider("Exemplo de slider", 0, 100, 50, function() end)
	modulesTab:AddSlider("Exemplo decimal", 0, 1, 0.5, function() end,
		{ Step = 0.1, Format = function(v)
			return string.format("%.1f", v):gsub("%.", ",")
		end })
	modulesTab:AddLabel("ATALHOS E USO")
	modulesTab:AddNote("Mostrar / esconder",
		"RightShift ou o botão flutuante Bot.",
		{ Pack = true })
	modulesTab:AddNote("Mover / redimensionar",
		"Arraste a barra de título; bordas e canto redimensionam.",
		{ Pack = true })

	local settingsTab = Bot:CreateTab("Configurações", "settings")
	local settingsRefs = {}

	-- Centralizar: maximizado, restaura já centralizado no tamanho
	-- salvo (antes era no-op justamente maximizado).
	local function centerWindow()
		if state.closed then
			return
		end
		if state.maximized then
			local saved = state.savedSize
				or computeWindowSize(viewportSize())
			state.savedSize = saved
			state.savedPosition = centeredPos(saved)
			maximize()
			return
		end
		if state.animating then
			pendingWindowAction = centerWindow
			return
		end
		local pos = centeredPos(rootSize())
		state.logicalPosition = pos
		local token = beginAnim()
		task.spawn(function()
			local t = tween(root, 0.38, {
				Position = UDim2.fromOffset(pos.X, pos.Y),
			})
			waitAnim(t, token)
			endAnim(token)
		end)
	end

	-- Tamanho padrão: volta ao tamanho calculado p/ a tela,
	-- centralizado; maximizado, restaura nesse tamanho.
	local function defaultSizeWindow()
		if state.closed then
			return
		end
		local size = computeWindowSize(viewportSize())
		if state.maximized then
			state.savedSize = size
			state.savedPosition = centeredPos(size)
			maximize()
			return
		end
		if state.animating then
			pendingWindowAction = defaultSizeWindow
			return
		end
		local pos = centeredPos(size)
		state.restoredHeight = size.Y
		local targetH = state.minimized
			and (tokens.titleBarH + 1) or size.Y
		if applyResponsive then
			applyResponsive(size.X, size.Y, true)
		end
		state.logicalPosition = pos
		local token = beginAnim()
		task.spawn(function()
			local t = tween(root, 0.38, {
				Position = UDim2.fromOffset(pos.X, pos.Y),
				Size = UDim2.fromOffset(size.X, targetH),
			})
			waitAnim(t, token)
			endAnim(token)
		end)
	end

	-- Escala da UI com debounce: relayoutar sob o dedo do slider
	-- fazia o card mudar de tamanho durante o arrasto.
	local uiScaleToken = 0
	local function applyUiScale(percent)
		uiScaleToken = uiScaleToken + 1
		local token = uiScaleToken
		task.delay(0.25, function()
			if token ~= uiScaleToken or not alive() then
				return
			end
			uiScale = percent / 100
			local size = rootSize()
			if applyResponsive then
				applyResponsive(size.X, state.minimized
					and state.restoredHeight or size.Y, true)
			end
		end)
	end

	settingsTab:AddLabel("INTERFACE")
	settingsRefs.shadow = settingsTab:AddToggle("Sombra da janela",
		true, function(stateOn)
			shadowEnabled = stateOn
			shadowHolder.Visible = stateOn
			if stateOn and state.visible then
				setShadowInstant(0)
				fadeShadow(1, 0.3)
			end
		end)
	settingsRefs.float = settingsTab:AddToggle("Botão flutuante",
		true, function(stateOn)
			floatEnabled = stateOn
			if updateFloatButton then
				updateFloatButton()
			end
			if not stateOn then
				notify("Botão flutuante desligado",
					"Para reabrir a janela escondida, use RightShift "
						.. "ou execute o script de novo.", true)
			end
		end)
	settingsRefs.animSpeed = settingsTab:AddSlider(
		"Velocidade das animações (%)", 40, 200, 100, function(value)
			animSpeed = 100 / value
		end)
	settingsRefs.transparency = settingsTab:AddSlider(
		"Transparência da janela (%)", 0, 40, 4, function(value)
			window.BackgroundTransparency = value / 100
		end)
	settingsTab:AddLabel("JANELA E AVISOS")
	settingsRefs.uiScale = settingsTab:AddSlider("Escala da UI (%)",
		85, 115, 100, applyUiScale, { Step = 5 })
	settingsRefs.notifications = settingsTab:AddToggle("Notificações",
		true, function(stateOn)
			notificationsEnabled = stateOn
			if not stateOn then
				clearToasts()
			end
		end)
	settingsTab:AddButton("Centralizar janela", centerWindow)
	settingsTab:AddButton("Tamanho padrão", defaultSizeWindow)
	settingsTab:AddButton("Restaurar configurações", function()
		-- Notificações primeiro: o toast final precisa aparecer.
		settingsRefs.notifications.Set(true, true)
		settingsRefs.shadow.Set(true, true)
		settingsRefs.float.Set(true, true)
		settingsRefs.animSpeed.Set(100, true)
		settingsRefs.transparency.Set(4, true)
		settingsRefs.uiScale.Set(100, true)
		Bot:Notify("Configurações", "Configurações restauradas.")
	end)
	settingsTab:AddNote(nil,
		"Restaurar não muda a posição nem o tamanho da janela.")

	selectTab(homeTab)
	updateChrome()
	layoutBody(true)
end)
if not contentOk then
	warn("[Bot] Erro ao montar o conteúdo da UI: " .. tostring(contentErr))
	pcall(function()
		if tabs[1] then
			selectTab(tabs[1])
		end
		-- Layout mesmo no erro: nada de metade montado.
		updateChrome()
		layoutBody(true)
		notify("Bot", "Erro ao montar o conteúdo. Veja o console (F9).", true)
	end)
end

----------------------------------------------------------------------
-- Animação de abertura (token próprio; failsafe só age nela)
----------------------------------------------------------------------

openingToken = beginAnim()
openingPending = true
task.spawn(function()
	task.wait(0.05)
	if animOwner ~= openingToken or not alive() then
		return
	end
	local vp = viewportSize()
	local fitted = computeWindowSize(vp)
	if rootSize().X < 50 or rootSize().Y < 50
		or rootSize().X > vp.X - 16 or rootSize().Y > vp.Y - 16 then
		root.Size = UDim2.fromOffset(fitted.X, fitted.Y)
	end
	fadeShadow(1, 0.4)
	local pos = centeredPos(rootSize())
	state.logicalPosition = pos
	local t = tween(root, 0.42, {
		Position = UDim2.fromOffset(pos.X, pos.Y),
	})
	if not waitAnim(t, openingToken) then
		return
	end
	openingPending = false
	endAnim(openingToken)
	Bot:Notify("Bot", "UI " .. CONFIG.Version .. " carregada. RightShift mostra/esconde.")
end)

-- Failsafe: só age se a abertura ainda for a dona da animação —
-- nunca limpa animação do usuário nem força visibilidade contra ele.
task.delay(1, function()
	if not openingPending or animOwner ~= openingToken then
		return
	end
	if state.closed or not state.visible then
		return
	end
	openingPending = false
	cancelTweens(root)
	gui.Enabled = true
	root.Visible = true
	if updateFloatButton then
		updateFloatButton()
	else
		floatButton.Visible = floatEnabled and not state.visible
	end
	local pos = state.logicalPosition or rootPos()
	local vp = viewportSize()
	if pos.X < -rootSize().X + 40 or pos.X > vp.X - 40
		or pos.Y < 0 or pos.Y > vp.Y - 40 then
		setLogicalPos(centeredPos(rootSize()))
	else
		setLogicalPos(clampPos(pos, rootSize()))
	end
	if shadowEnabled then
		setShadowInstant(1)
	end
	endAnim(openingToken)
end)

return Bot
