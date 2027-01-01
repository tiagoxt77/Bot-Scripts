# Bot — notas de Luau/executor e checklist de regressão

Pesquisa de 2027-01-01 (v0.3.5; matriz de executores e auditoria na v0.4.0; dashboard na v0.5.0; scroll/ícones/capa na v0.6.0). Fontes: documentação oficial do
Roblox Creator Hub (ScreenGui, ScreenInsets, GuiService,
on-screen UI containers) e documentação/comportamento observado de
executores. Regras gerais também gravadas na skill
`game_mod_client_delivery`.

## Causa-raiz do maximizar errado (v0.3.4, print do Enzo)

1. `GuiService:GetGuiInset()` retorna **dois** Vector2:
   `(topLeft, bottomRight)`. O código lia o **segundo** (`bottomRight.Y`,
   ~0) como altura da topbar → maximizado começava em y≈8, com a barra
   de título embaixo dos ícones do Roblox.
2. `IgnoreGuiInset = true` troca `ScreenInsets` de `CoreUISafeInsets`
   para `DeviceSafeInsets`: a UI passa a desenhar **embaixo da topbar**
   e o inset vira responsabilidade do script.
3. O inset era lido **uma vez** ao carregar; girar o celular ou a
   topbar mudar invalidava o valor.
4. O limite de coluna de 840px era maior que a área de páginas do
   celular em landscape (~820px lógicos): nunca limitava, cards
   esticavam pela largura inteira.

## Correção (v0.3.5)

- ScreenGui no padrão seguro: `IgnoreGuiInset = false`,
  `ScreenInsets = CoreUISafeInsets` (abaixo da topbar, fora do notch),
  `SafeAreaCompatibility = None`, `ClipToDeviceSafeArea = false` —
  cada um em `pcall` separado (cliente/executor antigo mantém o padrão).
- `topInset()` dinâmico: 0 com CoreUISafeInsets; se algum ambiente
  forçar IgnoreGuiInset, lê o **primeiro** retorno do GetGuiInset na
  hora do uso, com piso de 36px.
- Maximizado: margem de 12px, teto 1180×800 centralizado no espaço
  útil, nunca fullscreen colado. Girar a tela maximizado cancela o
  tween e reaplica a geometria.
- Conteúdo em coluna central máx. 640px; sidebar proporcional
  (20% da janela, clamp 124–176px) atualizada a cada mudança de
  tamanho; watermark 40px/0.95.
- Botão flutuante: some com janela maximizada visível, volta se
  esconder ou restaurar. (v0.6.0: só aparece com a janela
  escondida — ver seção de scroll.)
- Restaurar: posição/tamanho exatos anteriores (só clamp de tela).

## Regras de executor (não regredir)

- **Nunca CanvasGroup/GroupTransparency** (v0.2.2: só o contorno
  renderizava no executor do Enzo).
- Parent **PlayerGui**; sem `gethui()`/`syn.protect_gui` (v0.2.1:
  ScreenGui não renderizava no hidden GUI dele).
- Globais de executor variam: `getgenv`, `loadstring`, `HttpGet`
  sempre com feature-detection (`pcall` + checagem de tipo).
- Janela nasce visível + botão de emergência antes da montagem +
  failsafe de 1s. Nunca depender de tween de transparência para a
  UI existir.
- Root ancorado top-left: minimizar/restaurar/redimensionar mudam só
  o tamanho, nunca a posição sozinhos.
- Câmera não move ao arrastar/redimensionar/slider: `Active=true` +
  sink via `ContextActionService:BindActionAtPriority` (desvincular
  no cleanup).
- Versão visível no título, rodapé e toast de abertura: o raw do
  GitHub pode servir cache antigo por minutos; o print prova qual
  build rodou. Entregar sempre o `.txt` idêntico para colar direto.
- Loadstring fixo (não mudar):
  `loadstring(game:HttpGet("https://raw.githubusercontent.com/tiagoxt77/Bot-Scripts/main/BotUI.lua"))()`

## Checklist de regressão (antes de cada entrega)

- [ ] `python3 tests/run_mock.py` passa (6 viewports: celular
      landscape/retrato, pequeno, PC, ultrawide)
