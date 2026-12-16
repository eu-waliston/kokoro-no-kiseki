# Requisitos e rastreabilidade

## Funcionais

| ID | Requisito | Situação na vertical slice |
|---|---|---|
| RF-001 | Iniciar campanha | Implementado |
| RF-002 | Carregar campanha | Implementado, slot 1 na interface |
| RF-003 | Movimentar protagonista | Implementado |
| RF-004 | Interagir com NPCs | Implementado |
| RF-005 | Transitar entre mapas | Implementado |
| RF-006 | Iniciar combates | Implementado |
| RF-007 | Executar turnos | Implementado |
| RF-008 | Gerenciar atributos | Implementado |
| RF-009 | Utilizar habilidades | Implementado |
| RF-010 | Gerenciar inventário | Implementado |
| RF-011 | Equipar itens | Implementado (arma, armadura e acessório) |
| RF-012 | Receber experiência | Implementado |
| RF-013 | Subir de nível | Implementado |
| RF-014 | Executar missões | Implementado (principal e secundária) |
| RF-015 | Comprar itens | Implementado |
| RF-016 | Executar Sincronia | Implementado como ataque coletivo protótipo |
| RF-017 | Salvar progresso | Implementado; SaveSystem suporta 3 slots, atalhos usam slot 1 |
| RF-018 | Configurações de jogo | Parcial; volume principal fixo nesta versão |
| RF-019 | Exibir créditos | Implementado |
| RF-020 | Teclado | Implementado |

## Não funcionais

| ID | Requisito | Meta |
|---|---|---|
| RNF-001 | Desempenho | 60 FPS em PC modesto |
| RNF-002 | Compatibilidade | Godot 4.3+ em Windows/Linux |
| RNF-003 | Interface | 16:9 com viewport lógico de 640×360 |
| RNF-004 | Persistência | JSON local versionado |
| RNF-005 | Manutenção | Sistemas separados em scripts dedicados |
| RNF-006 | Usabilidade | Comandos de teclado consistentes |
| RNF-007 | Acessibilidade | Opções avançadas são trabalho futuro |
| RNF-008 | Estabilidade | Sem falhas no fluxo principal após testes no engine |
| RNF-009 | Localização | Textos centralizáveis numa expansão futura |
| RNF-010 | Versionamento | Projeto pronto para Git |

## Limitações de validação

O ambiente de geração não contém o executável Godot. Os arquivos foram estruturados para Godot 4.3+, mas a execução no editor/headless precisa ser realizada no sistema de desenvolvimento para confirmar importação, parsing GDScript, áudio e comportamento gráfico. O smoke test foi incluído para essa validação.
