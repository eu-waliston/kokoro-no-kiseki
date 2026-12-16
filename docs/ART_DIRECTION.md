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

## Próxima produção artística

Os assets atuais ainda são protótipos estáticos. A evolução seguinte deve priorizar tilesets modulares, spritesheets direcionais (idle/walk/attack/hurt), retratos ilustrados, variações de inimigos e cenários em camadas para parallax. Padronizar pivô nos pés, escala e contorno antes de produzir animações adicionais.
