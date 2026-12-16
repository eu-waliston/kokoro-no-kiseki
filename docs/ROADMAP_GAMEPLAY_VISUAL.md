# Roadmap de evolução visual e de gameplay

> Documento de planejamento para a evolução de **KOKORO NO KISEKI**. As etapas abaixo são propostas de trabalho, não funcionalidades já implementadas. Cada módulo deve ser desenvolvido em uma PR pequena, testável e revisável.

## Objetivo

Evoluir o jogo de forma consistente em duas frentes complementares:

- **Gameplay:** tornar exploração, combate, progressão e interação mais claros, responsivos e recompensadores.
- **Visual:** fortalecer a identidade artística, melhorar leitura de cenário e personagens e dar feedback visual às ações do jogador.

A prioridade é preservar os sistemas existentes. Melhorias visuais não devem quebrar movimentação, colisões, diálogos, missões, inventário, combate ou salvamento.

## Princípios técnicos e artísticos

- Manter compatibilidade com a versão Godot utilizada pelo projeto.
- Preservar a viewport lógica de 640×360 e o renderer Compatibility, salvo decisão técnica documentada.
- Manter pixel art nítida: filtro Nearest para sprites e texturas pixeladas, sem suavização acidental.
- Separar arte, lógica de gameplay e apresentação sempre que possível.
- Preferir componentes reutilizáveis para animações, efeitos, transições e feedback.
- Usar nomes e dimensões consistentes nos spritesheets; documentar linhas, colunas, direções e FPS.
- Não substituir assets existentes sem fallback ou verificação de referências.
- Não introduzir dependências externas sem necessidade.
- Cada PR deve incluir resumo, arquivos alterados, testes executados, limitações conhecidas e evidências visuais quando aplicável.

---

# 1. Roadmap visual

## V1.0 — Renovação dos cenários e backgrounds

**Objetivo:** estabelecer uma direção visual consistente para cada região.

- Renovar os backgrounds de Vila de Sakura, Floresta e Santuário.
- Definir paleta, contraste e densidade de detalhes para cada região.
- Garantir que elementos importantes não sejam cortados na viewport.
- Padronizar resolução, proporção e importação dos PNGs.
- Documentar o processo de substituição de backgrounds.

**Critérios de aceite**
- Os três cenários são carregados sem erros.
- A composição mantém legibilidade para personagens, NPCs e objetos.
- Não há distorção, borrão ou escala inconsistente.
- A troca de assets não exige alterar a lógica de gameplay quando os caminhos e nomes são preservados.

## V1.1 — Tilesets, camadas e profundidade

**Objetivo:** abandonar a sensação de cenário plano e criar ambientes com profundidade.

- Organizar o cenário em camadas: fundo distante, terreno, objetos, elementos em primeiro plano e efeitos.
- Introduzir tilesets modulares onde fizer sentido.
- Aplicar ordenação por profundidade (Y-sort) aos elementos que precisam passar à frente ou atrás do personagem.
- Adicionar parallax com intensidade discreta.
- Separar elementos decorativos de colisões e objetos interativos.
- Revisar limites de mapa e transições entre regiões.

**Critérios de aceite**
- O personagem passa corretamente atrás e à frente dos objetos.
- Colisões não dependem de elementos puramente decorativos.
- Parallax não causa tremor nem deslocamento visual excessivo.
- A navegação e as transições continuam funcionando.

## V1.2 — Sprites do grupo

**Objetivo:** padronizar a apresentação de Akira, Hikari, Raiden e Yume.

- Criar ou integrar spritesheets direcionais para os quatro personagens.
- Padronizar tamanho das células, escala aparente, ponto de origem e sombra.
- Implementar estados idle e walk nas quatro direções.
- Preparar estados adicionais: run, attack, hurt e victory.
- Manter fallback para sprites antigos durante a migração.

**Critérios de aceite**
- Todos os personagens têm proporções visuais coerentes.
- As animações não apresentam cortes, deslocamentos ou frames incorretos.
- A direção visual corresponde à direção real do movimento.
- A troca de personagem ou estado não deixa animações presas.

## V1.3 — Movimentação e sensação de controle

**Objetivo:** deixar a movimentação responsiva sem alterar a precisão das colisões.

