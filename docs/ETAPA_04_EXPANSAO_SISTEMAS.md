# Etapa 04 — Expansão dos Sistemas

## Bestiário
- Registra automaticamente cada criatura encontrada e cada criatura derrotada.
- Exibe nome, fraquezas, resistências, encontros e vitórias.
- Acessível no mundo por `B` ou pelo menu de pausa.
- Estado serializado no save; saves antigos iniciam com bestiário vazio.

## Acampamentos
- Locais seguros em Vila de Sakura, Floresta dos Espíritos, Porto de Mizuhama e Grutas de Aomi.
- Pressione `G` próximo ao ponto de acampamento.
- Descansar custa 30 Mon e restaura HP/MP de todo o grupo.
- Quantidade de descansos persistida no save.

## Missões secundárias
- `Ecos na Arrebentação`: aceite com o Mestre do Porto e derrote três espíritos marinhos. Recompensa: 180 Mon e Lança do Guardião das Marés.
- `Memórias de Coral`: após concluir a primeira missão, recupere dois Fragmentos de Coral Antigo derrubados por Onis de Coral nas Grutas de Aomi. Recompensa: Manto das Profundezas e Escama de Ryujin.
- A missão anterior `Remédio para a Vila` continua disponível.
- Novas missões são adicionadas na migração de saves antigos sem apagar progresso.

## Equipamentos especiais
- `tideguard_spear`: +7 ATK e +3 MATK.
- `ocean_robe`: +4 DEF, +7 MDEF e +8 MP máximo.
- `ryujin_scale`: +3 DEF, +5 MDEF e +2 LUK.

## Novas habilidades
- `water_cut` — Corte da Correnteza, magia de água.
- `spirit_barrier` — Barreira Espiritual, postura defensiva.
- `moonlight_pulse` — Pulso do Luar, magia espiritual em área.
- Habilidades distribuídas entre Akira, Hikari, Raiden, Yume e Nami.

## Controles
- `B`: abrir bestiário.
- `G`: descansar em um acampamento.
- `Q`: consultar missões.
- `I`: inventário e equipamentos.

## Testes
```bash
godot --headless --path . --script tests/expansion_systems_test.gd
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/big_fix_regression_test.gd
```

Resultado esperado do teste novo: `KOKORO_EXPANSION_SYSTEMS_TEST_OK`.

A execução no Godot 4.8 e a validação manual de gameplay ainda precisam ser feitas localmente.