- [ ] Sem `CanvasGroup` no código executável
- [ ] Maximizar: margem ≥12px em todos os lados, título/botões
      visíveis, conteúdo ≤640px, sidebar 124–176px, flutuante some
- [ ] Restaurar: posição/tamanho exatamente os de antes
- [ ] Minimizar/voltar e redimensionar: posição não se mexe
- [ ] Girar a tela maximizado: acompanha sem colar nas bordas
- [ ] Esconder maximizado: botão flutuante volta
- [ ] BotUI.txt idêntico ao BotUI.lua; README/changelog atualizados
- [ ] Push verificado lendo de volta do GitHub (versão nova presente)
- [ ] Runtime no executor do Enzo: NOT TESTED até o print dele

## Matriz de executores (snapshot 2027-01-01)

Fontes: trackers WEAO/ScriptBlox consultados em 2027-01-01. sUNC é o
percentual de funções do padrão UNC que o executor implementa — mede
superfície de API, não qualidade de render de GUI. Status muda rápido
(update do Roblox quebra executor); tratar como foto, não garantia.

| Executor | Plataforma | sUNC | Situação no snapshot |
|---|---|---|---|
| Delta | Android + iOS | 100% / 98% | Ativo, key system. Provável executor mobile do Enzo — **não confirmado** |
| Codex | Android | 94% | Desatualizado |
| Madium / Wave / Velocity | Windows | 100% | Ativos |
| Xeno | Windows (external, keyless) | 40% | Ativo — piso de compatibilidade PC |
| Solara | Windows (external, keyless) | 59% | Ativo — piso de compatibilidade PC |
| Arceus X / Fluxus / Hydrogen / Ronix / Swift | vários | — | Não confirmados / possivelmente descontinuados |
| KRNL / Synapse X | Windows | — | Mortos (`syn.*` só aparece como alias em outros) |

Incertezas: qual executor o Enzo usa no celular (Delta é inferência,
não fato), versões exatas em uso e se os percentuais se mantêm após o
próximo update do Roblox. Por isso a regra abaixo vale para todos.

## Regras de compatibilidade (v0.4.0)

- **Zero dependência de global de executor para renderizar.** O piso
  é executor external com sUNC baixo (Xeno 40%): se a UI precisa de
  uma global para aparecer, ela não aparece lá. Parent PlayerGui,
  sem `gethui()`.
- `getgenv`/`identifyexecutor` só via `pcall` + checagem de tipo.
  `identifyexecutor` é **só diagnóstico** (print de carregamento com
  nome/versão ou "desconhecido"); nunca bifurcar comportamento por
  ele — semântica e retorno variam.
- `protect_gui`/`syn.protect_gui` **não chamar**: semântica divergente
  entre executores (em alguns move para hidden GUI que não renderiza
  aqui, em outros é no-op ou erra).
- `getgenv` ≠ `_G`: ambientes podem diferir entre execuções do mesmo
  loadstring. Cleanup é por identidade (só limpa o ambiente se ele
  ainda aponta para a própria cópia) e a gui antiga é destruída pelo
  PlayerGui mesmo se o cleanup anterior for inalcançável.
- `game:HttpGet` pode servir cache: o raw do GitHub pode atrasar
  minutos após push. O loadstring atual não força bypass de cache
  (acrescentar `, true` ao HttpGet é decisão do usuário/coordenador,
  não mudar sem instrução). Versão no título/rodapé/toast prova qual
  build rodou.
- Input com **dono único**: só o `InputObject` que começou o
  drag/resize/slider move/encerra; segundo dedo é ignorado (senão o
  sink de câmera vaza e prende para sempre). Mouse é a exceção
  (InputChanged vem como MouseMovement). Perder o foco
  (`WindowFocusReleased`) encerra arrastos e solta o sink, cujo nome
  é único por execução.
- Animações da janela têm **dono por token de geração**: só quem
  começou limpa `animating`; failsafe/abertura têm token próprio.
  Girar a tela durante animação marca pendente e reaplica ao fim.

## Limites conhecidos (sem runtime real não dá para provar/corrigir)

- Render real em cada executor (Delta/Codex/Xeno/Solara): o mock prova
  lógica/geometria, não o render. CanvasGroup já provou que render
  varia; qualquer regressão visual só o print do Enzo confirma.
