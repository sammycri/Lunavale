# Piloto de alcance nordeste no cobre 2×2

O ensaio separou a rotação curta, feita em torno da palma dominante, de três poses com ajuste local de punho e antebraço. As cinco opções rodam a mesma picareta rígida. A última também avança o cabo 2 px à direita e 1 px para baixo. O recorte usa apenas cores do corpo assinado e modifica pixels nas linhas 36 a 42. A cabeça, os quadris, as pernas e os pés têm os mesmos pixels do quadro de base. O teste conferiu as duas pegas nos recortes e na composição original. [Prévia comparativa 2×](nordeste_impacto_2x.png) · [Atlas de poses](impact_grips01.png) · [Conferência das mãos e do aço](impact_grips01.json)

| Faixa | Passo | Piloto K2 | Ângulos e translação |
|---:|---:|---|---|
| 0 | 44 | Palma original | +8°, (0, 0) |
| −7 | 40 | Palma original | +8°, (0, 0) |
| −7 | 41 | Palma original | +18°, (0, 0) |
| −7 | 42 | Ajuste no punho de apoio | +22°, (0, 0) |
| −7 | 43 | Ajuste no punho e na manga de apoio | +28°, (0, 0) |
| −7 | 44 | Duas pegas e antebraço | +28°, (+2, +1) |

A escolha acontece após a admissão de uma célula inteira no canto noroeste da reserva assinada. O piloto exige K2 em primeiro plano, a pose base de alcance para a esquerda e ausência de contato físico anterior no próprio K2. Testa as cinco poses em ordem e congela a primeira que mantém as duas palmas no cabo e encosta o aço por uma borda ou sobreposição dentro da célula escolhida. A rocha continua na mesma posição e os controles da célula (17, 4) seguem a apresentação original. A alternativa na rocha de controle histórica foi aferida no CPU. O código nativo privado só habilitou o piloto para o cobre autoral. [Busca de rotação](search_grip01.py) · [Adaptador privado](northeast_reach01.gd.txt)

## Repetição por teclado

Uma cópia isolada do Main com cobre autoral executou oito sessões, com a posição curta e a longa em cada nível de picareta. Cada sessão percorreu as três faixas do piso gerado e repetiu 135 posições. Preservou 52 gestos livres, a célula dos 83 golpes admitidos e o tipo, ponto e profundidade das 77 marcas que já existiam. As outras seis marcas passaram a tocar a borda em (561,5, 103), dentro de (17, 3), no K2 a +10 aos 140 ms. O ensaio não observou contato antes do impacto nesses seis casos. Preservou os 26 contatos em (17, 4), inclusive os quatro já desenhados na célula vizinha.

As oito transações reais debitaram 4 de energia uma vez, com um callback e o mesmo ponto previsto. A inicial reduziu o minério de 2 para 1 HP. As três melhorias quebraram a reserva e entregaram um cobre e 8 XP. As verificações independentes dos relatórios conferiram as posições dos pés com o ensaio anterior dentro de 0,00001 px. A primeira tentativa curta e longa já fechava o contato, mas conservava uma asserção herdada de sudeste. O teste definitivo corrigiu essa asserção. [Recibo](native_receipt01.json) · [Relatórios nativos e cópias exatas](native_reach01.zip)

O atlas desta rodada abrange K2. Nos três recortes maiores, o K3 volta à pose base. A continuidade visual do recolhimento ainda precisa de uma prova animada, sobretudo na rotação de +28° com translação, antes de integrar a família. A prévia desta pasta compara quadros estáticos e o teclado foi exercitado em modo sem janela. O Main, os scripts compartilhados e a publicação instalada não receberam o piloto.

## Reprodução

Use uma saída nova no projeto principal com o Godot console e Pillow disponíveis.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01'
python -B "$work/build_grips01.py"
python -B "$work/run_reach01.py" --godot $godot --output test-results/e1_ne_reach_review01
python -B "$work/archive_reach01.py" test-results/e1_ne_reach_review01
~~~


O [recolhimento integrado](recovery01/README.md) suavizou a volta das seis posições e preservou as duas mãos no cabo. A cobertura no cobre autoral é a faixa de 135 posições medida no piso de teste. A [classificação dos 106 apoios próximos](attainability01/README.md) confirmou que 88 chegam por teclado e congelam a célula do cobre. A colisão da própria reserva bloqueia os outros 18.
