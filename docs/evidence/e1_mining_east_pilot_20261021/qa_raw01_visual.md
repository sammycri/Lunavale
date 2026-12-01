# QA visual — primeiro lote de cinco corpos

21/10/2026. **REPROVADO; sem liberação para integrar o ciclo ou montar perfil artístico.** Examinei separadamente os cinco originais64×64 por `view_image` em tamanho nativo e depois por `pixelart_workbench inspect` em4× nearest, somente leitura. A análise ampliada é auxílio; as falhas maiores já aparecem em1×. Nenhum PNG foi editado, nenhum job foi enviado e nenhum motor foi executado por este QA.

| Pose / fonte preservada em `assets/art/action_v6/mining_east_pilot01/raw01/` | SHA256 |
| --- | --- |
| `00.png` / E0 | `ef4cd3c6277c5204b310384f697b31cd04494c41178bf1f9534424b8d66b02a7` |
| `01.png` / E1 | `44d11cda88672e1a1009d21c653af7e3a14cece0a01cf355e5fb04630fbeb7de` |
| `02.png` / E2 | `2ef7265777fbe12ed3524a35c776ee48efaa78d5f199c0ac2f9cd967a46c3811` |
| `03.png` / E3 | `77f752223ff02c6d566107ee95c0d4477087884d36abb9baed16c578a210e4e7` |
| `04.png` / E4 | `c9c2a8e32414bdd35cb77188f75c1c7c85834b1615d3a95541a5bd4a67f91cb6` |

As inspeções4× retornaram os IDs de preview `c30a2015-3b42-405b-b3bf-532b2ef5e6bb`, `37eaf656-7d36-44bb-8ea9-ca5625e76728`, `e51ae22d-e8ee-49f1-8e68-91d83c8b20d9`, `9b5821ea-bc78-4f24-9c0c-f599f798fe0c`, `5dd3e98c-7f43-42d9-8def-8e764b40a8ee`, na mesma ordem. São previews de inspeção, não variantes editadas. O pedido inicial de crop0,0,64,64 foi recusado pelo CLI por usar endpoints inclusivos; a inspeção correta foi0,0,63,63. Não houve operação de melhoria/geração.

## Falhas visuais por pose

| Pose | Observação nos pixels | Consequência para o aceite |
| --- | --- | --- |
| E0 | Mãos/cuffs formam um volume diante do rosto; braço próximo sobe pouco e a silhueta não cria carga alta acima/ao lado da cabeça. Tronco e pernas quase neutros. | Não comunica preparação pesada. A possibilidade de oclusão da mão distante não autoriza chamar o agrupamento no rosto de carga correta. |
| E1 | Mãos continuam perto da face. Há forma alongada de cabo/objeto atrás/acima do cabelo, além do corpo. | Falha a condição de corpo com mãos vazias e não resolve a carga que faltou emE0. A identidade de cada junta oclusa não pode ser certificada pela ocupação alpha. |
| E2 | Um cabo marrom sai das mãos e chega a uma cabeça cinza, pintados na mesma PNG corporal. | Falha inequívoca de separação: a picareta própria não poderá ser trocada usando o mesmo corpo; sobrepor o equipamento aprovado duplicaria objetos. |
| E3 | Repete cabo e cabeça cinza embutidos. Há elevação de uma bota, mas tronco/quadril permanecem pouco atuantes e a postura não comunica transferência de peso/assentamento pesado de forma convincente. | Falha de fonte limpa e atuação. Não afirmo ausência total de movimento da perna: a bota levantada existe; o problema é a ação corporal e o apoio insuficientemente legíveis. |
| E4 | Herói empunha um cabo longo com cabeça cinza diante do corpo. O gesto se parece com segurar o objeto baixo, não com liberar uma mão e recompor o idle. | Falha da recuperação de mão livre e da ferramenta separada. Não há emenda validada ao idle. |

A identidade geral do jovem de cabelo castanho, roupa verde/teal e botas marrons é reconhecível, assim como a escala aproximada. Esse acerto parcial não libera qualquer uma das poses: o conjunto não fornece as cinco chaves pedidas. Nenhum socket ou erro de pega calculado substitui essas falhas visíveis. Não foi feita medição que pretenda localizar cotovelos, palmas ou joelhos escondidos pelo bitmap.

## Próximo gate, antes de outro gasto

A hipótese de que a palavra `mining` favoreceu ferramenta embutida é plausível, mas não demonstrada por este único lote. Usar uma ação neutra de exercício com mãos vazias pode ser uma tentativa controlada; não garante que o serviço obedeça. A revisão3 ainda precisa de JSON/brief congelados e gate estrutural antes do único novo lote permitido pela coordenação, com custo confirmado dentro das3 incluídas restantes eUS$0.

Para revisar esse guia: elevar mãosE0/E1 preservando braços alcançáveis, identidade e a distância rígida de8px entre palmas nos quatro primeiros guias; permitir oclusão coerente da mão distante sem pintar mão extra sobre a face; dar atuação ao tronco/quadril/joelhoE3 com apoio legível e pivô estável; manterE4 de mão distante livre próxima ao idle. Não alterar o corpo para caber a ferramenta, não relaxar tolerância de pega e não remover o objeto embutido por máscara para fingir que recebemos corpos limpos.

Depois do retorno, as cinco PNGs limpas devem passar novamente pelo gate visual de [qa_plan.md](qa_plan.md). Só depois se avaliam palmas reais, camadas de oclusão, ferramenta curta separada e ciclo contínuo. O resultado sintético do harness não libera estes PNGs, nem encerra BL-011.05/E1.
