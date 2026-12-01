# Casa de Dora e Téo

Na prévia E3, entre na **Cozinha de Dora** pela fachada a sudeste do poço da praça. Do salão, atravesse o corredor a leste. O quarto de Dora fica ao norte e o de Téo ao sul. A moradia usa o mesmo endereço da cozinha no progresso salvo. [Planta e rotina noturna](../../../scripts/e3_dora_kitchen.gd) · [Rotina de Téo](../../../scripts/e3_community_school.gd)

Dora conserva as receitas de família na cômoda. Téo guarda desenhos ao lado de um sapo de pano no armário baixo. Os dois móveis foram produzidos com ImageGen a partir da direção visual da cozinha. As camas e janelas reaproveitam o acervo doméstico. [Cômoda e prompt](../../../assets/art/e3_lunavale/dora_recipe_bureau.source.json) · [Armário e prompt](../../../assets/art/e3_lunavale/teo_toy_cupboard.source.json)

| Captura | Verificação |
| --- | --- |
| [Corredor](01_corredor.png) | Ligação do salão aos dois quartos. |
| [Quarto de Dora](02_quarto_de_dora.png) | Cômoda, cama e ponto em que Dora se recolhe. |
| [Quarto de Téo](03_quarto_de_teo.png) | Armário de desenhos e sapo, cama e espaço de circulação. |
| [Recarga](04_recarga_no_quarto.png) | Continuar mantém jogador e moradores na ala. |

O teste ajustou o relógio para observar a saída de Téo da escola por duas soleiras, a passagem de Dora do fogão ao quarto e a saída de Téo pela manhã. Validou paredes, bases dos móveis, entrada nos dois quartos, recarga, fogão e retorno à praça. A cozinha, a escola e a praça passaram nos retestes. As poses de descanso e gestos próprios seguem no BL-025. A agenda completa segue no BL-026. [Teste com `--dora-home`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
