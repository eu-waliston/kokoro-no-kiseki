# KOKORO NO KISEKI — Game Design Document

**Versão:** 1.1 · **Status:** base de produção para a vertical slice  
**Gênero:** JRPG / fantasia japonesa · **Jogadores:** single-player · **Plataforma:** PC (Linux e Windows)  
**Visual:** pixel art HD top-down · **Combate:** turnos clássicos · **Engine:** Godot 4.3+

## 1. Visão do produto

KOKORO NO KISEKI é um RPG de fantasia ambientado em Yamatsukuni, um arquipélago fictício com referências visuais e sonoras ao Japão histórico e ao folclore japonês. O jogador acompanha Akira e seus aliados na tentativa de restaurar cinco cristais que mantêm a fronteira entre o mundo físico e o espiritual.

**High concept:** explorar vilas, florestas, templos e masmorras, formar um grupo de guerreiros e sacerdotisas, enfrentar yokais em batalhas por turnos e descobrir a verdade por trás de um selo ancestral.

### Pilares

1. **Exploração:** mapas compactos com segredos, NPCs, itens e atalhos.
2. **Estratégia:** combate de turnos legível, com fraquezas elementais, recursos e funções de grupo.
3. **Personagens:** grupo com papéis distintos, progressão por nível e técnicas individuais.
4. **Atmosfera:** pixel art, arquitetura japonesa fantástica, música original e folclore tratado com pesquisa e respeito.
5. **Narrativa:** mistério gradual, escolhas com consequências e personagens que não se limitam a arquétipos.

## 2. Público e experiência

Público-alvo: jogadores de JRPG clássico e jogos independentes de exploração. Experiência desejada: uma jornada acolhedora e contemplativa nas vilas, perigosa nas regiões selvagens e estratégica nos confrontos. A demo deve ensinar movimentação, interação, combate, inventário e missão sem depender de tutoriais longos.

## 3. Direção visual

- Perspectiva top-down em 16:9.
- Canvas lógico de 640×360, ampliado sem filtro para preservar pixel art.
- Tiles e objetos em escala modular; personagens estilizados de proporções compactas.
- Paletas por bioma: verdes e rosas na vila; verdes escuros e ciano na floresta; cinzas, violeta e dourado no santuário.
- Efeitos de luz e partículas devem enfatizar cristais, magia e eventos espirituais, sem poluir a leitura.

## 4. Universo

Yamatsukuni possui duas dimensões conectadas: o Mundo dos Vivos e o Mundo Espiritual. Cinco cristais mantêm o equilíbrio:

| Cristal | Elemento | Região | Tema |
|---|---|---|---|
| Akai | Fogo | Reino das Cinzas | força, destruição e renascimento |
| Aoi | Água | Costa das Marés | memória e transformação |
| Midori | Natureza | Floresta dos Espíritos | vida e proteção |
| Shiro | Luz | Montanhas Celestiais | verdade e conhecimento |
| Kuro | Sombra | Terras Esquecidas | morte, mistério e esquecimento |

Há mil anos, cinco guardiões selaram Kage-no-Kami, uma entidade ligada à ruptura entre as dimensões. A versão atual não determina que a entidade seja simplesmente maligna: a história verdadeira do selo será revelada nos capítulos posteriores.

## 5. Personagens

| Personagem | Papel | Estilo |
|---|---|---|
| Akira | Espadachim | dano físico, velocidade e técnicas de katana |
| Hikari | Sacerdotisa | cura, suporte e magia espiritual |
| Raiden | Ronin | resistência, dano físico e contra-ataques |
| Yume | Kitsune | magia elemental, ilusão e suporte |

Até três personagens participam de um combate. Personagens recrutados além do trio ficam em reserva. O protótipo inicia com Akira e Hikari; Raiden é recrutado no santuário e Yume como recompensa da missão secundária.

## 6. Progressão

Atributos: HP, MP, ATK, DEF, MATK, MDEF, SPD e LUK. O limite planejado é nível 40. A experiência é distribuída ao grupo; ao subir de nível, os atributos são incrementados e HP/MP são restaurados. O crescimento final deverá ser balanceado por curva de experiência e duração dos capítulos.

## 7. Combate

O combate é baseado em rodadas. Os personagens aliados agem em sequência; ao final das ações aliadas, os inimigos executam sua fase. A velocidade ordena os participantes nas expansões futuras; na vertical slice, a ordem segue a composição do grupo para manter previsibilidade.

