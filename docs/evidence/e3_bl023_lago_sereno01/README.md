# Lago Sereno na prévia da E3

A oficina de Nara e Gaspar abriu a oeste da banca de Iara no décimo primeiro lote do BL-024. [Interior, rotinas e reparo do píer](../e3_bl024_boats01/README.md)

Segundo lote do BL-023, integrado em 23/11/2026. Abra `./tools/play.ps1 -E3Preview` e saia da praça pelo leste. A trilha passa pelas redes em secagem e pela margem. A bifurcação ao norte leva à Banca de Iara e ao Santuário das Águas. O caminho junto à água termina no píer.

A banca ganhou uma fachada própria com telhado de ardósia, janela de pesca, boias sob o beiral e soleira na escala do herói. O contorno da margem governa a colisão e as posições de arremesso. O desenho do lago continua além da borda jogável para preencher o enquadramento da pescaria. A superfície transitável do píer usa o mesmo retângulo das tábuas. [Arte e prompt do ImageGen](../../../assets/art/e3_lago_sereno/fishing_shop.geometry.json) · [Geometria da margem e do píer](../../../scripts/e3_lake_sereno.gd)

| Captura | Verificação |
| --- | --- |
| [Saída leste da praça](01_saida_leste.png) | Sinalização antes da transição. |
| [Redes em secagem](02_redes.png) | Atividade de pesca incorporada à margem. |
| [Banca de Iara](03_banca.png) | Silhueta, proporção e separação do arco do santuário. |
| [Píer](04_pier.png) | Acesso a pé da margem à água. |
| [Boia na fisgada](05_boia.png) | Linha, boia e água contínua no enquadramento. |
| [Santuário das Águas](06_santuario.png) | Chegada pela trilha ao norte do píer. |
| [Mapa](07_mapa.png) | Banca, píer, santuário e indicação de volta pelo oeste. |

O ensaio gráfico abriu Nova história, cruzou a praça a pé, pegou a vara com Iara e lançou a linha de dentro do píer. Conferiu que a água ao lado do piso bloqueia o jogador e que a boia cai em água aberta. Um novo comando na fisgada concedeu dois peixes com um único recibo. O ensaio abriu o santuário, consultou o mapa, salvou, carregou e voltou à praça a pé. O percurso completou 3.980 quadros simulados e 4.117 eventos de entrada com dados isolados. [Teste dos exteriores com `--lake`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

O lote entrega o exterior e o acesso à pesca. A revisão dos sete exteriores acrescentou lanternas e refez o enquadramento da margem. O primeiro lote do BL-024 abriu a banca para atendimento e integrou a rotina de Iara através da porta. [Píer ao anoitecer](../e3_bl023_praca01/09_lago_ao_anoitecer.png) · [Interior e rotina de Iara](../e3_bl024_iara01/README.md)