- Se `getgenv` for inconsistente a ponto de o cleanup da cópia
  anterior ser inalcançável, as conexões da cópia velha podem vazar
  (a gui velha é destruída, mas handlers em UserInputService da cópia
  antiga não têm como ser desconectados de fora). Mitigado por
  guards de `closed`/identidade quando o cleanup é alcançável.
- `Tween.Completed` ao cancelar: o código assume que cancelar dispara
  Completed (comportamento do Roblox); se um ambiente não disparar, a
  thread da animação cancelada fica esperando, mas o token já foi
  invalidado e a janela não fica presa.
- Cache do HttpGet/raw: minutos de atraso possíveis após push;
  mitigado pela versão visível, não eliminado.

## Checklist de regressão v0.4.0 (além do anterior)

- [ ] `python3 tests/run_mock.py` passa (geometria 6 viewports,
      rotação em cada estado, viewport <300px, multi-touch/dono,
      slider decimal/validação, spam sem deriva, muitas abas,
      Notify nil/longo, re-execução, perfis de executor, tweens
      adiados) — inclui grep de regressão (CanvasGroup executável,
      `IgnoreGuiInset = true`, segundo retorno do GetGuiInset)
- [ ] Print de carregamento mostra executor detectado ou
      "desconhecido" e a versão v0.4.0 no título/rodapé/toast
- [ ] Dois dedos na barra de título: janela não maximiza nem prende
      a câmera; soltar um dedo não encerra o arrasto do outro
- [ ] Girar minimizado+maximizado e escondido: janela volta dentro
      da tela, título clicável
- [ ] BotUI.txt idêntico ao BotUI.lua; README/changelog atualizados
- [ ] Push verificado lendo de volta do GitHub (versão nova presente)
- [ ] Runtime no executor do Enzo: NOT TESTED até o print dele

## Dashboard do Início (v0.5.0) — APIs e fallbacks

- **Avatar:** `rbxthumb://type=AvatarHeadShot&id=<UserId>&w=150&h=150`
  direto no `ImageLabel` (zero yield; a engine carrega async) +
  `Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot,
  Enum.ThumbnailSize.Size150x150)` em `task.spawn`+`pcall` para
  confirmar a URL pronta. Tamanhos válidos do AvatarHeadShot:
  48/60/100/150/180/352/420. Falha = placeholder com a inicial.
- **Ping:** `LocalPlayer:GetNetworkPing()` retorna **segundos**
  (API oficial, Security None); validar `0 < v < 10`. Fallback
  `Stats.Network.ServerStatsItem["Data Ping"]:GetValue()` já vem em
  ms, mas é caminho interno não documentado (PluginSecurity) — só
  com a cadeia inteira em `pcall`/`FindFirstChild`. Sem os dois: "—".
- **Mapa:** `MarketplaceService:GetProductInfoAsync(game.PlaceId)`
  (o `GetProductInfo` antigo está deprecated), yields, retorna
  dicionário com `Name`; erro se o place não existir/PlaceId 0.
  Assíncrono, uma vez, retry ao reabrir a aba; fallback
  "Mapa desconhecido". Não confiar em `game.Name`.
- **FPS:** `RunService.RenderStepped(dt)` contando frames/janela
  (ignorar `dt <= 0` ou `> 1`), texto atualizado no tick de 0,25s.
  Conexão **dinâmica**: conecta só com Início visível + janela
  aberta/não minimizada; desconecta ao trocar de aba, minimizar,
  esconder, fechar e no cleanup (geração invalida tick pendente).
- **Plataforma:** `UserInputService:GetPlatform()` é
  RobloxScriptSecurity (executor elevado pode conseguir; pode vir
  spoofado) — só em `pcall`. Fallback honesto pelo input
  (`PreferredInput`/flags Touch/Keyboard/Gamepad), rotulando o
  input, não o sistema operacional. `IsTenFootInterface` é
  deprecated e a doc manda não usar para detectar console.
- **Executor:** `identifyexecutor` com fallback `getexecutorname`
  (nome antigo), sempre `pcall` + tipo; exibição no dashboard é
  diagnóstico, nunca bifurca comportamento.