- Refinar aceleração e desaceleração, se compatíveis com o controle atual.
- Sincronizar animação com velocidade real.
- Ajustar transições entre idle, walk e run.
- Melhorar feedback de colisão e interação com obstáculos.
- Avaliar corrida opcional e configuração de velocidade.
- Evitar que efeitos visuais alterem a posição lógica do personagem.

**Critérios de aceite**
- Movimento permanece previsível e consistente.
- Animações não continuam caminhando quando o personagem está parado.
- Colisões e interação por proximidade continuam precisas.
- Controles existentes permanecem compatíveis.

## V1.4 — Combate com feedback visual

**Objetivo:** tornar cada ação de combate legível e satisfatória.

- Animações de ataque, dano, defesa e vitória.
- Efeitos de impacto e partículas para habilidades.
- Números de dano, cura e crítico com duração e posição consistentes.
- Feedback visual de alvo selecionado e turno atual.
- Pequeno flash ou tremor de câmera configurável e moderado.
- Indicadores visuais para estados negativos e positivos.
- Melhorar transições de entrada e saída da batalha.

**Critérios de aceite**
- O feedback representa os resultados reais calculados pelo sistema de combate.
- Efeitos não bloqueiam comandos nem escondem informações.
- Animações têm duração controlada e não ficam presas.
- Redução ou desativação de efeitos é possível se houver impacto de desempenho ou acessibilidade.

## V1.5 — HUD e menus

**Objetivo:** liberar espaço de jogo e melhorar a leitura da interface.

- Compactar o HUD de exploração sem remover informações essenciais.
- Animar barras de HP e MP de forma discreta.
- Padronizar painéis, bordas, tipografia, ícones e espaçamento.
- Revisar inventário, equipamentos, grupo, missões, loja e configurações.
- Melhorar foco de teclado, seleção, estados desabilitados e confirmação.
- Garantir que modais abram centralizados e respeitem a viewport.

**Critérios de aceite**
- Nenhum painel cobre desnecessariamente personagens ou objetivos.
- Todos os menus podem ser operados pelos controles previstos.
- Modais não aparecem fora da tela.
- Textos e números são legíveis na resolução lógica.

## V1.6 — Interações e exploração

**Objetivo:** recompensar a curiosidade e tornar o mundo mais interativo.

- Baús com estados fechado/aberto.
- Objetos examináveis e pontos de interesse.
- Feedback de coleta e obtenção de itens.
- Indicadores contextuais de interação.
- Segredos e recompensas opcionais.
- NPCs com interações relacionadas ao avanço das missões.

**Critérios de aceite**
- O jogador identifica claramente o objeto que pode interagir.
- Uma interação não é disparada repetidamente por um único comando.
- Itens e recompensas são persistidos corretamente.
- Objetos interativos respeitam distância e colisões.

## V1.7 — Diálogos e narrativa

**Objetivo:** dar mais presença aos personagens e às conversas.

- Retratos e expressões dos personagens.
- Animação de texto com opção de revelar a linha inteira.
- Escolhas de diálogo quando previstas na narrativa.
- Feedback de opção selecionada.
- Transições de diálogo sem interromper o fluxo de missões.
- Reações de NPCs a eventos relevantes.

**Critérios de aceite**
- O texto pode ser avançado e revelado integralmente sem perda de conteúdo.
- Escolhas são legíveis e navegáveis por teclado/controle.
- Diálogos não duplicam recompensas nem eventos de missão.

## V1.8 — Progressão e equipamentos

**Objetivo:** tornar a evolução do grupo mais clara e significativa.

- Feedback de experiência e subida de nível.
- Exibição clara de atributos antes/depois.
- Comparação de equipamentos.
- Identificação de raridade e efeitos.
- Habilidades desbloqueáveis, respeitando o balanceamento existente.
- Resumo de recompensas após batalhas.

**Critérios de aceite**
- Valores exibidos correspondem aos dados reais do personagem.
- Equipar e desequipar atualiza atributos corretamente.
- Progressão e recompensas são salvas e carregadas sem divergência.

## V1.9 — Atmosfera e áudio-visual

**Objetivo:** diferenciar regiões e reforçar a ambientação.

- Partículas de pétalas, folhas, poeira, chuva e neblina conforme a região.
- Animações ambientais discretas.
- Variação de iluminação e paleta por horário ou evento, se aplicável.
- Ambiência sonora por região.
- Sons de interface, passos, coleta, combate e habilidades.
- Opções de volume e redução de efeitos.

