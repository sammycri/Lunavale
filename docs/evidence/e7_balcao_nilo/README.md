# Comércio de Nilo

No balcão, Nilo mostra saldo, quantidade e preço do lote. Selecionar uma oferta abre a revisão com o total e dois comandos, Cancelar e Confirmar compra. O preço da oferta permanece visível se faltar saldo. O texto acompanha o motivo verificado pela transação, incluindo o limite da pilha. [Guias e casos](../e7_comparativo_stardew/guia-melhorias-lunavale.md#comércio-e-mochila) · [Regra de compra](../../../scripts/game_state.gd) · [Balcão](../../../scripts/main.gd)

Vender produtos abre a Mochila com o nome do atendente, preço total e retorno. A revisão preserva a seleção ao cancelar. A confirmação grava saldo e inventário. **Voltar ao balcão** retoma o foco em **Vender produtos**, com as ofertas recalculadas. Na caixa física da fazenda, a Mochila identifica a caixa e volta ao cenário. [Mochila e ações](../../../scripts/inventory_view.gd) · [Interface](../../../scripts/interface.gd)

## Percurso reproduzido

| Ação | Saldo | Sementes de nabo |
| --- | --- | --- |
| Entrar na loja e cancelar o primeiro lote | 140 | 0 |
| Confirmar quatro sementes | 92 | 4 |
| Confirmar mais quatro sementes | 44 | 8 |
| Clicar na oferta indisponível, que indica “Faltam 4 ouros” | 44 | 8 |
| Revisar duas sementes por 16 e cancelar | 44 | 8 |
| Confirmar uma semente por 8 | 52 | 7 |
| Recarregar e voltar ao balcão | 52 | 7 |

A rota usa a distribuição atual, atravessa a praça e a porta da loja, fala com Nilo, confirma os lotes, recarrega e termina na caixa física da fazenda. Foram **32 verificações** headless e **37 no Xvfb privado**, incluindo as cinco capturas. O teste alterna teclado, retorno remapeado para K, controle, mouse e toque sintéticos. A venda e o retorno são observados em 640 × 360. A regressão de inventário passou em 32 verificações. As rotas de loja e moradia de Nilo da E3 passaram com 3.787 e 3.342 quadros simulados, respectivamente. [Teste da distribuição](../../../tests/test_e7_nilo_trade.gd) · [Inventário e opções](../../../tests/test_inventory_flow.gd) · [Regressões E3](../../../tests/test_e3_exteriors.gd)

## Capturas

Renderizadas na distribuição em Xvfb privado. O playtest com jogadores segue na E7 para observar os caminhos econômicos durante a primeira semana. [Cartão BL-045.01](../../21_backlog_producao.md#bl-04501-observar-caminhos-econômicos-com-jogadores)

- [O lote antes da compra](01-antes-de-comprar.png)
- [Preço e saldo insuficiente](02-saldo-insuficiente.png)
- [Revisão da venda de uma semente](03-revisao-da-venda.png)
- [Recibo dentro da Mochila](04-recibo-na-mochila.png)
- [Saldo atualizado e foco de volta ao balcão](05-balcao-restaurado.png)

