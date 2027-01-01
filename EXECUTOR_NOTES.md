# Bot — notas de Luau/executor e checklist de regressão

Pesquisa de 2027-01-01 (v0.3.5). Fontes: documentação oficial do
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
