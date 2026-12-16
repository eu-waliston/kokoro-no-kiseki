# Arquitetura técnica

## Princípios

- Separar definições de conteúdo da lógica dos sistemas.
- Manter sistemas de domínio como classes `RefCounted` reutilizáveis.
- Reservar `main.gd` para coordenação da cena, entrada, desenho e fluxo de alto nível.
- Usar `user://` para dados persistentes; nunca gravar saves dentro de `res://`.
- Evitar dependências de rede: a experiência single-player é local/offline.

## Componentes

| Componente | Arquivo | Responsabilidade |
|---|---|---|
| Main | `scripts/main.gd` | estados, mundo, controles, HUD, narrativa e integração |
| GameDatabase | `scripts/data/game_database.gd` | templates de personagens, inimigos, itens, habilidades e loja |
| CombatSystem | `scripts/systems/combat_system.gd` | turnos, ações, dano, inimigos, log e resultado |
| InventorySystem | `scripts/systems/inventory_system.gd` | quantidades, compra, consumo, equipamento e serialização |
| QuestSystem | `scripts/systems/quest_system.gd` | estados e progresso de missões |
| SaveSystem | `scripts/systems/save_system.gd` | JSON versionado, slots e validação básica |

## Fluxo principal

`Main` cria os sistemas em `_ready()`. `GameDatabase` fornece cópias dos templates. `Main` mantém o estado da campanha e passa referências de personagens ao `CombatSystem`; `InventorySystem` e `QuestSystem` alteram seus próprios dados e fornecem métodos de serialização. `SaveSystem` recebe um snapshot composto e o grava em JSON.

## Persistência

O save armazena `save_version`, data, party, inventory, quests, mapa, posição, flags narrativas, herb pickups restantes e tempo de jogo. Ao carregar, o jogo reconstrói as classes de sistema e restaura os dados. Alterações futuras no formato devem incrementar `SAVE_VERSION` e adicionar uma rotina de migração.

## Renderização

A cena principal usa `Node2D` e desenho 2D por CanvasItem. O viewport lógico é 640×360. Fundos e sprites são texturas PNG nearest-neighbor. A UI é desenhada no mesmo canvas para reduzir o número de cenas na vertical slice; para expansão, recomenda-se migrar menus e HUD para cenas `Control` reutilizáveis.

## Decisões futuras

- Migrar dados de Dictionaries para Resources tipados à medida que o conteúdo crescer.
- Extrair `WorldController`, `DialogueController` e `UIController` de `main.gd` quando houver mais mapas e cenas.
- Adicionar testes de integração para batalha, progressão, inventário e migração de saves.
- Criar uma ferramenta/editor de dados para reduzir edição manual de conteúdo.
