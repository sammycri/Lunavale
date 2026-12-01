# BL-079 · Chegada da Aurora

O piloto trabalha a primeira sala da Mina da Aurora, perto da escadaria norte. A rocha tem faces chanfradas e juntas abertas nos quadros sólidos da planta. Uma peça de cobre com vidro âmbar marca o pé da escadaria. A luz toca o piso e as faces contíguas. O cinza frio do chão faz o cobre do minério e a silhueta dos personagens se destacarem. A escada ganha uma verga e uma soleira associadas à mesma passagem. [Implementação do terreno](../../../scripts/vertical_slice_mine_terrain.gd)

A referência ajudou a identificar como parede, escada e luz podem comunicar o retorno em conjunto. A composição usa a ardósia da Aurora, o desenho de escada e os materiais de Lunavale. O piloto parte do mapa existente e deriva a decoração da posição da escadaria e das células sólidas. [Relevo na comparação](../e7_comparativo_stardew/rodada-10-dias.md#relevo-e-orientação-na-mina) · [Grade e ocupação](../../25_grade_e_interacao.md)

## Comparação em jogo

A câmera, o ponto inicial, as etapas e o tamanho da janela são iguais nas duas versões. Na sequência, o antes está à esquerda e o piloto à direita. A sequência tem 11 quadros. O primeiro e o último ficam mais tempo na tela para facilitar a leitura. [Antes, vista da chegada](antes-chegada.png) · [Piloto, vista da chegada](piloto-chegada.png) · [Aproximação em movimento](aproximacao-antes-e-depois.gif)

A gravação foi feita na cena de distribuição em Godot 4.7.2, com janela e área lógica de 640 × 360, em tela X11 privada no WSL. Um perfil isolado inicia a história e recebe as ferramentas e a permissão de Rony para posicionar o começo do ensaio em Pedra Clara. O restante do ensaio usa as entradas normais de jogo com o controlador de teste. As duas execuções registraram 336 eventos, 11,47 segundos de jogo simulado e 17 amostras idênticas de posição, câmera e planta. [Código do percurso](../../../tests/test_e7_aurora_arrival.gd) · [Registros de câmera, posição e planta](percurso.json)

## O que foi verificado

| Etapa | Resultado |
| --- | --- |
| Entrada pelos trilhos | Caminhar pelo portal abre o piso 1. O lampião e a soleira ficam no mesmo marco de retorno em movimento. |
| Aproximação e parede | O quadro sólido acima da escadaria bloqueia a passagem. A base mantém a área caminhável e a entrada da confirmação. |
| Saída | Caminhar na escada abre a confirmação. Cancelar mantém o piso. Confirmar devolve o controle em Pedra Clara. [Confirmação](01-confirmacao.png) · [Pedra Clara](06_retorno.png) |
| Minério natural | O veio de cobre 1 × 1 enfraquece no primeiro contato, quebra no segundo e deixa saque físico. O jogador recolhe esse saque ao se aproximar. [Veio danificado](07_veio_danificado.png) · [Quebra](08_veio_quebrado.png) |
| Combate | O percurso alcança um inimigo do piso e o derrota com a espada por comandos normais. [Fim do encontro](09_encontro_natural.png) |
| Recarga | Continuar conserva a planta e a posição da escadaria. Ao retornar à superfície, o cobre permanece no progresso gravado. |

O piloto cobre o veio 1 × 1 disponível no trecho e trata a leitura de seus arredores. Os formatos maiores e os materiais de mineração têm cobertura nos ensaios da família de ferramentas. Descoberta sem roteiro e parecer artístico da fatia continuam nos cartões de observação da E7. [Descoberta BL-009.03](../../21_backlog_producao.md#bl-00903-validar-descoberta-da-mina-sem-orientação-externa) · [Parecer BL-022.04](../../21_backlog_producao.md#bl-02204-registrar-o-aceite-artístico-da-fatia)
