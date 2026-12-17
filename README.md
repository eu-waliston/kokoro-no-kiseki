# KOKORO NO KISEKI

**心の奇跡 · O Milagre do Coração**

<img width="1286" height="730" alt="image" src="https://github.com/user-attachments/assets/d970e19f-6c93-4daf-935c-2861f1831b39" />

Um JRPG independente de fantasia japonesa, com exploração top-down em pixel art e combate clássico por turnos. Esta entrega contém uma **vertical slice jogável**: prólogo narrativo, vila inicial, floresta, santuário, personagens recrutáveis, inimigos, chefe, itens, loja, missões, progressão, música original sintetizada e salvamento local.

> O escopo planejado para o produto final é de 10–20 horas. Esta versão entrega o núcleo jogável e o primeiro arco narrativo, não os cinco capítulos completos nem a quantidade de conteúdo de um RPG comercial final.

## Requisitos

- Godot Engine **4.3 ou superior** (renderizador Compatibility / GL).
- Windows ou Linux.
- Teclado.
- Aproximadamente 100 MB livres para o projeto e importação dos recursos.

## Executar

1. Extraia o projeto.
2. Abra o Godot Project Manager.
3. Clique em **Importar** e selecione `project.godot`.
4. Abra o projeto e pressione **F6** para executar a cena principal ou **F5** para executar o projeto.

Também é possível executar pelo terminal:

```bash
godot --path .
```

Em algumas distribuições o executável pode se chamar `godot4`:

```bash
godot4 --path .
```

## Controles

| Tecla | Ação |
|---|---|
| WASD / Setas | Movimentar |
| E / Enter | Interagir / confirmar / avançar diálogo |
| I | Inventário |
| Q | Diário de missões |
| C | Grupo e personagens |
| Esc | Menu / voltar |
| F5 | Salvar no slot 1 |
| F9 | Carregar slot 1 |
| Setas / WASD em combate | Navegar nos comandos |
| A / D em combate | Trocar alvo |

No menu de grupo, selecione um personagem e pressione Enter para abrir o inventário direcionado a ele. Consumíveis são usados no personagem selecionado; armas, armaduras e acessórios podem ser equipados nele.

## Fluxo principal da demo

1. Inicie uma nova jornada e avance o prólogo.
2. Fale com Hikari na Vila de Sakura para ativar a missão principal.
3. Converse com o Ancião para aceitar a missão opcional das Ervas Sagradas.
4. Explore a Floresta dos Espíritos. Colete as ervas, enfrente encontros e interaja com o fragmento rubro.
5. Entre no Santuário Antigo, liberte Raiden e avance até o altar para enfrentar o Guardião.
6. Volte à vila e converse com Hikari para concluir o prólogo.

A missão das ervas recompensa o grupo com Mon, poções e o recrutamento de Yume. A missão principal abre o caminho ao santuário.

## Estrutura

```text
assets/                 Pixel art, fundos e áudio original
scenes/main.tscn        Cena principal
scripts/main.gd         Loop do jogo, exploração, interface e fluxo narrativo
scripts/data/           Banco de dados de personagens, inimigos, itens e habilidades
scripts/systems/        Combate, inventário, missões e salvamento
docs/                   GDD, arquitetura, requisitos e notas dos módulos
tests/                  Smoke test para executar no Godot
```

## Evolução gráfica v0.2

A passada visual adiciona efeitos ambientais procedurais, iluminação de lanternas, vaga-lumes, partículas de sakura, selo espiritual animado, HUD com medidores de HP/MP, retratos nos diálogos e maior presença visual do grupo em batalha. Detalhes em docs/VISUAL_UPGRADE_V0.2.md.

## Arquitetura

- **GameDatabase**: dados-base e definições de jogo.
- **CombatSystem**: iniciativa, turnos, ações, dano, fraquezas e resultado da batalha.
- **InventorySystem**: itens, quantidades, compra, consumo e equipamento.
- **QuestSystem**: estados, progresso e persistência das missões.
- **SaveSystem**: gravação JSON versionada em `user://saves/slot_1.json`.
- **Main**: cena e orquestração da experiência de jogo.

Os dados do jogador são mantidos em Dictionaries/Arrays e serializados para JSON. O conteúdo está separado da lógica sempre que possível, permitindo expandir personagens, habilidades, itens e inimigos sem reescrever o loop principal.

## Salvamento

