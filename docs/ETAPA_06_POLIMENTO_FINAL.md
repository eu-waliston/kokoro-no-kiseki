# Etapa 06 — Polimento final

## Trilha sonora
- Sistema de áudio procedural original, gerado em tempo real pelo AudioStreamGenerator.
- Temas separados para título, vila, floresta, santuário, Mizuhama, Aomi, áreas submersas e os três reinos finais.
- Temas próprios de batalha, chefe e encerramento.
- Efeitos curtos para interface, confirmação, ataque, magia, cura, chefe, vitória e transição.
- Opção para ligar/desligar a trilha sonora no menu de pausa.
- Não depende de arquivos de áudio externos ou de material protegido de terceiros.

## Efeitos visuais
- Ambiência específica por bioma: reflexos marítimos, cristais, bolhas, vaga-lumes, estrelas e brasas espirituais.
- Mantidos os efeitos de dano, cura, impacto e tremor de tela já existentes.
- Os efeitos continuam procedurais e podem ser desligados pela opção de efeitos de batalha.

## Balanceamento
- Dano mágico passa a considerar MDEF, separado da defesa física.
- Dano recebido recebe pequena variação para reduzir previsibilidade.
- Enfurecimento de chefes reduzido para chance de 25% e multiplicador de 1,35x na segunda metade da vida.
- Parâmetros de enfurecimento centralizados como constantes e cobertos por teste.

## Testes automatizados
```bash
godot --headless --path . --script tests/final_polish_test.gd
godot --headless --path . --script tests/chapter_expansion_test.gd
godot --headless --path . --script tests/smoke_test.gd
godot --headless --path . --script tests/big_fix_regression_test.gd
```

Resultado esperado do teste novo: `KOKORO_FINAL_POLISH_TEST_OK`.

## Testes de campanha manuais
1. Começar uma campanha nova e confirmar música do título/vila.
2. Percorrer Sakura, Floresta dos Espíritos e Santuário Antigo.
3. Completar Mizuhama, Grutas de Aomi e Santuário Submerso.
4. Completar Bosque de Midori e Santuário das Raízes.
5. Completar Montanhas Celestiais e Observatório do Firmamento.
6. Completar Terras Esquecidas e Abismo do Esquecimento.
7. Verificar trilhas, efeitos, progressão, chefes, recompensas, salvamento e carregamento.
8. Repetir com efeitos e música desligados para confirmar as opções.

O playthrough integral, a avaliação auditiva e o balanceamento com jogadores reais precisam ser validados no Godot localmente. A trilha é procedural e funcional, mas poderá ser substituída por gravações originais de maior qualidade numa atualização artística futura.
