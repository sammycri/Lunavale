# Picareta S — proposta de fonte e envelopes do rig

21/10/2026. **Proposta para revisão; não há sprite, anchors existentes ou perfil S aprovado.** As duas pranchas são diagramas geométricos explicitamente rotulados. Não são pixel art de jogo nem composição Main. O inventário anterior de23 arquivos permanece intacto.

## Projeção e ferramenta planejadas

Proponho **canvas40×56**, densidade47/56 e haste oblíqua muito estreita em escorço moderado. A cabeça de aço tem olhal, duas pontas afiladas e plano frontal/espessura próprios da vista sul; não uma barra plana de enxada. A prancha `tool_projection_diagnostic.png` mostra somente eixos, envelope e planos em arame, sem preencher material. A fonte futura precisa ser desenhada de novo; nenhuma imagem E foi girada e N não foi invertida.

| Meta nativa da fonte futura | Centro / região planejada | Situação |
| --- | --- | --- |
| P, pega primária | (18;22), madeira em x17..20/y21..24 | Ainda não existe pixel para validar. |
| S, pega secundária | (18,6667;29), madeira em x18..21/y28..31 | Fracionário sobre o eixo; confirmar sobre a haste real. |
| Aresta de trabalho | (30;44), aço em x29..31/y43..45 | Deve pertencer à ponta/bevel real, sem colisor em vazio. |
| Olhal nominal | (20;43) | Referência da projeção, não âncora física nova. |
| Extremidade da haste | (16,25;3,625) | Meta proporcional, não alpha já autorado. |

Eixo: extremidade→P→S→olhal. Largura de madeira em torno de3 pixels nativos; envelope opaco planejado x8..32/y2..49, com margem transparente no canvas. O envelope não é uma máscara imposta à fonte. O metal precisa conservar massa, duas pontas e curvas coerentes; o pequeno plano em arame não substitui essa revisão artística.

A razão projetada da haste é **0,878959**: P→olhal21,095 nativos contra24 em E; P→S7,032 contra8; extremidade→P18,458 contra21. São as mesmas posições proporcionais ao longo da haste, sem alongar cabo para alcance. A referência da extremidade E usada é o pixel opaco(14;53), não(14;54), que é transparente. P→aresta resulta25,060 nativos contra25,080 em E. Essa comparação limita uma extensão artificial; não afirma reconstrução3D calibrada de todo o metal.

Paleta-alvo literal E/N: contorno `#242a2a`; madeira `#593b29`, `#8b5b34`, `#bd8a4e`; aço `#49585d`, `#788c8f`, `#b9c8bd`. A luz deve descrever face/espessura sul com esses tons, sem copiar a distribuição de luz da vista lateral.

## Envelopes próximo, médio e distante

Um único ângulo diagnóstico global de **+28,61046°** leva o vetor P→aresta planejado(12;22) ao eixo sul. Esse valor é uma meta autoral comum, escolhido antes de qualquer minério; não mira alvos nem define uma curva ativa. A ponta segue a referência geométrica `(0,r−12)`. Duração0,42s, alcance25 e plano12 continuam requisitos existentes, mas nenhuma fase, cadência ou mínimo de alcance foi escolhido neste estudo.

Conversão corporal: `native=(32;60)+world/(47/56)`, registro S(0;0) aplicado uma vez. O pivô e os pés mundiais ficam fixos. Os contatos das botas de referência(25,5;59)/(35,5;58) são amostras do desenho, não medições de ossos. As mãos abaixo são derivadas da ferramenta rígida planejada; ombros/cotovelos são **metas de postura futura**, não sockets medidos em um corpo aprovado.

| Envelope ilustrativo | Ponta mundial | P nativo corporal | S nativo corporal | Ombros P / S propostos |
| --- | --- | --- | --- | --- |
| próximo, r8 | (0;−4) | (32;30,174) | (29,233;36,639) | (40;29) / (24;29) |
| médio, r16 | (0;+4) | (32;39,706) | (29,233;46,171) | (39;35) / (25;35) |
| distante, r25 | (0;+13) | (32;50,429) | (29,233;56,894) | (38;43) / (26;43) |

