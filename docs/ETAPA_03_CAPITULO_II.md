# Etapa 03 — Capítulo II: Ecos das Marés

## Conteúdo jogável

A campanha libera o Capítulo II após a purificação do Guardião do Santuário e uma nova conversa com Hikari na Vila de Sakura.

### Fluxo narrativo

1. **Porto de Mizuhama:** conversar com o Mestre do Porto e encontrar Nami.
2. **Nami:** recrutar a Oráculo das Marés. Ela entra na terceira posição do grupo para participar da formação ativa de batalha.
3. **Grutas de Aomi:** explorar a caverna, enfrentar encontros de espíritos marinhos e interagir com o Altar das Marés.
4. **Santuário Submerso:** atravessar o selo aberto e enfrentar Ryujin, Dragão das Profundezas.
5. **Conclusão:** derrotar Ryujin, restaurar as correntes e despertar o segundo cristal.

## Mapas

- `mizuhama` — Porto de Mizuhama.
- `aomi_caves` — Grutas de Aomi.
- `undersea_shrine` — Santuário Submerso.

As definições ficam em `data/maps/*.json`. Os três cenários usam desenho procedural em `main.gd`, sem depender de arquivos de arte ainda inexistentes.

## Personagem

**Nami — Oráculo das Marés**
- Papel: suporte mágico.
- Habilidades: Lança da Maré, Bênção do Oceano e Chamado da Tempestade.
- Chamado da Tempestade explora a fraqueza elétrica de Ryujin.
- Um retrato e sprite provisórios são desenhados proceduralmente até a produção da arte final.

## Chefe

**Ryujin, Dragão das Profundezas**
- Chefe de capítulo, encontro obrigatório no Santuário Submerso.
- Forte resistência a água e fogo.
- Fraqueza a eletricidade.
- Vitória encerra a missão principal do capítulo e registra o segundo cristal.

## Compatibilidade e persistência

Os campos `nami_recruited`, `chapter2_stage`, `aomi_seal_open` e `ryujin_defeated` são gravados no save. A missão `chapter_02_tides` é incorporada ao carregar saves antigos sem sobrescrever o progresso já existente.

## Teste automatizado

Execute com Godot 4.x:

```bash
godot --headless --path . --script tests/chapter_02_test.gd
```

Resultado esperado: `KOKORO_CHAPTER_02_TEST_OK`.

Também executar a regressão existente:

```bash
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/big_fix_regression_test.gd
```

## Validação manual pendente

- Iniciar campanha existente e concluir o Capítulo I.
- Conversar com Hikari e confirmar a transição para Mizuhama.
- Recrutar Nami e confirmar que ela aparece no grupo e combate.
- Abrir o selo no altar de Aomi.
- Entrar no Santuário Submerso e vencer Ryujin.
- Salvar e carregar em cada etapa para verificar persistência.
