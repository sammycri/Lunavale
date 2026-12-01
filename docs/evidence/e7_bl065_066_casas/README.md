# Proporções externas e mobiliário residencial

As fachadas de Amélia, Ema e Iara e Nara ganharam paredes e batentes proporcionais ao herói de 47 unidades no mundo. Os três sprites usam a escala comum de Lunavale. O acesso de Amélia conserva a soleira. Os acessos de Ema e das irmãs avançaram 14 unidades para leste para dar espaço entre os telhados e alinhar a aproximação. A colisão fica na base e recua na abertura da porta.

| Casa | Altura da fachada anterior → atual | Altura da porta anterior → atual | Captura |
| --- | --- | --- | --- |
| Amélia | 94,0 → 125,9 | 41,1 → 55,4 | [Alameda](amelia-fachada.png) |
| Ema | 78,1 → 126,7 | 42,0 → 62,9 | [Passarela](ema-fachada.png) |
| Iara e Nara | 85,6 → 131,8 | 36,1 → 64,6 | [Lago Sereno](irmas-fachada.png) |

Os interiores usam novas peças ligadas aos moradores. Amélia tem um aparador de fólios, uma cadeira de leitura e um móvel de entrada. Ema tem baú de mantas, cadeira de costura e lavatório perto do acesso. A sala das irmãs tem aparador de cartas náuticas, assentos junto à mesa e banco para guardar sapatos. A casa de Inês tem amostras de campo em uma estante e um banco baixo. Na Fazenda, a louceira fica junto à cozinha e a mesa da reforma recebeu assento. Na Casa das Marés, o banco com botas fica perto da saída, com a passagem para Lume livre. [Amélia](amelia-interior.png) · [Ema](ema-interior.png) · [Iara e Nara](irmas-interior.png) · [Inês](ines-interior.png) · [Casa das Marés](casa-das-mares.png)

As três artes de fachada e os 12 recortes do atlas partiram da ImageGen integrada, com referências autorais de Lunavale. Os manifestos registram os prompts, medidas e hashes da arte exportada. [Fachada de Amélia](../../../assets/art/e3_lunavale/amelia_cottage_front_v2.geometry.json) · [Fachada de Ema](../../../assets/art/e3_brejo_manso/ema_cottage_front_v2.geometry.json) · [Fachada das irmãs](../../../assets/art/e3_lago_sereno/lake_sisters_cottage_v2.geometry.json) · [Atlas dos móveis](../../../assets/art/farm_v5/household_furnishings_v2.json)

## Verificação

- Na Godot 4.7.2 em Compatibility com RTX 3060 Ti, as rotas gráficas de Amélia, Ema, das irmãs e de Inês passaram com entrada, retorno, rotinas e retomada. As capturas usam 960×540 e perfis de progresso isolados.
- A auditoria de interiores conferiu 29 plantas, 24 moradores e 5.712 destinos. A vitrine do Arquivo é desenhada a partir das coleções da partida. A auditoria conserva a conferência de sua colisão e pede textura apenas aos móveis do atlas.
- A Fazenda e a Casa das Marés passaram a regressão de reforma e decoração, com caminhos até marcadores e saída, além de reteste de instalação e persistência das peças. O teste das quatro plantas-base passou 562 verificações.

Os ensaios de região usaram os argumentos `--e3-preview --interior-audit`, `--e3-preview --home-decor` e `--e3-preview` com `--amelia-home`, `--ema-home`, `--sisters-home` e `--ines-home`. As evidências técnicas cobrem as casas revisadas, com o parecer artístico do conjunto previsto em BL-022.04. [Roteiro das rotas](../../../tests/test_e3_exteriors.gd) · [Contrato das plantas-base](../../../tests/test_interiors.gd) · [Resultados](validacao.txt)