- **Ícones de aba:** desenhados com Frames (`home`/`grid`/
  `settings` + genérico), nome em label separada com
  `TextScaled` + `UITextSizeConstraint` (9–13) e sidebar mínima
  148px para "Configurações" caber com o ícone.

## Checklist de regressão v0.5.0 (além dos anteriores)

- [ ] `python3 tests/run_mock.py` passa (dashboard: ícones+nomes
      nas 3 abas, perfil/mapa/FPS/ping/executor preenchidos,
      pausa ao trocar de aba/minimizar/esconder/fechar com
      RenderStepped desconectado, fallbacks sem executor/mapa/
      thumbnail/ping, executor via `getexecutorname`)
- [ ] Print do Início normal e maximizado: avatar carrega,
      apelido/@nickname/UserId, nome do mapa, FPS/ping mexendo,
      executor correto, "Configurações" sem cortar na sidebar
- [ ] BotUI.txt idêntico ao BotUI.lua; README/changelog atualizados
- [ ] Push verificado lendo de volta do GitHub (v0.5.0 presente)
- [ ] Runtime no executor do Enzo: NOT TESTED até o print dele

## Scroll touch (v0.6.0) — causa-raiz e regra

Sintoma: "horrível escrolar" no celular. Causa principal: cards
`Active=true` (`newCard`/`dashCard`) cobriam ~90% da superfície da
lista e sinkavam o gesto; a lista da página era passiva (a sidebar
já era ativa). Só gaps de 8px e faixas de 12px iniciavam o pan.
Co-causas: slider capturando no `InputBegan` com sink (faixa de
largura total sem scroll), `MouseButton1Click` sem guarda de
deslocamento (risco de toggle/aba disparar ao rolar), alças de
resize de 16px sobre a scrollbar de 3px/0.55 sem inset, botão
flutuante sobre a base da lista e abas sem overflow parecendo
travadas (Configurações não tem o que rolar — correto).

Regra (não regredir):

- **Só GuiButton é `Active` dentro de lista/sidebar.** Card, label,
  avatar, banner e filhos: `Active=false` explícito. Quem sinka o
  gesto é o `ScrollingFrame` (`Active=true`, `ScrollingEnabled`,
  `ElasticBehavior=Always`, `ScrollBarThickness=6`,
  `ScrollBarImageTransparency=0.35`,
  `VerticalScrollBarInset=Always`, `AutomaticCanvasSize=Y` como
  rede mantendo o canvas manual +24). Janela/body/pagesHolder
  `Active=true` seguram câmera/thumbstick.
- **Nunca CAS sink para scroll** (sink de Touch em prioridade alta
  pode matar o pan nativo e os botões). Sink só em drag/resize e
  slider já capturado na horizontal.
- **Clique = `Activated` + guarda** (`connectTap`: deslocamento
  ≤16px e duração ≤0.8s para Touch/MouseButton1; gamepad livre).
  Nunca manter `MouseButton1Click` junto (disparo duplo).
- **Slider com trava de direção:** nada captura/sinka no
  `InputBegan`; após 8px, `|dx|>=|dy|` captura (sink + setFromX),
  vertical rola a lista via `CanvasPosition` clampado sem mudar o
  valor (sem momentum nesse caminho); tap aplica no release.
  Dono único continua valendo.
- **Calha da scrollbar:** lista em largura total (celular) usa
  `available-14` ancorada à esquerda; bordas de resize 12px
  (canto 40px continua). Scrollbar fica fora da alça.
- **Botão flutuante só com janela escondida.** Visível, ele era
  zona morta sobre a base da lista. Esconder no celular =
  minimizar; escondida, o flutuante é o caminho de volta.
- `UpdateCanvas` ao trocar de aba/re-tap e após montar o
  dashboard (AbsoluteContentSize pode não disparar com página
  invisível). Hover de card no PC mantido via MouseEnter/Leave —
  confirmar no aparelho se o engine gateia por `Active`.
- Mock: hit-test + gesto simulado codifica a arbitragem assumida
  (passivo não sinka, pan cancela clique). Prova lógica e
  propriedades, **não** o comportamento do engine/Delta.

## Ícones (v0.6.0)

