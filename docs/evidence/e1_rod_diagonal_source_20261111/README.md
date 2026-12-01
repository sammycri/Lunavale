# Vara, seis novas vistas

Oeste, norte, sudeste, sudoeste, nordeste e noroeste têm lançamento, espera e nove percursos de recolhimento próprios. Cada perfil reúne 16 poses ativas e o repouso original da direção. As poses foram desenhadas no modo manual do Workbench. As máscaras, mãos, pontas e profundidades seguem cada corpo direcional.

| Vista | Fonte verificada | Revisão |
| --- | --- | --- |
| Oeste | [migração](../e1_rod_west_source_20261111/migration01.json) | A primeira pega escondia o cabo na manga. A [correção](../e1_rod_west_source_20261111/raw_k0fix_audit03.json) move a pega dois pixels e preserva as quatro camadas do corpo. |
| Norte | [migração](../e1_rod_north_source_20261111/migration01.json) | O braço afastado passa atrás do tronco. A [revisão F/G](../e1_rod_north_source_20261111/selected01.json) mantém a vara visível ao sair de trás da cabeça e segue a direção do recolhimento baixo. |
| Sudeste | [migração](se/migration01.json) | A ponta avança em diagonal abaixo do corpo. |
| Sudoeste | [migração](sw/migration01.json) | [Máscaras revisadas](sw/revision_gate02.json) removem sobras da manga antiga. Os 16 conjuntos da vara, os pontos de ancoragem e a cabeça foram preservados. |
| Nordeste | [migração](ne/migration01.json) | Apoio por trás do tronco e ponta projetada acima da mão. |
| Noroeste | [migração](nw/migration01.json) | Apoio por trás do tronco e vara autoral voltada à margem noroeste. |

O [manifesto com 305 arquivos fixados](native_profiles01.json) reúne os perfis, PNGs e dependências da [bancada nativa](../../../tests/review_rod_directional_cohort01.gd). A coordenação verificou 4.797 controles lógicos e 4.861 no modo gráfico com foco, com 21 capturas. A transição K3→K4 ainda precisa de revisão junto à linha e à boia no controlador. O [ensaio do controlador](../e1_rod_family_Main_20261111/README.md) usa a mesma família de fontes.

Os recibos do Workbench, as seleções e as receitas preservam a procedência de cada camada. As primeiras tentativas do oeste, norte e sudoeste foram mantidas como evidência das correções. O jogo normal ainda usa suas famílias publicadas.

