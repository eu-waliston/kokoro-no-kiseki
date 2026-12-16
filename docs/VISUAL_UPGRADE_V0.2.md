# Evolução gráfica v0.2

## Objetivo

Elevar a leitura visual da vertical slice sem alterar regras de exploração, combate, progressão ou salvamento.

## Implementação

- Efeitos procedurais reutilizáveis para vila, floresta, santuário, título e batalha.
- Lanterna com pulsação, vaga-lumes, partículas ambientais e selo espiritual animado.
- Tela de título com lua, montanhas em camadas, torii e partículas de sakura.
- Sprites com flutuação sutil, sombras de contato e placas de nome.
- HUD com medidores de HP/MP e objetivo separado.
- Diálogos com retrato do interlocutor e moldura aprimorada.
- Presença dos integrantes do grupo no campo de batalha, com plataformas/sombras e barras de vida inimigas.

## Compatibilidade

Os efeitos são desenhados em código e usam CanvasItem, mantendo a resolução lógica de 640×360 e o renderer Compatibility. Nenhum sistema de combate, inventário, missão ou salvamento foi reescrito.

## Limites

Esta passada melhora atmosfera, feedback e hierarquia visual, mas não substitui uma produção completa de spritesheets direcionais, tilesets em atlas, retratos finais e fundos em camadas. Esses itens devem compor a próxima fase de arte.

## Validação local

1. Abrir o projeto no Godot 4.8.
2. Executar o projeto e verificar título, vila, floresta e santuário.
3. Conferir movimento, colisão, diálogos e menus.
4. Iniciar batalha comum e batalha de chefe.
5. Executar o smoke test atual.
6. Confirmar que os saves continuam carregando.
