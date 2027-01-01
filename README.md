# Bot

Projeto de script em Lua para Roblox. Etapa atual: **UI v0.3.4**.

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
- Sidebar responsiva em janelas estreitas
- Abas: Início, Módulos, Configurações
- Componentes: label, botão, toggle, slider e notificações (toast)
- `RightShift` ou o botão flutuante **Bot** mostra/esconde a janela
- Reexecutar o loadstring limpa a cópia anterior

## Changelog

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
