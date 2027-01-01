# Bot

Projeto de script em Lua para Roblox. Etapa atual: **UI v0.8.0**.

## Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/tiagoxt77/Bot-Scripts/main/BotUI.lua"))()
```

## UI

- Tema preto e branco, sombra em camadas com queda suave
- Janela arrastável (com limite de tela) e redimensionável seguindo o cursor
- Botões de minimizar, maximizar e fechar com ícones desenhados e animação
- Clique duplo na barra de título alterna maximizar
- Animações, efeitos de hover/clique e transições entre abas
- **Responsivo de verdade (v0.7.0):** breakpoints pelo tamanho da
  janela (Compacto/Normal/Amplo-baixo/Amplo-alto) com escala
  proporcional de sidebar, abas, título, avatar, fontes e cards;
  maximizado reflui em grade de 2 colunas (Início: Perfil|Sistema e
  Mapa|FPS sobre PING; Módulos/Configurações: toggle/botão 2 por
  linha) — nada de card esticado com vazio
- Abas com ícone desenhado + nome: Início (casa), Módulos (grade),
  Configurações (engrenagem); `CreateTab("Nome", "home")` aceita ícone
- Aba **Início** é um dashboard: avatar, apelido, @nickname, UserId,
  **capa do mapa** (banner 16:9 com nome sobreposto e chips de
  servidor) + PlaceId + jogadores, FPS e ping ao vivo (com barra no
  PC maximizado), sistema em grade (executor, plataforma, Bot,
  servidor, memória Lua, resolução e sessão — sessão migra para o
  perfil no amplo; atualiza só com
  a aba visível e a janela aberta; falhas de serviço viram fallback,
  nunca erro)
- **Scroll no celular:** cards passivos e lista ativa (o gesto rola
  começando em qualquer card/avatar/label), clique só em toque curto
  sem arrasto (`Activated` com guarda), slider com trava de direção
  (vertical rola sem mudar o valor, horizontal ajusta, toque aplica
  ao soltar), scrollbar visível com calha fora da alça de resize
- **Grade maximizada (v0.8.0):** Módulos/Configurações por
  segmentos de seção, slider também empacota em 2 colunas, item
  ímpar sozinho ocupa a linha inteira (nunca meia largura com
  vazio), alturas uniformes e stretch-to-fill com teto — sem
  metade inferior vazia no maximizado
- **Configurações reais:** sombra, botão flutuante, velocidade
  das animações, transparência da janela, escala da UI
  (85–115%), notificações, centralizar (funciona maximizado),
  tamanho padrão e restaurar configurações
- **Ícones v2 (grade 24, padrão Lucide):** traço único com
  pontas/junções redondas, geometria calculada e peso óptico
  igual em 16–24px; logo "B" desenhado (sem fonte), também no
  botão flutuante; Sistema com ícones semânticos (bot, servidor,
  memória, monitor, relógio, aparelho)
- Componentes: label, note/info, botão, toggle, slider (passo
  decimal opcional) e notificações (toast que não expira com a
  janela escondida)
- Multi-touch seguro: só o dedo que começou o arrasto move/encerra;
  girar a tela funciona em qualquer estado (inclusive minimizado +
  maximizado e escondido)
- `RightShift` mostra/esconde; no celular, minimizar esconde o
  conteúdo e o botão flutuante **Bot** (só com a janela escondida,
  para não bloquear o scroll) traz de volta
- Reexecutar o loadstring limpa a cópia anterior

## Changelog

### v0.8.0

Grade maximizada refeita, configurações reais e ícones v2.

- **Grade:** segmentos por seção; packable = toggle/botão/slider/
  info; órfão ocupa a linha inteira; colunas pela largura real da
  grade (≥520 = 2); alturas uniformes por linha (bloco centrado);
  respiro antes de seção; stretch-to-fill com teto por linha
  (12/14/16/20) acaba com o vazio em tela alta/PC sem inchar o
  celular maximizado (lá rola). `item.layout` idempotente (2 passes).
- **Configurações novas reais** (sessão): botão flutuante
  liga/desliga (com aviso forçado), transparência da janela
  0–40%, escala da UI 85–115% (debounce, não muda sidebar/colunas),
  notificações liga/desliga (erro/aviso forçado continua),
  tamanho padrão e restaurar configurações; centralizar
  maximizado restaura centralizado. Módulos sem módulo falso:
  "Nenhum módulo ainda", exemplos pareados (slider decimal) e
  atalhos/uso. Componente novo `tab:AddNote`.
- **Ícones v2:** grade 24, traço 2.0 (piso físico 1.5px),
  segmento com +traço p/ ponta centrada no extremo, engrenagem
  com dentes regulares 2.5, pin tangente, restaurar com oclusão
  que acompanha o hover, novos bot/server/memory/monitor/info e
  genérico losango; logo B desenhado na titlebar e na pill
  flutuante/emergência (88×32); toast com ícone info; chips com
  ponto de status; dots de resize com hover; barras unificadas.
- **Testes:** mock com cenários grade v0.8.0 (órfão/par/seção/
  compacto) e configurações reais (cada uma muda estado), suíte
  inteira verde. Runtime no celular: aguardando print.

### v0.7.0

Maximizado proporcional: escala responsiva, grade e sistema novo.

- **Escala/breakpoints:** Compacto (W<540), Normal (540–819),
  Amplo-baixo (W≥820, H<460 — celular maximizado) e Amplo-alto
  (W≥820, H≥460 — PC maximizado). Fator de escala com peso na
  altura e clamp 0,88–1,30; tokens por modo ajustam sidebar
  (148→216), altura/ícone/fonte das abas, título e botões,
  paddings/gaps/raios, avatar (60→108), fontes, altura dos cards,
  capa do mapa e componentes. Sem `UIScale` global: layout por
  registro de componentes, aplicado no início do tween (tamanho-
  alvo), quantizado no resize manual e forçado ao fim do tween —
  nunca por frame (resíduo A12 resolvido).
- **Reflow:** no amplo o Início vira grade de 2 colunas
  (Perfil|Sistema, Mapa|FPS sobre PING com subtítulo e barra no
  PC), Módulos/Configurações empacotam toggle/botão 2 por linha
  (slider/label na linha inteira) e a sidebar do PC maximizado
  ganha card de rodapé com avatar/nome. Teto do maximizado agora
  1140×720 (acima disso a grade não cresce e só sobrava vazio).
- **Sistema do Início:** grade ícone+rótulo+valor com executor
  (nome+versão), plataforma, Bot, servidor (JobId curto), memória
  Lua (`gcinfo`/`collectgarbage` em `pcall`), resolução e sessão;
  estreito 6 linhas, Amplo-baixo 2×2, Amplo-alto 2×3. Valores com
  fallback honesto, atualização 1×/s só com a aba visível.
- **Bugs do maximizar (auditoria B1–B14):** coluna não congela
  mais encostada à esquerda (cache de layout saturado em
  `min(available, 640)`), layout final garantido ao fim do tween,
  toque puro na alça não desmaximiza (limiar de 6px), botões
  durante animação enfileiram a intenção em vez de descartar,
  mostrar maximizado restaura o tamanho final, posição lógica
  sincroniza ao interromper tween, restaurar cabe na tela sem
  encolher o tamanho salvo, girar durante arrasto adia a
  revalidação, `CanvasPosition` clampado e scrollbar some quando
  o conteúdo cabe, chips da capa proporcionais (servidor some em
  capa estreita), sombra afina maximizada, watermark/toasts fora
  do canto de resize, maximizar a partir do minimizado maximiza
  de verdade e toque duplo no canto centraliza no tamanho padrão.
- **Testes:** mock expandido (responsivo celular/PC maximizado,
  grade e tokens, sistema com memória/resolução reais no mock,
  bugs B1–B8 com tween passo a passo e contagem de layouts,
  ciclo maximizar/restaurar/minimizado repetido). Suíte inteira
  verde no mock + prévia visual conferida; runtime no celular
  **NOT TESTED** até o print maximizado/normal.

### v0.6.0

Scroll no celular, ícones novos e capa do mapa.

- **Scroll (causa-raiz):** os cards eram `Active=true` e cobriam
  ~90% da lista, sinkando o gesto de rolagem; a lista em si era
  passiva. Agora cards/labels/avatar/banner são passivos e quem
  sinka é a lista (`Active=true`, scrollbar 6px com inset e
  transparência 0.35, `ElasticBehavior=Always`,
  `AutomaticCanvasSize.Y` como rede, calha direita de 14px no
  celular e bordas de resize de 12px). Sem sink de câmera para
  scroll. Clique virou `Activated` com guarda de deslocamento
  (≤16px) e duração (≤0.8s): arrastar para rolar por cima de
  botão/toggle/aba não dispara. Slider com trava de direção:
  após 8px, horizontal ajusta (com sink), vertical rola a lista
  sem mudar o valor; toque sem arrasto aplica ao soltar. Botão
  flutuante só aparece com a janela escondida (não bloqueia mais
  a base da lista; esconder no celular = minimizar).
- **Ícones:** conjunto redesenhado (caixa 20 escalável, traço
  único 1.8): casa, grade 2×2, engrenagem de 8 dentes, batimento
  (FPS), barras de sinal (ping), pin de mapa, chip (sistema) e
  minimizar/maximizar/restaurar/fechar — tamanhos explícitos
  20 (aba) / 18 (dashboard) / 16 (janela), recolor ativo preto
  sobre branco, inativo cinza, hover claro.
- **Capa do mapa:** banner 16:9 com inset, teto de 180px de
  altura e 560px de largura, `ScaleType=Crop`, degradê com o nome
  do mapa sobreposto, chips "MAPA ATUAL" e servidor (JobId curto),
  PlaceId e jogadores abaixo. Fonte: `GameThumbnail` 768×432
  (GameId → PlaceId), fallback para ícone quadrado
  (`IconImageAssetId` → `GameIcon`) e placeholder honesto
  ("Carregando capa…" / "Sem capa disponível" / mapa local no
  Studio, sem tentar). Detecção por `PreloadAsync` + `IsLoaded` +
  timeout de 7s com token, fade-in, retry com throttle de 30s ao
  reabrir/mostrar. Altura do card acompanha a largura da coluna.
- **Auditoria v0.5.0:** timeout + throttle de retry no nome do
  mapa e no avatar, inicial do avatar em UTF-8 (acento/emoji),
  FPS não mistura valor de antes da pausa, conexão do FPS fora da
  lista global (sem vazamento), tocar na aba já ativa dispara
  retry, rótulos curtos ("Jogadores", "Bot", "Sessão"), altura de
  label estimada pela largura real da lista, `MinTextSize` 8 na
  sidebar estreita e limpezas menores.
- **Testes:** mock expandido com hit-test + gesto simulado
  (card/avatar/label/toggle/botão/slider/aba/scrollbar), auditoria
  estática de `Active` nas listas, overflow por aba, ícones
  (peças/recolor/hover) e cenários de capa (GameId, PlaceId,
  ícone, GameIcon, falha total, Studio, PreloadAsync, alturas).
  Suíte inteira verde no mock; runtime no celular **NOT TESTED**
  até o teste no aparelho.

### v0.5.0

Abas com ícone e Início de verdade.

- **Abas:** cada aba da sidebar tem ícone desenhado com Frames
  (casa/grade/engrenagem, sem glifo de fonte) + nome ao lado, ativo
  branco / inativo grafite, nome com tamanho adaptativo para
  "Configurações" não cortar. API: `CreateTab("Nome", "home")`
  (ícones `home`/`grid`/`settings`) ou `CreateTab({ Name=, Icon= })`.
- **Início (dashboard):** avatar do jogador (`rbxthumb://`
  AvatarHeadShot + `GetUserThumbnailAsync` assíncrono, placeholder
  com a inicial), apelido (`DisplayName`), `@nickname` e UserId;
  mapa atual (`GetProductInfoAsync` assíncrono com fallback
  "Mapa desconhecido"), PlaceId, jogadores no servidor e JobId
  curto; FPS e ping ao vivo com atualização 4x/s (nunca por frame);
  executor em uso (`identifyexecutor`/`getexecutorname` via
  feature-detection), plataforma, versão do Bot e tempo de sessão.
  Tudo em `pcall` com fallback honesto.