As cadeias de referência conservadoras vêm dos comprimentos projetados E: primária7,02+8,85; secundária8,06+7,29 nativos. Não são medições anatômicas S3D. As soluções escolhidas deixam os cotovelos para fora de cada ombro; o outro ramo aproximaria um cotovelo da cabeça/centro e não é o ramo proposto.

| Envelope | Cotovelo P / S nativos propostos | Folga primária / secundária até extensão máxima |
| --- | --- | --- |
| r8 | (38,743;35,906) / (21,945;36,794) | 7,784 / 6,091 nativos |
| r16 | (40,589;41,838) / (22,794;42,752) | 7,435 / 3,404 nativos |
| r25 | (40,794;49,440) / (24,954;50,992) | 6,320 / **1,085 nativos** |

`S_envelopes_diagnostic.png` expõe a atuação necessária: ombros descem29→43 nativos por **flexão de quadril/joelhos e inclinação real de tronco**, com cabeça/nuca acompanhando o pescoço e botas fixas. Não há proposta de deslocar o bitmap inteiro ou manter torso idle enquanto os sockets descem. Quadril, joelhos e círculo da cabeça são metas esquemáticas de espaço; seus comprimentos/volume e peso ainda não foram certificados em desenho.

As estimativas de duas articulações fecham nos três envelopes e numa exploração intermediária sem tempo. A menor folga é1,085 nativo/0,910 lógico na secundária distante, estreita para rasterização e palmas. Isso **não aprova anatomia**: a forte compressão do torso precisa convencer antes de um ciclo, e cotovelos, mangas e palmas reais poderão revelar bloqueio que os segmentos não mostram. Não relaxei comprimentos para obter a solução.

## Limites que continuam bloqueando uma guia física aprovada

- **r8 não é mínimo adotado.** Em r0/r4, sondas adicionais colocam a primária em y20,642/y25,408 nativos, dentro/junto da região inferior da cabeça idle. A postura próxima atual não demonstra passagem/pegada legível nesses pontos. Não excluo essas aproximações para fazer o plano passar: a faixa natural S das quatro faces ainda precisa ser medida pelo caminho normal, depois de existir a fonte/hipótese. Se exigir esses raios e não houver postura honesta, o rig deve ser revisto.
- **Cabo e rosto:** a cauda planejada sobe atrás da cabeça em S. A hipótese de partição fixa y0..20 atrás / y21..55 à frente cobre a fonte inteira com a mesma transformação; P está em y22. Apenas palmas/cuffs próprios podem ficar na frente. A face não pode ganhar uma janela de alpha, nem a ferramenta inteira ser promovida para ocultar erro. A partição ainda precisa do contorno real e revisão no compositor; não está instalada.
- **Contato e pernas:** perto da base, a cabeça útil cruza a faixa de joelhos/botas e parte do cabo fica diante do torso. O minério ao sul pode ocultar essa zona. O aço lateral planejado poderá ajudar a leitura, mas um diagrama não prova isso. Exigir entrada/contato/saída reconhecíveis com oclusão real; não garantir ponta sempre visível nem substituir leitura por marcador.
- **Física:** a caixa translacional2×3, alcance25, plano12 e solver permanecem intocados. Não transformei o envelope em trajetória, não consultei um alvo para escolher ângulo e não aumentei collider. As posturas são referências espaciais sem fases e não constituem um prefixo/retorno validado.

Próximo gate solicitado: revisão desta proporção/projeção, da compressão distante e do risco próximo pela coordenação. Só depois, se autorizado, uma única fonte isolada gratuita no Workbench, com original/receita/anchors efetivamente opacos. Sem corpo novo, lote, ciclo, perfil ou matriz antes da revisão da fonte.

## Rastreabilidade e escopo

`proposal.json` declara canvas, zonas, paleta e metas; `feasibility_estimates.json` guarda valores e limites; `plan_geometry.py` calcula e desenha somente diagramas diagnósticos. Os hashes identificam E/N/idleS e o inventário fechado, sem baseline de runtime/importação. `index.json` fecha somente este estudo novo. Zero sprites/pixels de jogo, Workbench, jobs, gerações incluídas, USD, Godot, testes, GPU, API, perfil, catálogo, projeto ou backlog alterados.
