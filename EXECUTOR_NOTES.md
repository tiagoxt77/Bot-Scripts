# Bot — notas de Luau/executor e checklist de regressão

Pesquisa de 2027-01-01 (v0.3.5; matriz de executores e auditoria na v0.4.0; dashboard na v0.5.0). Fontes: documentação oficial do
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
  esconder ou restaurar.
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
