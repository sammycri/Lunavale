# BL-069 · Mochila unificada

A Mochila abre diretamente em Organizar. A barra com sete atalhos livres fica acima dos espaços do inventário. A lateral acompanha o item selecionado e reúne ações, valores dos equipamentos e habilidades. A ordem exibida vem do Save5. O jogador pode mover uma pilha inteira por arrasto ou selecionar a origem e o destino. Avisos aparecem dentro da mochila durante a sessão, com os botões e o rodapé livres.

A campanha da expansão usa atalhos livres. A abertura do jogo normal usa o mesmo painel com os atalhos fixos daquele modo. A caixa de vendas mantém categoria, ordenação, quantidade e confirmação, e o baú continua com o fluxo de transferência entre estoques. Coleções, recompensas reservadas e retorno à pausa conservam os pontos de entrada anteriores.

## Verificação

| Ensaio | Resultado |
| --- | --- |
| Interface sem save | 127 verificações de categoria, navegação de foco, venda por quantidade, itens protegidos, configurações e área segura. |
| Jogo normal com save isolado | 32 verificações. Consumo, venda, recarga, retorno das coleções e seleção de ferramenta permaneceram acessíveis. |
| Serviços das casas | 43 verificações do controlador de casas. O baú deposita e retira a quantidade selecionada, protege itens narrativos e preserva as transações. |
| Campanha expandida com save isolado | Direcional alcança os atalhos a partir da grade. Arraste e dois toques movem a pilha inteira. O foco segue para o destino e o Save5 restaura a ordem e a quantidade. |
| Ferraria, cultivo e habilidades na expansão | As rotas de melhorias, composto e aspersores passaram com a mochila unificada. A leitura continua mostrando os efeitos das cinco habilidades. |
| Viewport lógico compacto | Em 640 × 360 com margens simuladas, os controles, o aviso inline e o rodapé ficam no painel. |
| Interface da fatia E2 | Os fluxos com teclado, controle e toque e as margens simuladas passaram. |

Em Windows com Godot 4.7.2 Compatibility, sessões gráficas em desktop privado repetiram a rota expandida em clientes de 640 × 360, 960 × 540 e 1280 × 800. Os recortes mostram o canvas de jogo. Os controles foram exercitados por eventos de entrada em perfis descartáveis. [640 × 360](mochila-640.png) · [960 × 540](mochila-960.png) · [1280 × 800](mochila-1280.png)

[Teste da interface](../../../tests/test_interface.gd) · [Fluxo no jogo normal](../../../tests/test_inventory_flow.gd) · [Serviços das casas](../../../tests/test_homestead_flow.gd) · [Rota de controles](../../../tests/test_e5_controls.gd) · [Interface da fatia](../../../tests/test_e2_vale_interface.gd) · [Rotas da expansão](../../../tests/test_e3_exteriors.gd) · [Registro da execução](validacao.txt)
