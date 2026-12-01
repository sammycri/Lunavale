# Revisão 0.4 — corrida, menus e mochila

Data: 27/09/2026. Trabalho no projeto Godot, sem exportação de executáveis.

## Movimento

A caminhada para baixo recebeu oito quadros temporais novos, com apoios alternados mais claros. O corpo mantém identidade, escala e pivô constantes. As fontes anteriores continuam preservadas; o overlay `motion_v4/catalog.json` substitui apenas esse sentido da caminhada.

Segurar Shift ativa corrida de 178 px/s, contra 112 px/s da caminhada. O ciclo tem oito poses em cada uma das oito direções, com fase aérea preservada. A fase avança pela distância realmente percorrida, e não pelo tempo parado contra um obstáculo. Um ciclo percorre 64 px; a fase se mantém ao soltar Shift e voltar a caminhar. Correr não consome energia.

Ctrl executa a esquiva anterior, com custo, trajetória, duração e recarga próprios. No controle, L3 segurado corre e B esquiva. A entrada é normalizada nas diagonais. Pausa congela movimento e animação; ações de ferramenta têm prioridade; mudanças de mapa limpam o estado de locomoção.

As fontes de corrida já haviam sido produzidas como `running-8-frames` e também atendem ao dash. Os dois estados têm reprodução e registro próprios: corrida em ciclo, esquiva finita. Não se trata de acelerar os quadros da caminhada. [Proveniência dos ciclos](../assets/art/motion_v4/PROVENANCE.md).

## Interface e itens

- Início com continuar, nova história, opções, ajuda e sair; iniciar outra história preserva a confirmação quando há save.
- Pausa com contexto da missão, localização, mochila, diário, mapa, salvar e voltar ao início.
- Música e efeitos independentes, tela cheia e preferências persistentes em `user://preferences.cfg`.
- Mochila com grade de ícones, filtros por categoria, ordenação por nome/categoria/quantidade, descrições e ações. A seleção e a aba são preservadas ao reabrir.
- Consumo de uma unidade; venda de quantidades escolhidas nos pontos de comércio; itens de história protegidos. As ações salvam o resultado.
- Equipamentos com ferramentas selecionáveis, aparência do nível atual e estatísticas reais. Habilidades exibem experiência e estado de nível máximo.
- Barra ilustrada das sete ferramentas. Vinte itens possuem ícone próprio; vara e rede também ganharam ícones. As quatro famílias melhoráveis reutilizam as artes modulares de quatro níveis.
- Foco por teclado/controle, rolagem acessível, botões de ação fixos no painel de detalhes e navegação consistente com Esc/B.

O catálogo de ícones é apresentação; preços, consumo e transações continuam sendo responsabilidade de `Content` e `Game`. As imagens originais, recortes e prompt estão em [items_v4](../assets/art/items_v4/README.md).

## Correções encontradas na integração

A venda em lote valida quantidade e teto de dinheiro antes de alterar qualquer valor. Comprar uma pilha cheia ou um item desconhecido não cobra ouros. O ensopado aplica vigor antes de restaurar energia, evitando perder os 20 pontos adicionais na primeira refeição. Leite, antes sem origem jogável, agora é vendido por Nilo por 42 ouros. Sua descrição corresponde a essa origem.

As rotas de retorno preservam pausa, diário e contexto de venda; ajuda e confirmação de nova história não deixam o título vazio ao cancelar. Repetição automática da tecla Esc não alterna os menus repetidamente.

## Verificação

`tools/test.ps1` executa 13 suítes, incluindo catálogo de itens, interface e integração de inventário/opções. Os saves e preferências dos testes ficam em pastas temporárias exclusivas.

- Movimento: 923 verificações, incluindo 433 de comportamento do controlador. Corrida percorre 89 px em meio segundo nas oito direções a 30, 60 e 144 atualizações/s, com erro inferior a 0,1 px; parada, obstáculos, pausa, Shift/Ctrl e prioridade da esquiva cobertos.
- Itens: 528 verificações de metadados, consumo/venda reais, transparência e recortes.
- Interface: 126 verificações de foco, categorias, rolagem, quantidade digitada, proteção de itens, callbacks e limites da tela lógica de 960 × 540.
- Fluxo de inventário/opções: 30 verificações com os menus de produção, callbacks, venda/consumo, persistência, origem do leite e caminhos de retorno.
- Campanha: teste automático chegou aos 18 capítulos, final, pedido de Rony, Abismo e recarregamento pelo título; 1.034 ações, sem conceder itens ou flags para progredir.
- Revisão GPU das telas em 960 × 540; filme de 312 quadros da corrida real em 1440 × 810 com colisões ativas e entrada real do controlador. Cada trecho retorna ao ponto inicial para comparar as oito direções.

Arte e legibilidade foram revistas nas capturas; testes de lógica não certificam diversão nem perfeição visual. A revisão visual local é `test-results/revisao_04.html`. As evidências são geradas e ficam fora do Git.

## Limites preservados

A campanha continua compacta. Há uma cultura principal, rotinas locais simples e serviços por painéis. Os outros 22 moradores ainda têm quatro direções, e interiores caminháveis, mais culturas, eventos e acabamento integral do elenco continuam pendentes. Os controles de gamepad estão mapeados e exercitados por eventos, sem teste em controle físico. A interface foi revista no tamanho lógico de 960 × 540; outras plataformas e controles touch precisam de validação própria.