- Caixa de desenho 20×20, traço único 1.8, tudo escala por
  `size/20`; `buildIcon(holder, kind, size)` com tamanho explícito
  nos call sites (20 aba, 18 dashboard, 16 janela, 30 placeholder
  da capa). Segmentos são pills com pontas redondas; contornos são
  `UIStroke` centrado (`BorderStrokePosition=Center` em pcall).
- Recolor: ativo preto sobre branco, inativo cinza, hover claro
  (aba) / preto (botão da janela). Peças sempre `Active=false`.
- Prévia aprovada: `preview-icones.png` (local; snapshot do GitHub
  é só UTF-8, binário não vai no push).

## Capa do mapa (v0.6.0) — fontes e fallback

- Capa de verdade é só `rbxthumb://type=GameThumbnail` 768×432
  (16:9). Doc atual diz id=`game.GameId`; doc antiga/uso real diz
  `PlaceId` — tenta os dois, GameId primeiro. Em multi-place a
  capa é da experiência e o nome é do place atual (esperado).
- Fallbacks quadrados com `ScaleType=Crop`:
  `rbxassetid://<IconImageAssetId>` (do `GetProductInfoAsync`,
  0 = sem ícone) e `rbxthumb://type=GameIcon&id=<GameId>&w=150`.
  Placeholder genérico do Roblox que carrega com sucesso não dá
  para distinguir de capa real pela API — aceitar.
- IDs grandes com `string.format("%.0f", id)`, nunca `%d`.
- Detecção por tentativa com token: `PreloadAsync` (serviço
  opcional em pcall) + `IsLoaded` + timeout 7s; falha do
  PreloadAsync ganha graça de 1.5s para o IsLoaded confirmar.
  Conexão do `IsLoaded` é direta e desconectada no fim.
- Retry ao reabrir aba/mostrar/re-tap com throttle de 30s; fonte
  nova (ícone chegando depois) tenta na hora; após o throttle o
  conjunto de tentadas limpa (falha transitória pode recuperar).
- Studio/local (`PlaceId<=0` e `GameId<=0`): não tenta nenhuma
  fonte, placeholder "Sem capa (mapa local)" e nome
  "Mapa local (Studio)".
- Banner: inset 8, largura `min(card-16, 560)` centrada, altura
  `clamp(w*9/16, 92, 180)`, holder `bannerH+66`. Altura dinâmica
  por `onContentWidthChanged` chamado de `layoutPages`, com guard
  de altura **e** largura (no teto de 180 a altura não muda ao
  maximizar, mas a largura precisa acompanhar — bug pego pelo
  mock). Sem `UIAspectRatioConstraint` com `UIListLayout`.
  `UICorner` no pai não recorta filho arredondado: corner repetido
  em placeholder/imagem/degradê.

## Checklist de regressão v0.6.0 (além dos anteriores)

- [ ] `python3 tests/run_mock.py` passa (scroll/gesto, ícones,
      capa e fallbacks, auditoria retry/UTF-8, regressões
      v0.4/v0.5) — inclui grep sem `MouseButton1Click` executável
- [ ] Celular: rolar começando sobre card de perfil, avatar, capa,
      label, toggle, botão, slider (vertical rola sem mudar valor;
      horizontal ajusta), aba da sidebar e scrollbar; câmera e
      thumbstick parados; tap curto dispara uma vez só
- [ ] Normal e maximizado: capa carrega (ou placeholder honesto),
      nome legível sobre o degradê, chips sem sobrepor, ícones
      novos nas abas/dashboard/janela, "Configurações" sem cortar
- [ ] Flutuante só aparece escondido; minimizar é o esconder do
      celular; título/rodapé/toast mostram v0.6.0 (cache do raw)
- [ ] BotUI.txt idêntico ao BotUI.lua; README/changelog atualizados
- [ ] Push verificado lendo de volta do GitHub (v0.6.0 presente)
- [ ] Runtime no executor do Enzo: NOT TESTED até o print dele

## Responsivo e maximizar (v0.7.0)

