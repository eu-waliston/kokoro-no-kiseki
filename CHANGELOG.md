# Changelog

## Não lançado

- V1.3: aceleração curta, corrida com Shift, deslizamento em obstáculos.
- V1.4: números de dano/cura, impacto, tremor, marcador de turno e de alvo; opção para desligar efeitos.
- V1.7: texto de diálogo progressivo.
- Correção: o final não pode mais ser acionado sem derrotar o guardião.

## 0.1.0 — Vertical Slice

- Projeto Godot 4 configurado para PC e renderer Compatibility.
- Menu principal, créditos e nova campanha.
- Vila de Sakura, Floresta dos Espíritos e Santuário Antigo.
- Movimentação top-down, colisões, NPCs, pickups e portais.
- Prólogo narrativo e missões principal/secundária.
- Recrutamento de Hikari, Raiden e Yume.
- Combate clássico, habilidades, itens, Sincronia, elementos e chefe.
- Inventário, loja, equipamentos, experiência e níveis.
- Salvamento local JSON versionado.
- Pixel art original de protótipo e quatro músicas sintetizadas.
- README, GDD, arquitetura, requisitos, roadmap e plano de testes.


## Correção de compatibilidade Godot 4.8

- Removida a dependência do registro global `class_name GameDatabase`; os consumidores agora usam `preload()` explícito.
- Tipadas explicitamente as estruturas `Dictionary`, `Array`, `int` e `float` afetadas por inferência de `Variant`.
- Expandido o smoke test para exercitar também a execução de habilidades e o consumo de MP.
- Mantida a compatibilidade declarada com projetos Godot 4.3 ou superior.
