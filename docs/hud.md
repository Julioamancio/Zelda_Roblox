# Especificação do HUD

O HUD segue uma estética legível e performática, com elementos essenciais do gameplay:

## Elementos iniciais
- Vida (HP): exibida como barra proporcional (unidades de coração). Cada coração possui 2 unidades.
- Magia (MP): barra proporcional.
- Rupees: contador numérico com ícone/emoji placeholder.

## Atualização de estado
- O servidor define atributos no `Player` e o cliente escuta `GetAttributeChangedSignal` para atualizar a UI em tempo real.
- A lógica usa `Attributes` para minimizar latência e evitar acoplamento com `leaderstats`. `leaderstats` é opcional para debug.

## Arquitetura
- **Server** (`ServerScriptService`): inicializa e atualiza atributos. Pode simular mudanças para validação do HUD.
- **Client** (`StarterPlayerScripts`): cria `ScreenGui` e elementos de UI via código. Atualiza conforme atributos do jogador.

## Estilo e posicionamento
- Top-left: agrupamento da barra de vida, barra de magia e rupees.
- Cores e layout propositalmente simples para focar em funcionalidade. Personalização posterior (sprites, tipografia) será adicionada.

## Evoluções planejadas
- Ícones de coração (cheio/meio/vazio) e animações de ganho/perda.
- Efeitos visuais discretos (brilho, tremor) em eventos de dano/uso de magia.
- Slots de item equipável e indicador de ação contextual.
- Modo acessibilidade (alto contraste e escalonamento de UI).