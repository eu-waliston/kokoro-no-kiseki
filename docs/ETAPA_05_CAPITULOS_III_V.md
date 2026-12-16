# Etapa 05 — Capítulos III, IV e V

## Capítulo III — Vozes da Floresta
- Região: Bosque de Midori.
- Dungeon: Santuário das Raízes.
- Objetivo: recuperar três Sementes de Midori e purificar o guardião ancestral.
- Companheiro: Sora, guardião da floresta.
- Inimigos: Espectro Kodama e Oni das Raízes.
- Chefe: Guardião Midori, Serpente Ancestral.
- Cristal: Midori (natureza).

## Capítulo IV — O Último Guardião
- Região: Montanhas Celestiais.
- Dungeon: Observatório do Firmamento.
- Objetivo: reunir três Sinos Celestiais e alcançar o guardião do observatório.
- Companheiro: Ren, monge celestial.
- Inimigos: Tengu do Firmamento e Sentinela de Shiro.
- Chefe: Seiryuu, Guardião Celestial.
- Cristal: Shiro (luz).
- Revelação: os cinco guardiões selaram Kage-no-Kami para conter a ruptura entre dimensões; a história não se resume a uma oposição simples entre bem e mal.

## Capítulo V — O Coração Esquecido
- Região: Terras Esquecidas.
- Dungeon: Abismo do Esquecimento.
- Objetivo: recuperar três Fragmentos de Memória e confrontar a entidade ligada ao selo.
- Companheira: Mio, espírito errante.
- Inimigos: Sombra sem Nome e Oni do Vazio.
- Chefe final: Kage-no-Kami.
- Cristal: Kuro (sombra).
- Encerramento: os cinco cristais voltam a ressoar e a fronteira entre os mundos encontra um novo equilíbrio.

## Sistemas e integração
- Seis mapas JSON registrados no sistema de mapas.
- Portais condicionais: cada dungeon exige os três itens-chave de sua região.
- Três personagens recrutáveis, nove novos inimigos (incluindo três chefes) e seis habilidades.
- Missões dos capítulos integradas ao sistema de missões; estado de capítulo e inventário permanecem no save existente.
- Cenários procedurais específicos por bioma para manter o projeto executável sem depender de novos arquivos de arte.

## Testes
```bash
godot --headless --path . --script tests/chapter_expansion_test.gd
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/big_fix_regression_test.gd
```

Resultado esperado do teste novo: KOKORO_CHAPTERS_III_V_TEST_OK.

A execução no Godot 4.8 e o playthrough manual dos três capítulos ainda precisam ser validados localmente.
