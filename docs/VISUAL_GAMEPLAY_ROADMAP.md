# Polimento visual e gameplay — próximas etapas

## Entrega v0.9 — Akira direcional

- Integrar a spritesheet 4×4 do Akira ao jogo.
- Animar caminhada com quatro quadros e oito FPS.
- Respeitar as quatro direções na exploração.
- Exibir Akira voltado para os inimigos no layout de combate.
- Manter o sprite estático original como fallback caso a spritesheet não carregue.
- Adicionar teste isolado para mapeamento de frames e direções.

## Próximas entregas

### v1.0 — Mundo mais rico
- Substituir blocos e formas provisórias por tilesets modulares coerentes com as referências.
- Separar planos de fundo, elementos de cenário e objetos de primeiro plano.
- Adicionar pequenos elementos interativos (baús, pontos de coleta e objetos de lore) sem alterar o fluxo principal.

### v1.1 — Grupo animado
- Produzir spritesheets no mesmo padrão para Hikari, Raiden e Yume.
- Criar estados idle, caminhada e reação.
- Preservar escala, pivô nos pés e paletas de cada personagem.

### v1.2 — Combate expressivo
- Adicionar telegraphing, antecipação e impacto aos ataques.
- Diferenciar visualmente dano físico, cura e habilidades espirituais.
- Dar feedback de turno e alvo sem esconder HP, MP ou opções.

### v1.3 — Interface e apresentação
- Alinhar HUD, inventário, diário, grupo e loja à direção visual das referências.
- Melhorar navegação por teclado, foco visível e feedback das ações.
- Refinar transições e estados de diálogo.

## Restrições de produção

- Manter viewport lógica 640×360 e renderizador Compatibility.
- Preservar sistemas de combate, inventário, missões e salvamento já existentes.
- Evitar introduzir dependências de plugins ou assets externos sem necessidade.
- Validar no Godot antes de integrar em main.