- **Sem custo escondido:** o dashboard só atualiza com a aba Início
  visível e a janela aberta — trocar de aba, minimizar, esconder ou
  fechar desconecta o `RenderStepped` e para o tick.
- Componentes de exemplo saíram do Início e foram para Módulos
  (seção "Exemplos de componentes").

### v0.4.0

Auditoria completa de geometria, input e ciclo de vida.

- **Geometria/rotação:** girar a tela funciona em todos os estados
  (normal, minimizado, maximizado, minimizado+maximizado, escondido)
  e durante animações (reaplicado ao fim); viewport pequeno (<300px)
  não estoura a margem; restaurar limita pelo espaço restante; sair
  do maximizado arrastando ancora no ponto agarrado; arrastar
  minimizado+maximizado mantém a altura do título.
- **Animações:** dono por token de geração (failsafe/abertura nunca
  limpam a animação do usuário); spam mostrar/esconder não deriva a
  janela; resize/drag durante animação assumem e cancelam o tween.
- **Input:** dono único por dedo (segundo dedo ignorado, sink de
  câmera não vaza), sink inclui botão direito e roda do mouse,
  perder o foco encerra arrastos, hover não fica preso no touch,
  toque duplo no título aceita Touch e o do canto não briga com o
  resize nem redispara no terceiro toque.
