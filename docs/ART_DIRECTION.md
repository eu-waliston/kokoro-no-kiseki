# Direção de arte

## Referência visual

Pixel art HD top-down em 640×360, com leitura clara, personagens estilizados e arquitetura japonesa fantástica. Manter nearest-neighbor, clusters de pixels limpos e paletas regionais coerentes.

## Paleta por região

- Vila de Sakura: índigo noturno, madeira escura, rosa sakura e âmbar de lanternas.
- Floresta dos Espíritos: verdes profundos, jade, turquesa e vaga-lumes.
- Santuário Antigo: ameixa, violeta espiritual, pedra fria e luz lunar.
- Batalhas: fundos escuros em faixas, selo de energia e contraste quente/frio.

## Assets existentes

- Fundos: Vila de Sakura, Floresta dos Espíritos e Santuário Antigo.
- Personagens: Akira, Hikari, Raiden, Yume, Ancião e Mercador.
- Criaturas: Vulto-Luz, Oni e Guardião.

## Passada de apresentação v0.2

A camada scripts/visual/visual_fx.gd adiciona iluminação procedural de lanternas, vaga-lumes, partículas por região, selo espiritual, atmosfera da tela de título e campo de batalha. scripts/main.gd usa os efeitos sem alterar as regras de jogo.

A interface mantém resolução lógica de 640×360 e agora utiliza sombras tipográficas, molduras com profundidade, medidores de HP/MP, retratos nos diálogos e presença visual do grupo no combate.

## Integração do spritesheet direcional de Akira v0.9

O arquivo `assets/sprites/akira_directional.png` é uma spritesheet 4×4 com células de 48×64 px. As linhas representam, nesta ordem, frente/baixo, esquerda, direita e costas/cima. As colunas representam os quatro quadros da animação de caminhada.

- A exploração utiliza as quatro direções, com ciclo de 8 FPS enquanto Akira se desloca.
- Quando o jogador para, o primeiro quadro da direção atual é mantido como pose idle.
- No grupo de combate, Akira usa o quadro idle voltado para a direita, em direção aos inimigos.
- O desenho mantém nearest-neighbor e alinhamento pelo ponto dos pés para evitar tremor de posição.
- Os demais personagens e NPCs continuam usando seus sprites individuais até receberem folhas direcionais próprias.

## Próxima produção artística

Usar as referências visuais já definidas para evoluir em camadas, sem trocar a identidade da pixel art:
1. Tilesets modulares e cenários em parallax para vila, floresta e santuário.
2. Spritesheets direcionais para Hikari, Raiden e Yume, com o mesmo tamanho de célula e pivô nos pés.
3. Animações de combate (ataque, dano, defesa e habilidade) com telegraphing visual legível.
4. Retratos ilustrados e estados de interface para grupo, inventário, missões e loja.
5. Melhorias de legibilidade e feedback de interação sem aumentar a poluição visual.
