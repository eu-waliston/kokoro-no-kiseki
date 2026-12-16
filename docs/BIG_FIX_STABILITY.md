# Big Fix — Estabilidade de sistemas centrais

## Escopo

Esta correção consolida falhas de integridade e fluxo identificadas na revisão estática da versão integrada em `main`.

## Correções

- Corrige dois trechos de GDScript concatenados que quebravam os blocos de combate e diálogo.
- Salvamentos passam a ser gravados em arquivo temporário e promovidos após flush.
- A versão anterior válida do slot é mantida como `.bak`; se o arquivo principal estiver corrompido, o carregamento tenta recuperar a cópia.
- Slots inválidos e payloads vazios são rejeitados.
- `has_save` verifica se o conteúdo pode ser carregado, em vez de apenas verificar se o arquivo existe.
- Equipar novamente o mesmo item não duplica bônus de atributos.
- O inventário não descarta silenciosamente o equipamento substituído quando não há espaço.
- Bônus antigos são removidos antes da aplicação do novo equipamento.
- Itens de batalha sem efeito ou usados em aliados incapacitados são rejeitados sem avançar o turno.
- O item de batalha só é removido do inventário depois que a ação é aceita.
- Um combate iniciado sem personagens vivos termina como derrota, sem deixar um estado de turno inválido.

## Testes adicionados

Executar no Godot 4.x:

```bash
godot --headless --path . --script tests/big_fix_regression_test.gd
```

Resultado esperado: `KOKORO_BIG_FIX_REGRESSION_OK`.

Executar também a suíte existente:

```bash
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/character_sprite_test.gd
```

## Checklist manual

- [ ] Abrir o projeto e confirmar que não há erros de parsing.
- [ ] Iniciar uma nova jornada e avançar todos os diálogos do prólogo.
- [ ] Iniciar combate, usar ataque, habilidade, defesa, item e fuga.
- [ ] Tentar usar poção com HP/MP completos e confirmar que ela não é consumida.
- [ ] Equipar item e tentar equipar outra cópia do mesmo item.
- [ ] Salvar duas vezes no mesmo slot e verificar que o arquivo anterior vira backup.
- [ ] Corromper uma cópia de teste do arquivo principal e confirmar recuperação pelo backup.
- [ ] Testar slots 1, 2 e 3 pelo menu de título e pelo menu de pausa.

## Limites da validação

As alterações foram revisadas estaticamente. A execução dos testes e a validação visual precisam ser feitas no Godot 4.x local antes do merge. Nenhum merge é realizado por esta entrega.
