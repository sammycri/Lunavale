# Pedra Clara na prévia da E3

O ateliê de Mara abriu a leste do guincho no oitavo lote do BL-024. [Interior, comércio e mostruário](../e3_bl024_mara01/README.md)

Quinto lote do BL-023, integrado em 23/11/2026. Na prévia `./tools/play.ps1 -E3Preview`, saia da praça pelo norte. O guincho marca o pátio de carga de Pedra Clara. Seus trilhos seguem pelo galpão até as lanternas da Aurora. O caminho sudoeste leva ao piso de calcário do Santuário dos Ecos. O mapa mostra o guincho e a direção da mina.

O guincho usa um sprite original com apoio físico no plinto de calcário. Os blocos baixos e os marcos do santuário têm contato na base. A trilha de trilhos acompanha o pavimento até a entrada existente. A arte do terreno continua pelas bordas visíveis e as travessias usam os limites do mapa jogável. [Arte, geometria e prompt do ImageGen](../../../assets/art/e3_pedra_clara/quarry_hoist.geometry.json) · [Composição da pedreira](../../../scripts/e3_pedra_clara.gd)

| Captura | Verificação |
| --- | --- |
| [Guincho e pátio](01_guincho.png) | Escala do marco, trilhos e placas legíveis. |
| [Santuário dos Ecos](02_santuario.png) | Piso transitável entre os marcos de calcário. |
| [Aurora fechada](03_aurora_fechada.png) | Pista de Rony na primeira aproximação. |
| [Aurora aberta](04_aurora_aberta.png) | Trilhos contínuos, boca iluminada e acesso físico. |
| [Retorno](05_retorno.png) | Chegada a Pedra Clara pela escadaria. |
| [Mapa](06_mapa.png) | Referência do guincho, rota da Aurora e posição atual. |

O teste gráfico partiu de Nova história, abriu a interação do Santuário dos Ecos e chegou à Aurora fechada. A conversa com Rony no Brejo liberou a entrada. O percurso voltou a Pedra Clara, entrou a pé no primeiro piso, confirmou a subida pela escadaria e salvou na superfície. A recarga preservou o acesso e o jogador voltou à praça. Foram 7.444 quadros simulados e 6.768 eventos de entrada. [Teste dos exteriores com `--stone`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt)

Os ensaios de recompensas físicas e de incursão passaram na prévia E3. Cobriram dano parcial de cobre, quebra, coleta e persistência, além de esquiva e combate no primeiro piso, retorno e próxima expedição. A E2 passou nas 74 verificações da rota e nas 24.778 verificações do terreno. [Coleta e mineração](../../../tests/test_e2_ground_loot.gd) · [Incursão](../../../tests/test_e2_mine_incursion.gd)