Comandos: Ataque, Habilidade, Defender, Item, Sincronia e Fugir. Chefes não permitem fuga. O medidor de Sincronia cresce com ações e permite um ataque coletivo quando atinge 100%.

Dano físico base: `max(1, ATK × multiplicador − DEF × 0,5)`. Dano mágico usa MATK e defesa correspondente. Fraqueza aplica 1,5×; resistência aplica 0,5×. Estes valores são parâmetros iniciais e devem ser validados em testes.

## 8. Sistemas de jogo

- **Exploração:** movimentação livre, colisões, interações, transições de mapas e encontros.
- **Inventário:** itens empilháveis, consumíveis, armas, armaduras e acessórios.
- **Equipamento:** cada personagem tem slots de arma, armadura e acessório; bônus alteram atributos.
- **Missões:** estados locked, available, active e completed; objetivos e recompensas.
- **Economia:** moeda Mon; lojas para itens e equipamento.
- **Salvamento:** JSON local versionado; SaveSystem com três slots disponíveis. Interface inicial usa slot 1.
- **Áudio:** música por contexto e efeitos para interface, exploração e combate.

## 9. Estrutura narrativa

### Prólogo — O Despertar

Akira encontra um fragmento rubro após sinais de corrupção espiritual. Hikari alerta sobre o enfraquecimento dos cristais e se junta à investigação.

### Capítulo I — Cinzas do Passado

A vila de Sakura e a Floresta dos Espíritos introduzem as ameaças, o primeiro fragmento e os primeiros aliados. O Guardião do Santuário é purificado no encerramento do prólogo.

### Capítulos previstos

- II — Ecos das Marés: Costa das Marés, Nami, Grutas de Aomi e Ryujin.
- III — Vozes da Floresta: Bosque de Midori, Santuário das Raízes, Sora e o guardião ancestral do Cristal Midori.
- IV — O Último Guardião: Montanhas Celestiais, Observatório do Firmamento, Ren e a memória dos cinco guardiões do Cristal Shiro.
- V — O Coração Esquecido: Terras Esquecidas, Abismo do Esquecimento, Mio e o confronto final com Kage-no-Kami ligado ao Cristal Kuro.

A duração de 10–20 horas é meta de produto para a campanha completa. A vertical slice cobre apenas o prólogo e o primeiro arco introdutório.

## 10. Som

Instrumentação de referência: koto, shakuhachi, shamisen, taiko, cordas e texturas ambientais. A demo contém quatro faixas sintetizadas originais para vila, floresta, combate e chefe. A trilha final precisará de arranjos, mixagem e gravação/produção dedicados.

## 11. Escopo e limites

Incluído na vertical slice: vila, floresta, santuário; exploração; 4 personagens planejados (2 iniciais e 2 recrutáveis); encontros, três inimigos comuns e um chefe; combate; inventário, loja e equipamento básico; missão principal e secundária; progressão; salvamento local; música e arte de protótipo.

Fora desta entrega: campanha integral de cinco regiões, todos os capítulos, dezenas de inimigos e chefes, árvore de classes avançada, crafting complexo, dublagem, multiplayer, versões de console e DLC.

## 12. Critérios de aceitação

1. O jogo inicia no menu e permite iniciar uma campanha.
2. O jogador explora a vila, interage com Hikari e ativa a missão principal.
3. O jogador entra na floresta, coleta itens e encontra o fragmento.
4. O jogador consegue iniciar e vencer/abandonar combates comuns.
5. O jogador entra no santuário, recruta Raiden e enfrenta o Guardião.
6. O resultado da batalha altera o progresso narrativo.
7. A missão opcional concede recompensa e recruta Yume.
8. Inventário permite usar consumíveis, comprar e equipar equipamento.
9. Experiência e nível alteram atributos.
10. O salvamento pode ser gravado e restaurado.
11. A demo pode ser concluída até o encerramento do prólogo.

## 13. Indicadores de qualidade

- Fluxo principal sem bloqueios lógicos.
- Interface legível em 640×360 e ampliada.
- Meta de 60 FPS em hardware modesto.
- Nenhuma perda de progresso após salvamento válido.
- Combate concluível sem grinding excessivo.
- Arte, UI e áudio com linguagem visual coerente.