- **Componentes:** slider validado com passo decimal opcional
  (`AddSlider(..., 0.1)` ou `{ Step = 0.05, Decimals = 2 }`),
  `Set(nil)` seguro, objetos aceitam `obj.Set(v)` e `obj:Set(v)`,
  labels quebram linha com altura dinâmica, sidebar com rolagem,
  toasts cabem em tela pequena, não bloqueiam o resize,
  `Notify(nil)` não erra e mensagem longa trunca com reticências.
- **Ciclo de vida/executor:** cleanup idempotente por identidade
  (fechar+reexecutar não apaga a cópia nova), API após fechar é
  no-op, botão de emergência com toggle mínimo desde que a janela
  existe, nenhuma global de executor é necessária para renderizar
  (`getgenv`/`identifyexecutor` só via `pcall` + tipo; o segundo é
  só diagnóstico no print de carregamento).

### v0.3.5

Maximizar corrigido pela causa-raiz: o código lia o segundo retorno
do `GuiService:GetGuiInset()` (inset inferior, ~0) como altura da
topbar e usava `IgnoreGuiInset=true`, que joga a UI para baixo da
barra do Roblox. Agora a ScreenGui fica na área segura padrão
(`CoreUISafeInsets`), o maximizado tem margem de 12px e teto de
1180×800 centralizado, o conteúdo fica em coluna central de no
máximo 640px (o limite de 840px nunca limitava no celular), a
sidebar é proporcional à janela, a watermark ficou discreta, o
botão flutuante some com a janela maximizada e restaurar volta
exatamente ao tamanho/posição anteriores. Notas de executor e
checklist de regressão em `EXECUTOR_NOTES.md`; testes de geometria
em `tests/run_mock.py`.

