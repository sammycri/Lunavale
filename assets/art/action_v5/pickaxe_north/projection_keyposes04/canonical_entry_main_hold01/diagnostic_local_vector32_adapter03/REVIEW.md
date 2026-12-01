# Convenção localVector32 + novo adapter N — hipótese medida

**A hipótese passa nos endpoints medidos:** C1 E preservada403/403; nova fixture D N normalizada coincide438/438 com a reconstrução localVector32. Não houve implementação de runtime. A N anterior permanece preservada como representação distinta: o novo adapter muda15 destinos raster da ferramenta em relação a ela.

Os gates foram executados em ordem. Primeiro `attempt01_east` comprovou E403 sem nova autoria ou normalização E: origem nativa literalmente(30,37) nos403 casos, zero comandos diferentes, zero alterações de desenho. Foram71 fontes/snapshots estáveis, sem warnings/erros. Só então foi criado `fixture_normalized_N.json`; `attempt02_north` comprovou438 origens com74 fontes estáveis, sem warnings/erros. Ambos executaram no checkpoint `321d3ceebf2071bd9030fb110bd94d0e074449b3`. `summary.json` confere os inputs com os conjuntos anteriores na precisão Vector2 e lista os15 casos alterados.

A reconstrução proposta é a primeira hipótese local: `pivot-registration+Stroke.sample(cópia_originZERO).origin/SCALE`, com operações Vector2. O adapter N usa um valor constante calculado na origem ZERO, proveniente da medição do diagnóstico01. O novo probe recalculou esse valor uma vez em ZERO e exigiu igualdade literal, além de refazer o cálculo local em todos os casos para verificar a invariância. A origem autoral não é recalculada por feet: ela é um par fixo no novo JSON e nas três entradas estáticas0/.1/.2.

| Registro N | Origem nativa |
| --- | --- |
| Analítica original float64, preservada em proveniência | (32,037481527867506;24,960191038778134) |
| Original decodificada em Vector2 | (32,03748321533203;24,96019172668457) |
| Nova representação localVector32 fixa | (32,03748321533203;24,960193634033203) |
| Delta efetivo Vector2 | (0;+0,0000019073486328125), **(0;+1) ULP** |

SHA256 do novo adapter: `7d36542d4ab431a79f3c6ec15a12944ba6c353449b82001af061451608bc1b2b`. Seu bloco `diagnostic_normalization` registra origem analítica, origem decodificada, bits float32 positivos originais/novos, delta ULP, delta float64 bruto, arquivo/hashes de origem e medição em ZERO. `prepare_adapter.py` exige o gate E aprovado, confere fontes e prova que, removida a proveniência e restaurados os três `tool.origin`, o objeto JSON é exatamente o original. A proposta analítica, fixture antiga e todos os PNGs/sockets/perfil ficaram intactos.

| Comparação | E403 original | N438 adapter novo |
| --- | --- | --- |
| Origem da fixture igual ao localVector32 em todos os casos | 403/403 | 438/438 |
| Comandos efetivos divergentes entre fixture e hipótese local | 0 | 0 |
| Mudanças da fixture comparada à representação autoral anterior | 0 | **15** |
| Recusas da implementação atual ao usar essa fixture | 0 | **5** |

As5 recusas atuais N são registradas para impedir uma conclusão incorreta: o Core ainda usa o bind mundial anterior. O diagnóstico não instalou um bind novo nem fez o helper real aceitar o adapter. É a combinação **nova autoria de metadados N + hipótese de cálculo local** que apresenta igualdade neste ensaio; o adapter sozinho não é uma correção aplicada.

Os15 destinos diferentes da N original são95/100/105/110/115,212/217/222/227/232 e331/336/341/346/351. Exemplo95: ferramenta original(0,−28), adapter/local(0,−27). Exemplo212: original(200,172), adapter/local(200,173). Exemplo331: original(−52,−46), adapter/local(−52,−45). São mudanças reais no comando de origem raster, não um epsilon aceito pelo guard. Essa contagem não é uma medição de pixels RGBA finais sob a oclusão; nenhuma captura Main/GPU ou aceitação visual foi realizada.

Working tip e amostra física mundial originais foram retidos, com zero diferenças, e os Strokes/amostras tiveram zero mutações. As palmas continuam os pixels(32,25)/(35,21) na N e os sockets originais na E. Ferramenta/âncoras, densidade, cabeça/corpo/solas, minerais e perfil não foram movidos. Os comandos foram comparados por campos literais e Transform2D efetiva exata, sem tolerância adicionada.

Limite obrigatório: todos os841 inputs desta medição têm **feet==captured_origin**. O termo separado `(captured_origin-feet)/SCALE` dentro do guard0,01 e sua aplicação uma única vez no transform inerte não foram executados. A coordenação/QA definiram esse desenho para revisão antes de código. O futuro `configure` deve pré-validar frames na mesma representação compensada de `resolve`, inclusive preparo, mantendo working tip mundial e guard de origem. Estes dados não aprovam esse caso, relógio, retorno, gesto, contato, Main ou publicação.

Fontes observadas e snapshots estão fechados. Nenhum processo Godot está em execução por esta frente; a coordenação pode liberar edição explícita de MiningPose sem reescrever os resultados históricos deste dossiê.
