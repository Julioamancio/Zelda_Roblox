# Zelda: Protótipo de HUD (Roblox)

Este repositório contém um protótipo de HUD com:
- Vida em corações vermelhos (com meio coração quando necessário)
- Mana em uma bolha azul (nível de água baixando)
- Stamina em barra vertical amarela

Arquitetura client/server usando `Attributes` no `Player`.

## Conteúdo
- `src/Client/HUD.client.lua`: HUD (corações, bolha de mana, barra de stamina).
- `src/Server/Stats.server.lua`: atributos (vida, mana, stamina, rupees) e simulação.
- `docs/hud.md`: especificação e diretrizes do HUD.

## Como testar
1. Com Rojo rodando (`rojo serve`), conecte o plugin no Studio em `localhost:34872`.
2. Ao conectar, os scripts entram em:
   - `ServerScriptService/Stats`
   - `StarterPlayer/StarterPlayerScripts/HUD`
3. Clique em `Play` (solo):
   - Vida aparece como uma fila de corações; meio coração quando aplicável.
   - Mana mostra a bolha com nível de água.
   - Stamina é a barra vertical amarela.

## Atributos usados
- `MaxHeartUnits` (2 unidades por coração), `HeartUnits`
- `MaxMagic`, `Magic`
- `MaxStamina`, `Stamina`
- `Rupees`

### Observação
O servidor possui um loop de simulação (incremento de rupees, consumo de mana/vida e oscilação de stamina) para demonstrar o HUD atualizando. Remova em produção.

## Próximos passos
- Sprites dedicados para corações (cheio/meio/vazio) e efeitos.
- Efeito de ondulação na bolha de mana.
- Regeneração de stamina baseada em estado do jogador.