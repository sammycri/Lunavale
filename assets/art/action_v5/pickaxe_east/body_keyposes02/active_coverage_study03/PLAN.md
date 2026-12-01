# Plano consolidado proposto — não adotado

## Conclusão

As fontes reais atuais não fecham a janela ativa para todas as origens. Acrescentar G0 resolve as três amostras antigas `.432/.433/.434`, mas não resolve o problema global. Não liberar uma nova ponte isolada a partir daquela grade.

Com a caixa conservadora que inclui o deslocamento admitido de até `.01`, os intervalos fechados certificados são:

| Fonte real | Fases certificadas pelo modelo |
|---|---|
| C1 | `.400000000000..422238668351` |
| G0 | `.422906476183..468946848251` |
| G1 | `.437986276065..468946848251` |
| C2 | `.470606986908..543264587991` |
| D2 | `.677220144195..700000000000` |

Os intervalos completos, sem truncar casas decimais para seleção, estão em `result.json`. Três faixas ficam sem certificado: C1→G0, G0/G1→C2 e C2→D2. Os endpoints dessas faixas são limites conservadores; não são afirmação de que cada ponto nelas falha no motor. A testemunha nativa `.4700` é uma falha real, já preservada pelo QA.

Mesmo com `feet == captured_origin`, a partição sem deslocamento ainda deixa três faixas; desativar o deslocamento admitido não fecha o plano.

## Necessidade e suficiência

Foram construídos contextos float32 em quatro fases: `.4225`, `.4700`, `.5600` e `.6700`. Em cada fase, toda fonte existente possui pelo menos uma origem que força erro maior que 2 px, mesmo descontando a guarda numérica. Para cada par dessas fases há dois alvos primários forçados separados por mais de `4.0085052814` px. Uma única palma fixa válida nas duas fases teria de estar dentro de dois discos de raio `2.0042526407` px disjuntos. Portanto, estas quatro fases exigem **quatro fontes adicionais distintas**, sob as premissas declaradas.

Esse argumento não usa o fracasso de um enclosure como prova de impossibilidade: usa contextos construídos cujo arredondamento fica separado dos limiares pela guarda local. As origens numéricas e todos os limites inferiores estão em `constructive_witnesses` e `pairwise_incompatibility` do relatório.

A busca suficiente testou metas de palmas inteiras e centros em quartos de pixel, sem mover nenhuma palma aceita. A cobertura de menor cardinalidade encontrada no pool/enclosure precisa de seis. Uma solução simples, com metas inteiras, é:

| Meta futura | Palma P | Palma S | Intervalo geométrico fechado suficiente |
|---|---|---|---|
| T1 | `(28,38)` | `(36,36)` | `.406134..446089` |
| T2 | `(27,40)` | `(35,38)` | `.446757..493789` |
| T3 | `(29,42)` | `(37,40)` | `.521665..587709` |
| T4 | `(31,42)` | `(39,40)` | `.566109..632153` |
| T5 | `(33,42)` | `(40,40)` | `.588331..654376` |
| T6 | `(35,42)` | `(43,40)` | `.632776..698820` |

São **metas, sem PNG ou braço existente**, e não seis poses autorizadas. Os spans desta tabela são apenas apresentação arredondada; as provas usam os números completos do JSON. A busca não certifica que uma cadeia anatômica adequada possa ser desenhada para todas essas metas nem que seis seja o mínimo fora desse pool. O resultado é **limite inferior 4 / limite superior geométrico 6**; o mínimo absoluto permanece aberto.

## Uma cronologia comum possível no modelo

Como demonstração de suficiência, e sem olhar a origem mundial, existe esta escolha comum de fontes. Cada intervalo e as duas fontes de cada emenda foram conferidos nos enclosures fechados; ainda não é uma agenda de clip instalada:

| Fonte/meta | Intervalo proposto |
|---|---|
| C1 | `.400..414` |
| T1 | `.414..430` |
| G0 | `.430..442` |
| G1 | `.442..460` |
| T2 | `.460..482` |
| C2 | `.482..532` |
| T3 | `.532..577` |
| T4 | `.577..621` |
| T5 | `.621..644` |
| T6 | `.644..688` |
| D2 | `.688..700` |

Uma futura agenda poderia usar intervalos semiabertos e D2 fechado no fim; nada foi adotado. O teste atual inclui ambos os lados das emendas fechadas, sem esconder igualdade. G1 foi mantida nessa demonstração apesar de sua cobertura geométrica estar contida na de G0: a escolha artística entre elas não será decidida por essa métrica isolada.

## Revisão explícita da contagem

O plano histórico de 14 não foi reescrito. Hoje existem oito fontes candidatas A/B/L/C1/G0/G1/C2/D2. Mantendo as quatro lacunas de preparação ainda não produzidas do plano anterior, esta solução suficiente propõe **8 existentes + 6 ativas futuras + 4 preparos futuros = 18 fontes únicas**. Isso requer uma revisão explícita do planejamento antes de qualquer autoria. Mesmo o limite inferior de quatro ativas levaria a 16 nessa contagem, mas as quatro preparatórias são uma estimativa histórica, não um mínimo provado; 16 não é um limite absoluto do ciclo inteiro.

Não se propõe preencher automaticamente 18 fontes. A decisão seguinte deve consolidar o envelope de autoria e a viabilidade anatômica dessas seis metas; a coordenação pode optar por outro pool/meta, desde que prove a cobertura global antes da arte. A quantidade proposta deve ser revista se a atuação exigir ombros, tronco ou fonte de apoio distintos; nenhuma pose pode ser escolhida pela posição mundial para esconder uma lacuna.

## Gates restantes

1. Revisar este modelo, guardas e contagem; decidir a revisão do plano antes de nova ponte.
2. Concluir a cauda curta, sem mudar cabeça, grips, aresta ou alcance. O PNG longo atual está rejeitado visualmente.
3. Se autorizadas no futuro, desenhar poucas poses reais e medir a pele/palmas em cada fonte; reexecutar o enclosure com essas coordenadas efetivas. Metas ideais não substituem essa medição.
4. Resolver preparação e troca de mão, quinas e esforço corporal, depois validar a seleção real do clip em todo intervalo. Capturas de hold não provam isso.
5. Avaliar a retirada com o relógio existente: o caminho até `.7` é percorrido em 294 ms na ida vazia e revertido em 126 ms. A escolha de fontes deve funcionar no visual_time reverso e ler como extração, não como rebobinar mecanicamente o golpe. Este estudo não altera nem aprova esse ritmo.

Nenhuma etapa acima foi executada por este plano. Não há nova arte, perfil, solver, catálogo, clip, Main, importação ou captura.
