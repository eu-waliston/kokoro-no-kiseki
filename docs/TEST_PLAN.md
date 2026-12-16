# Plano de testes

## Smoke test automatizado

Executar:

```bash
godot --headless --path . --script tests/smoke_test.gd
```

O teste verifica templates iniciais, inventário, compra, equipamento, início de missão, ação de combate e persistência JSON. Resultado esperado: `KOKORO_NO_KISEKI_SMOKE_TEST_OK`.

## Testes manuais de aceitação

| ID | Cenário | Resultado esperado |
|---|---|---|
| TC-001 | Iniciar Nova Jornada | Menu fecha e o prólogo aparece |
| TC-002 | Avançar as falas | Controle retorna à exploração |
| TC-003 | Falar com Hikari | Missão principal passa para ativa |
| TC-004 | Falar com Ancião | Missão das três ervas é desbloqueada |
| TC-005 | Interagir com erva na floresta | Item é adicionado e pickup desaparece |
| TC-006 | Interagir com fragmento | Cristal é marcado como encontrado e portal abre |
| TC-007 | Entrar no santuário e falar com Raiden | Raiden entra no grupo |
| TC-008 | Chegar ao altar | Batalha de chefe inicia |
| TC-009 | Usar Ataque/Habilidade/Defesa/Item | Turno avança e estados são atualizados |
| TC-010 | Explorar fraqueza elemental | Dano recebe multiplicador correspondente |
| TC-011 | Vencer o Guardião | Cena narrativa de retorno começa |
| TC-012 | Completar missão de ervas | Recompensa e Yume são adicionados uma única vez |
| TC-013 | Comprar e equipar arma/armadura/amuleto | Moeda, inventário e atributos mudam corretamente |
| TC-014 | F5 e F9 | Campanha é salva e restaurada |
| TC-015 | Perder combate | Grupo retorna à vila com HP/MP recuperados parcialmente |

## Testes exploratórios recomendados

- Tentar interagir com NPC distante e confirmar que nada acontece.
- Tentar comprar sem Mon suficiente e com inventário cheio.
- Usar item sem alvo válido e com HP/MP no máximo.
- Testar habilidade sem MP suficiente.
- Tentar fugir de um chefe.
- Salvar e carregar em cada mapa e após recrutamento.
- Fechar o jogo enquanto está explorando e verificar o autosave de encerramento.
- Testar resolução de janela, maximização e escalonamento em diferentes monitores.


## Compatibilidade e regressão de parsing

A base de dados é carregada por `preload()` em cada consumidor, sem depender do cache de classes globais criado pelo editor. O smoke test cobre carregamento dos dados, inventário, compra/equipamento, combate básico, execução de habilidade, consumo de MP e salvamento. Validar com a versão Godot 4.8 usada no desenvolvimento:

```bash
godot --headless --path . --script tests/smoke_test.gd
```
