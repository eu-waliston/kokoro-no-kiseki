# Mapa-Múndi de Yamatsukuni

## Controles
- Pressione **M** durante a exploração para abrir o mapa-múndi.
- Use WASD ou as setas para selecionar um reino.
- Pressione Enter para viajar.
- Pressione M ou Esc para voltar ao mapa local.

## Regiões
| Região | Mapa de entrada | Desbloqueio |
|---|---|---|
| Sakura | `village` | Disponível desde o início |
| Mizuhama | `mizuhama` | Missão `chapter_02_tides` revelada |
| Midori | `midori_grove` | Missão `chapter_03_midori` revelada |
| Shiro | `shiro_peak` | Missão `chapter_04_shiro` revelada |
| Kuro | `kuro_wastes` | Missão `chapter_05_kuro` revelada |

As missões precisam estar disponíveis, ativas ou concluídas. O mapa não libera regiões futuras antes que a narrativa apresente sua missão.

## Viagem
A viagem leva o grupo ao mapa de entrada da região. As áreas internas continuam sendo acessadas por portais locais e respeitam os requisitos narrativos e de itens já implementados. A posição atual do jogador seleciona automaticamente sua região ao abrir o mapa.

## Identidade visual
O mapa-múndi usa rotas, nós de região, cores temáticas e estados selados/desbloqueados. Os biomas novos ganharam detalhes procedurais próprios:
- Midori: raízes antigas, folhagem e luz orgânica.
- Shiro: arcos celestes e picos nevados.
- Kuro: fendas espirituais e energia violeta.

Os cenários iniciais de Sakura, Floresta dos Espíritos e Santuário Antigo não foram alterados.

## Sprites pendentes
Este PR não substitui spritesheets binários. Permanecem no backlog visual:
- Nami: sprite direcional e retrato próprios.
- Sora, Ren e Mio: deixar de reutilizar sprites de personagens existentes.
- Ryujin, guardiões de Midori e Shiro e Kage-no-Kami: sprites de chefe dedicados.
- Inimigos secundários de Mizuhama, Aomi, Midori, Shiro e Kuro.

Os sprites devem seguir a escala e o estilo do projeto (sprites de exploração 48×64, 4 direções × 4 frames, PNG com alpha; chefes com resolução maior e animações específicas). A produção binária será separada para revisão visual e validação de importação no Godot.

## Teste
```bash
godot --headless --path . --script tests/world_map_test.gd
```
Resultado esperado: `KOKORO_WORLD_MAP_TEST_OK`.
