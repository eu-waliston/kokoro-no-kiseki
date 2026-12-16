# Etapa 02 — Refatoração do Mundo

## Objetivo
Separar dados de mapas, regras de eventos e progressão de capítulos do controlador principal, preservando a vertical slice e o formato de mundo 2D atual.

## Arquitetura
- `WorldMapSystem`: catálogo externo em `data/maps/*.json`, colisões, NPCs, música, portais e pontos de entrada.
- `WorldEventSystem`: validação de condições e registro de eventos de execução única.
- `WorldTransitionSystem`: fade-out/fade-in, bloqueio de transições simultâneas e callback de troca.
- `ChapterSystem`: capítulo atual, objetivos narrativos e capítulos concluídos.
- `Main`: orquestra sistemas e renderização; não deve conter definições específicas de cada mapa.

## Contrato dos mapas
Cada JSON declara `id`, `name`, `background`, `music`, `obstacles`, `npcs` e `portals`. Portais possuem área de ativação, mapa de destino e coordenada de spawn; podem declarar uma flag necessária e mensagem de bloqueio.

## Transições
A troca de mapa deve congelar o movimento, aplicar fade-out, trocar mapa e ponto de entrada, zerar velocidade e encontros pendentes, atualizar música e aplicar fade-in.

## Eventos
Eventos são identificados por ID, validam mapa/flags/estado da campanha e podem ser marcados como executados. O conteúdo narrativo permanece no controlador enquanto migra gradualmente para dados.

## Capítulos
O capítulo e a lista de capítulos concluídos são persistidos no save. Missões continuam sendo objetivos menores dentro do capítulo.

## Compatibilidade
Os campos novos do save são opcionais na leitura, portanto saves anteriores continuam carregando com o capítulo Prólogo e eventos não registrados.

## Testes

Execute no Godot 4.x:

```bash
godot --headless --path . --script tests/world_refactor_test.gd
```

Resultado esperado: `KOKORO_WORLD_REFACTOR_OK`.
