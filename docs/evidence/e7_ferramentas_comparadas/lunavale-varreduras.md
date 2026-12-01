# Espada, rede e vara em movimento

A comparação usou a cena `release.tscn` da distribuição, dados de jogador isolados e entradas de teclado e mouse enviadas à janela do Godot. As bancadas posicionaram o personagem em locais conhecidos para repetir o mesmo gesto. Elas também caminharam, pescaram e lutaram com os controles usuais. [Teste de mira e retorno](../../../tests/test_e7_sweep_cast_commit.gd) · [Origem das observações em Stardew](referencia.md)

| Ensaio | Antes | Depois |
| --- | --- | --- |
| Espada a leste, clique a oeste no quadro seguinte | O segundo clique era recusado e o golpe acertava a leste, mas o personagem saía do golpe olhando a oeste. | O repouso conserva o rumo do golpe. Uma nova pressão após a recuperação inicia o arco a oeste. O clique intermediário não cobra energia nem muda o dano. |
| Rede a leste, clique a oeste antes da descida | O aro conservava seu alvo, mas o clique recusado fazia o personagem terminar virado de costas para o inseto. | O aro desce na direção escolhida e o personagem termina olhando para ela. O próximo gesto pode mudar de direção normalmente. O ensaio do Bosque capturou um inseto por gesto nas oito direções de mira, verificando posição, contagem e custo no contato. |
| Vara voltada para terra | Em (1100, 760), à margem do Lago Sereno, apontar para oeste lançou a boia para sudeste, em (1167,9; 827,9). O jogo encontrou água 135° fora da mira e cobrou o lançamento. | O mesmo gesto produz o lance em seco, sem boia e sem custo. Mirar diretamente na água a leste inicia a pesca. A vara procura primeiro na direção apontada, às distâncias de 96, 120, 144 e 160 unidades do mundo. Só então admite um desvio lateral de até 22,5°. A interação dedicada com a placa do ponto de pesca admite procurar a água ao redor. |
| Clique de uso após recolher um peixe | Outro clique para o lado oposto, ainda durante a recuperação, interrompia a animação da retirada e virava o personagem. | Enquanto a vara se recolhe, o clique de uso recusado preserva o rumo e a animação. A mochila recebe a recompensa uma vez. Movimento, pausa e troca de equipamento continuam controláveis. |

A repetição headless passou pelas 17 verificações da bancada, com 150 eventos de entrada e 3.632 quadros. O replay gráfico privado passou pelo mesmo percurso com duas verificações extras de captura, totalizando 19. A margem nas duas imagens é a mesma. A primeira mostra o gesto em seco. Na segunda, a vara conclui a retirada e a pirapitinga aparece junto à linha após o clique rejeitado. [Lance para terra](lunavale/vara-para-terra.png) · [Retirada da pirapitinga](lunavale/vara-retirada.png)

### Comparação com as ações observadas em Stardew

No teste novo da referência, a espada enferrujada conservou a energia da personagem no gesto livre e ao segurar o comando. No confronto filmado anteriormente, o lodo foi empurrado para fora do alcance e voltou a se aproximar. No Lunavale, o duelo da Aurora mediu 14 de dano e 12 px de recuo para a espada inicial. Partindo a 40 px do alvo, dois golpes válidos acertam sem dar um passo para trás. Partindo a 60 px, o primeiro empurra o alvo para 72 px e o segundo passa no vazio. Junto à parede, o recuo medido caiu a 4 px. A parede entre os dois corpos impediu o dano. O custo próprio de 5 de energia por ataque foi preservado. [Espada livre na referência](stardew/15-espada-livre.json) · [Espada mantida](stardew/16-espada-segurar.json) · [Duelo no Lunavale](../e7_duelo_aurora/README.md)

As imagens da ponte em Stardew mostram a boia do lado indicado pela vara nos arremessos curto e carregado. Mantendo o comando por três atualizações, a boia caiu a cerca de 118 px dos pés. Com 40 atualizações, a cerca de 158 px na mesma ponte. Nos recibos, os dois lançamentos gastaram oito de energia cada, e o recolhimento entre eles preservou a energia. No Lunavale, o lançamento válido custa três, a fisgada depende de um novo comando com a boia submersa, e clicar cedo não entrega peixe. A rede conserva a captura direta através da boca do aro aos 160 ms; pegar um inseto custa três de energia, e o golpe vazio preserva esse recurso. [Lance curto na ponte](stardew/vara-curta-na-ponte.png) · [Lance longo na ponte](stardew/vara-longa-na-ponte.png) · [Recolhimento na referência](stardew/27-vara-recolher.json) · [Boca do aro e vistas cardinais](../e5_bl049_cardinal/rede_se/README.md)

Além das reproduções do defeito, passaram a regressão do duelo da Aurora, as 54 verificações do cais e as 192 verificações de pesca e persistência no lago, brejo e poço da Aurora. [Percurso do cais](../../../tests/test_e7_lake_pier.gd) · [Pescaria dos três habitats](../e7_poco_aurora/pescaria.md)

Para repetir a bancada, indique uma pasta temporária nova nas variáveis `APPDATA` (Windows) ou `XDG_DATA_HOME` (Linux) e `LUNAVALE_SWEEP_PROFILE`, e execute na raiz do projeto:

```sh
godot --headless --path . --script res://tests/test_e7_sweep_cast_commit.gd
```