**Critérios de aceite**
- Efeitos não prejudicam a leitura do cenário ou a taxa de quadros.
- Áudio respeita configurações de volume.
- Efeitos ambientais podem ser pausados junto com o jogo quando apropriado.

## V2.0 — Cenas e polimento final

**Objetivo:** consolidar a identidade e apresentar momentos narrativos importantes.

- Tela inicial e identidade visual.
- Introduções de chefes e eventos narrativos.
- Transições cinematográficas com possibilidade de pular quando apropriado.
- Revisão de animações, timing, efeitos e consistência visual.
- Passagem geral de acessibilidade, desempenho e regressão.

**Critérios de aceite**
- Cenas não bloqueiam o fluxo normal do jogo.
- Opções de pular/avançar funcionam corretamente.
- Não há regressões conhecidas nos sistemas centrais.

---

# 2. Melhorias de gameplay complementares

Estas frentes podem ser desenvolvidas em paralelo às versões visuais, desde que tenham escopo próprio e não sejam misturadas em PRs grandes.

## G1 — Navegação e mapa

- Mapa de regiões descobertas.
- Marcadores de objetivos e pontos de interesse.
- Registro de locais visitados.
- Viagem rápida somente após desbloqueio narrativo ou exploração.

## G2 — Missões

- Diário com objetivos atuais e concluídos.
- Indicação clara do próximo passo.
- Missões secundárias e recompensas opcionais.
- Atualização de objetivos com feedback visual e textual.

## G3 — Salvamento e checkpoints

- Pontos de salvamento identificáveis no cenário.
- Feedback ao salvar e carregar.
- Confirmação de dados e tratamento de falhas.
- Checkpoints sem duplicação de recompensas ou eventos.

## G4 — Economia e comércio

- Comparação de equipamentos e itens.
- Confirmação de compra/venda.
- Feedback de saldo e inventário.
- Recompensas e preços balanceados.

## G5 — Eventos e relações entre personagens

- Conversas opcionais do grupo.
- Eventos específicos por região.
- Acampamentos e descanso, caso façam sentido para a narrativa.
- Reações dos NPCs ao avanço do jogador.

---

# 3. Ordem recomendada de execução

| Etapa | Entrega | Dependência principal |
|---|---|---|
| V1.0 | Backgrounds renovados | Direção de arte |
| V1.1 | Camadas, tilesets e profundidade | Cenários V1.0 |
| V1.2 | Sprites do grupo | Guia de sprites |
| V1.3 | Movimentação refinada | Sprites V1.2 |
| V1.4 | Feedback de combate | Animações e sistema de batalha |
| V1.5 | HUD e menus | Identidade visual consolidada |
| V1.6 | Interações e exploração | Objetos e mapas |
| V1.7 | Diálogos e retratos | Arte dos personagens |
| V1.8 | Progressão e equipamentos | Dados de personagens e itens |
| V1.9 | Atmosfera e áudio | Cenários e configurações |
| V2.0 | Cenas e polimento | Sistemas anteriores estabilizados |

## 4. Definition of Done para cada PR

Uma etapa só deve ser considerada concluída quando:

- [ ] O escopo da PR está limitado e documentado.
- [ ] A implementação respeita a arquitetura e os sistemas existentes.
- [ ] Não há referências quebradas a assets.
- [ ] Os testes automatizados aplicáveis foram executados.
- [ ] O projeto abre no Godot sem erros ou warnings novos relevantes.
- [ ] A funcionalidade foi testada dentro do jogo.
- [ ] Foram registradas capturas ou evidências quando a mudança é visual.
- [ ] Não há regressão conhecida em movimentação, combate, missões, inventário ou salvamento.
- [ ] README e documentação foram atualizados quando necessário.

## 5. Fora de escopo até aprovação

- Reescrever o sistema central do jogo apenas por preferência estética.
- Alterar balanceamento de combate sem análise específica.
- Trocar todos os assets de uma vez.
- Adicionar sistemas complexos sem protótipo jogável.
- Declarar testes aprovados sem execução real.

---

## Direção final

A evolução deve seguir esta sequência: **primeiro legibilidade e consistência, depois profundidade e animação, por fim efeitos e espetáculo**. O objetivo é que cada melhoria deixe o jogo mais agradável de jogar, e não apenas mais carregado visualmente.
