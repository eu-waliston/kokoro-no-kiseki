# Etapa 01 — Menu e identidade visual

## Objetivo

Modernizar a entrada de *Kokoro no Kiseki* sem alterar a resolução lógica de 640×360, o fluxo do prólogo ou os sistemas de exploração e combate.

## Entregas

- Menu principal em Control/GDScript, separado da lógica de desenho do mundo.
- Opções: Nova Jornada, Continuar, Carregar Jogo, Configurações, Galeria e Créditos.
- Tela de seleção com os três slots suportados pelo SaveSystem.
- Opção **Salvar campanha** no menu de pausa agora abre a seleção de slot.
- Configurações persistidas em `user://settings.cfg`:
  - volume geral;
  - modo janela/tela cheia.
- Alternância de efeitos visuais integrada ao estado existente `effects_enabled`.
- Navegação por teclado (WASD/setas, Enter/Espaço e Esc) e interação por mouse.
- Painéis, estados de foco e cores alinhados à identidade noturna de Yamatsukuni.

## Arquivos

- `scenes/main.tscn`: instancia a interface de título.
- `scripts/ui/title_screen.gd`: menu, páginas auxiliares, configurações e seleção de salvamentos.
- `scripts/main.gd`: integração da seleção de slots com o menu de pausa e o sistema de salvamento.

## Compatibilidade e decisões

- A interface usa a resolução virtual já definida em `project.godot` (640×360).
- Os arquivos de salvamento continuam no formato atual do SaveSystem; não há migração de dados.
- O botão **Continuar** abre o salvamento mais recente disponível. **Carregar Jogo** permite escolher entre os três slots.
- A galeria é uma página inicial de memórias do prólogo. A integração com artes desbloqueáveis fica para uma etapa futura.
- O volume e o modo de tela são gravados localmente. A preferência de efeitos visuais continua usando o estado já existente do jogo.

## Checklist de validação manual

1. Iniciar o projeto e confirmar que a tela de título abre sem erros.
2. Navegar por todas as opções usando teclado e mouse.
3. Iniciar uma Nova Jornada e confirmar que o prólogo continua funcionando.
4. Criar salvamentos nos slots 1, 2 e 3 pelo menu de pausa.
5. Voltar ao título, usar Continuar e confirmar que o slot mais recente é carregado.
6. Abrir Carregar Jogo e carregar individualmente cada slot.
7. Alterar volume, alternar tela cheia, fechar e reabrir o jogo para verificar persistência.
8. Alternar efeitos visuais e verificar o comportamento em combate.
9. Confirmar que Esc retorna às páginas anteriores e que a resolução lógica permanece 640×360.

## Fora do escopo

- Novos mapas, capítulos, personagens ou sistemas narrativos.
- Redesenho dos menus de inventário, missões e combate.
- Galeria dinâmica com desbloqueios e trilha sonora específica da tela de título.