- Breakpoints pelo tamanho da JANELA: Compacto W<540, Normal
  540–819, Amplo-baixo W≥820/H<460 (celular maximizado),
  Amplo-alto W≥820/H≥460 (PC maximizado). Escala
  `s=clamp(0.75*(H/360)+0.25*(W/560),0.88,1.30)` quantizada
  0,02; tokens-âncora por modo (sidebar 148/148/178/216 via
  `clamp(0.19W,148,216)`, aba 38/40/44/52, avatar 60/68/72/108).
  Largura vira coluna, não fonte gigante: altura é o limite no
  celular maximizado. Sem `UIScale` global (hit-test/scroll).
- `applyResponsive(w,h,force)` é o único caminho de layout:
  início do tween com tamanho-alvo, fim do tween forçado com
  tamanho real, resize manual quantizado por chave
  (modo|s|sidebar|grade/4|h/8). Sinal de `AbsoluteSize` durante
  tween/arrasto NÃO faz layout (A12 resolvido; mock conta sets
  de `List.Size` no tween passo a passo).
- B1 (coluna encostada à esquerda no print da v0.6.0): cache
  antigo chaveado por `min(available,640)` saturava e congelava
  a âncora esquerda quando o tween cruzava 626–640. Lista agora
  sempre centrada (âncora 0,5, offset -4 pela calha de resize),
  grade `min(pagesW-pad-padR-8, 616|884)`, layout de TODAS as
  abas (aba nova nasce no tamanho certo mesmo inativa).
- Grade: holders de linha na `UIListLayout` + posição manual;
  componentes registrados com `layout(cardW,tokens)->altura`
  (label/slider linha inteira, toggle/botão empacotam 2/linha
  no amplo; alturas refeitas a cada layout — B6). Dashboard:
  estreito empilha; amplo Perfil|Sistema + Mapa|FPS/PING.
  Cards continuam passivos (regra de scroll da v0.6.0).
- Sistema: células registradas (executor/plataforma/Bot/sessão/
  servidor/memória/resolução); estreito 6 linhas, Amplo-baixo
  2×2 linha única (sessão no perfil), Amplo-alto 2×3
  rótulo-sobre-valor com ícone. Memória via `gcinfo()` ou
  `collectgarbage("count")` em pcall (KB→MB), resolução do
  viewport; atualização 1×/s só com aba visível. Ícones só
  reconstróem quando o tamanho muda de âncora; `buildIcon`
  coleta filhos antes de destruir (mutação durante iteração).
- Bugs de maximizar corrigidos: toque na alça não desmaximiza
  (limiar 6px descontado do delta, B2); `logicalPosition`
  sincroniza no `supersedeAnim` (B3); mostrar/esconder faz snap
  da geometria do estado (B4); botões durante tween enfileiram
  a última intenção (B5); restaurar usa `fitClampPos` e não
  reescreve o salvo com limite de tela (B7); girar durante
  arrasto adia via `pendingViewport` (B8); `CanvasPosition`
  clampado + scrollbar some quando cabe (B11); chips da capa
  proporcionais, servidor some <320px (B12); sombra afina
  maximizada (fator 0,45), watermark longe dos dots, toasts
  sobem maximizado; maximizar do minimizado maximiza de
  verdade, min+max restaura, duplo-toque no canto centraliza
  (B13); margem do maximizado proporcional em viewport
  minúsculo, nunca zero (B14); teto 1140×720.
- Limites honestos: `AbsoluteSize` síncrono após set de `Size`
  não é garantido — mitigado por layout com geometria-alvo
  conhecida + layout final forçado. Mudança só de `topInset`
  sem mudança de tamanho não dispara revalidação (hipótese B14,
  sem sinal confiável). Mock não prova engine/executor real.

## Checklist de regressão v0.7.0 (além dos anteriores)

- [ ] Mock verde incl. responsivo celular/PC, B1–B8 passo a
      passo, ciclo maximizar/minimizado, sistema memória/resolução
- [ ] Celular: print normal + maximizado proporcionais (grade
      2 colunas, sem vazio à direita, sistema legível)
- [ ] Maximizar/restaurar repetido e rápido; girar maximizado;
      toque na borda maximizado não desmaximiza; arrastar desmaximiza
- [ ] Título/toast mostram v0.7.0 (cache do raw); executor no
      sistema confirma qual executor o Enzo usa
- [ ] BotUI.txt idêntico; push verificado lendo de volta
- [ ] Runtime no celular: NOT TESTED até o print dele