### v0.3.4

A UI sempre aparece: botão "Bot" de emergência criado antes da
janela, ScreenGui forçado Enabled, janela Visible na criação,
failsafe de abertura que recentraliza se estiver fora da tela e
checkpoint no console ao carregar.

### v0.3.3

Tela cheia corrigida: maximizado respeita a barra do Roblox e o
conteúdo fica em coluna central (máx. 840px). Alças de redimensionar
são botões e funcionam também maximizado; arrastar a barra de título
maximizado restaura a janela. Sidebar do celular mais larga e botão
flutuante embaixo, no centro.

### v0.3.2

Minimizar/voltar nunca move a janela (só a altura muda) e sistema de
redimensionar refeito: bordas direita/inferior e canto, mínimo
340x240, indicador de tamanho ao arrastar e toque duplo no canto
volta ao tamanho padrão.

### v0.3.1

Geometria e animações refeitas: janela ancorada no canto superior
esquerdo (minimizar/restaurar/redimensionar mudam só o tamanho, a
posição não se mexe), sem easing Back nem escala na janela, sidebar
com largura fixa por tela e transições mais curtas e suaves.

### v0.3.0

Compatibilidade celular/PC/qualquer executor: arrastar, redimensionar e
slider não movem mais a câmera (Active + sink de input), janela
dimensionada pela tela (celular: máx. 500x320) e sempre dentro dela,
botão flutuante "Bot" para mostrar/esconder no celular, alvos de toque
maiores e minimizar/restaurar com clamp de tela.

### v0.2.2

Pelo print do Enzo (só o contorno da janela aparecia), o `CanvasGroup`
foi removido de toda a UI — janela, corpo, páginas, sombra e toasts
agora são `Frame` comum, e os fades não usam `GroupTransparency`.

### v0.2.1

Correção do "traço branco" ao executar: UI parentada no PlayerGui
(`gethui()` removido), janela nasce visível sem depender de tween de
transparência, failsafe de abertura, clique duplo sem `input.ClickCount`,
delta de arrastar em Vector2 e conteúdo protegido com `pcall`.

### v0.2.0

Auditoria completa do código e correção de bugs: sombra refeita em camadas,
centralização/maximizar sem vazar da tela (IgnoreGuiInset), ícones sem glifos
de fonte, ordem dos componentes garantida (LayoutOrder), gerenciador de
tweens, arrastar/redimensionar/minimizar com geometria correta, sidebar
responsiva, slider com área de clique maior, toasts com altura dinâmica e
limite de simultâneos e limpeza ao reexecutar.

### v0.1.0

Primeira versão da UI.

## Uso no Studio

Coloque `BotUI.lua` como **LocalScript** em `StarterPlayerScripts` (ou `StarterGui`) e rode o jogo.
