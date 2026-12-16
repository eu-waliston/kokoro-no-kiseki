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
| WorldMapSystem | `scripts/systems/world_map_system.gd` | catálogo de mapas, colisões, NPCs, portais e música |
| WorldEventSystem | `scripts/systems/world_event_system.gd` | condições e registro de eventos de mundo |
| ChapterSystem | `scripts/systems/chapter_system.gd` | capítulo atual e histórico narrativo |
| WorldTransitionSystem | `scripts/systems/world_transition_system.gd` | fade e sincronização da troca de mapas |

## Fluxo principal

`Main` cria os sistemas em `_ready()`. `WorldMapSystem` carrega as definições JSON em `data/maps/`; `WorldEventSystem` valida eventos por contexto; `ChapterSystem` mantém o progresso narrativo. `WorldTransitionSystem` executa o fade e chama a troca do mapa no ponto central da animação. `GameDatabase` fornece cópias dos templates. `Main` mantém o estado da campanha e passa referências de personagens ao `CombatSystem`; `InventorySystem` e `QuestSystem` alteram seus próprios dados e fornecem métodos de serialização. `SaveSystem` recebe um snapshot composto e o grava em JSON.

## Persistência

O save armazena `save_version`, data, party, inventory, quests, mapa, posição, flags narrativas, eventos executados, capítulo atual, herb pickups restantes e tempo de jogo. Ao carregar, o jogo reconstrói as classes de sistema e restaura os dados. Alterações futuras no formato devem incrementar `SAVE_VERSION` e adicionar uma rotina de migração.

## Renderização

A cena principal usa `Node2D` e desenho 2D por CanvasItem. O viewport lógico é 640×360. Fundos e sprites são texturas PNG nearest-neighbor. A UI é desenhada no mesmo canvas para reduzir o número de cenas na vertical slice; para expansão, recomenda-se migrar menus e HUD para cenas `Control` reutilizáveis.

## Decisões futuras

- Migrar dados de Dictionaries para Resources tipados à medida que o conteúdo crescer.
- Extrair `WorldController`, `DialogueController` e `UIController` de `main.gd` quando houver mais mapas e cenas.
- Adicionar testes de integração para batalha, progressão, inventário e migração de saves.
- Criar uma ferramenta/editor de dados para reduzir edição manual de conteúdo.


## Mundo modular

As definições de Vila de Sakura, Floresta dos Espíritos e Santuário Antigo vivem em `data/maps/*.json`. Cada arquivo declara fundo, música, obstáculos, NPCs e portais. O controlador consulta o catálogo em vez de manter essas definições em condicionais. Transições usam fade, bloqueiam movimento durante a troca e atualizam spawn, encontros e trilha. Os novos campos de eventos/capítulos são opcionais para compatibilidade com saves anteriores.

## Capítulo II

O Capítulo II adiciona Porto de Mizuhama, Grutas de Aomi e Santuário Submerso ao catálogo de mapas. Nami é adicionada à base de personagens, e Ryujin à base de inimigos. O progresso do capítulo é controlado pelo estado da campanha e persistido no save; a missão do capítulo é incorporada a saves anteriores durante a desserialização.

## Sistemas de progressão adicionais

- `BestiarySystem` registra encontros e derrotas e persiste o catálogo descoberto.
- `CampSystem` controla locais seguros, custo de descanso e contagem de descansos.
- As missões secundárias de Mizuhama e Aomi são integradas ao `QuestSystem` e migradas para saves antigos.

## Capítulos III–V

O catálogo JSON agora inclui Bosque de Midori, Santuário das Raízes, Montanhas Celestiais, Observatório do Firmamento, Terras Esquecidas e Abismo do Esquecimento. O ChapterSystem reconhece os três capítulos finais; QuestSystem adiciona suas missões sem descartar dados de saves antigos. Os itens-chave de cada região são persistidos no inventário e usados como condições de abertura dos portais. Os novos companheiros, inimigos, chefes, habilidades e relíquias ficam no GameDatabase. Os cenários de novos biomas são desenhados proceduralmente no canvas lógico de 640×360, sem exigir arquivos de imagem externos.
