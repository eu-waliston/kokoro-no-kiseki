# Kokoro no Kiseki — Asset Pipeline e Direção de Arte

## Objetivo

Consolidar uma identidade visual consistente para todos os capítulos antes de substituir ou adicionar recursos nos mapas. A integração será incremental, sem alterar os sistemas de combate, progressão, eventos ou salvamento já estabilizados.

## Auditoria do repositório (main)

### Cenários existentes
- Fundos disponíveis: `assets/backgrounds/village.png`, `forest.png` e `shrine.png`.
- O gerador atual `assets/tools/generate_backgrounds.py` produz imagens em pixel art de 640×360, desenhadas em 320×180 e ampliadas com nearest-neighbor.
- Os mapas do Capítulo II e dos três reinos finais já existem em `data/maps/`, mas os campos `background` estão vazios.
- Props existentes estão catalogados em `assets/props/index.json` para village, forest e shrine.

### Personagens existentes
- Sprites base: Akira, Hikari, Raiden, Yume, Elder e Merchant.
- Sprites direcionais 4×4 disponíveis para Akira, Hikari, Raiden, Yume, Elder e Merchant.
- O gerador `assets/tools/generate_sprites.py` define células de 48×64 px, quatro direções e quatro frames por direção.
- Nami já existe nos dados do jogo como Oráculo das Marés, mas ainda não possui sprites próprios. Sora, Ren e Mio também reutilizam sprites de outros personagens e precisam de identidade visual própria antes de serem apresentados como personagens distintos.

### Inimigos e chefes
- Sprites atuais incluem Guardian, Oni e Wisp.
- O banco de dados já contém inimigos e chefes específicos de Mizuhama/Aomi, Midori, Shiro e Kuro, mas ainda faltam sprites dedicados para boa parte deles, incluindo Ryujin e Kage-no-Kami.

## Direção de arte recomendada

- Gênero visual: JRPG japonês de fantasia, pixel art 2D top-down.
- Resolução lógica do jogo: 640×360.
- Cenários: composição em camadas, leitura clara de caminhos, áreas navegáveis e pontos de interesse; paleta própria por região.
- Personagens: proporções consistentes, silhueta legível, contorno e escala iguais aos sprites existentes.
- Animação de exploração: spritesheets 4 direções × 4 frames, células 48×64 px, PNG RGBA transparente.
- Chefes: sprites maiores, silhueta distinta, poses de idle/ataque/dano/derrota e transparência real.
- Não misturar pixel art com ilustrações vetoriais, 3D renderizado ou sprites com escalas diferentes.
- Não usar spritesheets com texto, molduras, marca d'água ou fundos embutidos.

## Ordem de produção

### Pacote 01 — Capítulo II (prioridade)
1. Porto de Mizuhama: cenário, água, cais, barcos, casas e props.
2. Grutas de Aomi: rochas, cristais, passagens e iluminação.
3. Santuário Submerso: arquitetura, ruínas, colunas e elementos aquáticos.
4. Nami: sprite direcional próprio, retrato e animações de combate.
5. Ryujin: sprite de chefe, poses de combate e efeitos associados.

### Pacote 02 — Capítulos III, IV e V
1. Bosque de Midori e Santuário das Raízes; Sora e guardião de Midori.
2. Montanhas Celestiais e Observatório; Ren e guardião de Shiro.
3. Terras Esquecidas e Abismo; Mio, inimigos de Kuro e Kage-no-Kami.

### Pacote 03 — Revisão de elenco e consistência
- Atualizar sprites de NPCs e inimigos secundários.
- Revisar retratos, animações, sombras, escala e paleta.
- Garantir que os recursos tenham licença compatível e registrar a origem de cada asset.

## Convenções de arquivos

- Cenários: `assets/backgrounds/<map_id>.png`.
- Props: `assets/props/<biome>_<name>.png`, com registro em `assets/props/index.json`.
- Personagens: `assets/sprites/<character_id>_directional.png` e `<character_id>.png`.
- Chefes: `assets/sprites/bosses/<boss_id>.png` (e spritesheet separado quando houver animação).
- Retratos: `assets/portraits/<character_id>.png`.
- Efeitos: `assets/vfx/<effect_id>.png`.
- Usar nomes em snake_case, PNG, transparência quando aplicável e sem espaços.

## Critérios de aceite por asset

- Resolução e escala documentadas.
- Transparência correta em sprites.
- Paleta e contorno compatíveis com o projeto.
- Sem artefatos, texto ou marca d'água.
- Origem/licença registradas.
- Arquivo importado pelo Godot sem erro.
- Testado em cena real, não apenas visualizado isoladamente.

## Critérios de aceite por mapa

- Background associado ao mapa no JSON.
- Props e obstáculos alinhados às áreas navegáveis.
- Colisões e portais preservados.
- Jogador e NPCs com escala consistente.
- Câmera, limites e transições validados em 640×360.
- Captura de tela de validação adicionada ao PR.

## Fluxo de trabalho

1. Produzir ou selecionar o asset original.
2. Revisar visualmente e conferir licença.
3. Importar para a pasta padronizada.
4. Atualizar JSON do mapa e/ou catálogo de sprites.
5. Abrir o projeto no Godot e validar a importação.
6. Testar navegação, colisões, animações e combate.
7. Abrir PR por pacote temático, mantendo mudanças pequenas e revisáveis.

## Fora do escopo desta etapa

Não substituir todos os assets de uma vez, não alterar o balanceamento e não reescrever os sistemas centrais. Primeiro fechar o pacote visual de Mizuhama/Aomi com Nami e Ryujin; depois avançar para os demais reinos.