O jogo salva localmente no diretório de dados do usuário do Godot. `SaveSystem` suporta três slots; os atalhos e a interface desta vertical slice estão ligados ao slot 1. O arquivo é versionado e validado antes de ser carregado.

## Áudio e arte

Os fundos e sprites desta entrega foram criados como placeholders originais em pixel art. As quatro trilhas WAV são composições sintetizadas originais para o protótipo, com timbres de pluck/pad inspirados em escalas pentatônicas. São material de produção inicial, não uma trilha orquestral final.

## Testes automatizados

Com Godot instalado:

```bash
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/character_sprite_test.gd
```

A versão v0.9 integra o spritesheet direcional 4×4 de Akira em `assets/sprites/akira_directional.png`, com caminhada animada nas quatro direções e pose voltada aos inimigos no combate. Consulte `docs/VISUAL_GAMEPLAY_ROADMAP.md` para as próximas etapas visuais.

## Limitações conhecidas desta entrega

- É uma vertical slice com prólogo e uma dungeon; os cinco reinos estão descritos no GDD, mas ainda não foram construídos como níveis jogáveis.
- A expansão dos Capítulos III–V usa cenários procedurais e sprites provisórios reutilizados; arte final, puzzles elaborados, cutscenes e balanceamento de campanha ainda precisam de produção e validação.
- A geração de builds exportadas depende dos templates de exportação instalados no Godot. O projeto-fonte está pronto para ser aberto e exportado no editor.
- O balanceamento e a compatibilidade precisam de uma execução no Godot 4.3+ em ambiente de destino; este ambiente de criação não possui o executável Godot para validação em runtime.

## Licença e autoria

Projeto autoral provisoriamente identificado como KOKORO NO KISEKI. Antes de uma distribuição pública, escolha uma licença, defina créditos finais e revise direitos de todos os recursos adicionados futuramente.

## Correção para Godot 4.8

Se você recebeu `Identifier "GameDatabase" not declared`, use esta revisão do projeto. Os sistemas agora carregam o banco de dados por `preload()` local, sem depender do cache de classes globais do editor. Também foram tipadas explicitamente variáveis que antes podiam disparar warnings de inferência de `Variant` como erros.

Execute a validação com:

```bash
godot --headless --path . --script tests/smoke_test.gd
```

O teste cobre inicialização do banco, inventário, compra, equipamento, combate básico, habilidade com consumo de MP e salvamento.


## Etapa 05 — Capítulos III, IV e V

A expansão adiciona Bosque de Midori e Santuário das Raízes, Montanhas Celestiais e Observatório do Firmamento, além de Terras Esquecidas e Abismo do Esquecimento. Inclui Sora, Ren e Mio como companheiros recrutáveis, novos encontros, três guardiões e o confronto final com Kage-no-Kami. Consulte `docs/ETAPA_05_CAPITULOS_III_V.md`.

Validação da expansão:

```bash
godot --headless --path . --script tests/chapter_expansion_test.gd
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/big_fix_regression_test.gd
```


## Etapa 06 — Polimento final

A etapa final adiciona trilha sonora procedural original, efeitos sonoros de interface e combate, ambiências visuais por bioma e ajustes de balanceamento. O dano mágico considera MDEF e os picos de dano dos chefes foram suavizados. A trilha pode ser ligada/desligada no menu de pausa. Consulte [docs/ETAPA_06_POLIMENTO_FINAL.md](docs/ETAPA_06_POLIMENTO_FINAL.md).

Validação:

```bash
godot --headless --path . --script tests/final_polish_test.gd
godot --headless --path . --script tests/chapter_expansion_test.gd
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/big_fix_regression_test.gd
```


## Direção de arte e assets

O pipeline visual, inventário dos assets existentes, especificações de spritesheets e ordem de produção por capítulo estão documentados em [docs/ASSET_PIPELINE.md](docs/ASSET_PIPELINE.md). O primeiro pacote visual planejado cobre Porto de Mizuhama, Grutas de Aomi, Santuário Submerso, Nami e Ryujin.


## Mapa-múndi e viagem entre reinos

Pressione **M** durante a exploração para abrir o mapa de Yamatsukuni. As regiões são reveladas conforme as missões principais avançam; use WASD/setas e Enter para viajar. Consulte [docs/WORLD_MAP_AND_TRAVEL.md](docs/WORLD_MAP_AND_TRAVEL.md) para regras de desbloqueio e backlog de sprites.
