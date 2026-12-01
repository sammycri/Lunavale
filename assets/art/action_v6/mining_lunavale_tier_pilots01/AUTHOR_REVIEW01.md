# Leitura autoral dos nove pilotos nativos

23/10/2026. **Encaminhamento para QA independente; nenhum aceite artístico final.** Os30 downloads são originais verbatim: nove PNGs, nove NPZs, nove GIFs e três receitas completas. Nenhuma imagem de jogo foi pintada, recortada, regravada ou substituída localmente. Os desenhos anteriores e suas fontes permanecem congelados.

## Resultado de integridade

`native_witness02.json` registra931 verificações e zero falhas nos45 crops. Alpha, contorno tinta, madeira inteira, pixels das pegas e working-edges são idênticos ao starter correspondente. O hardware está exclusivamente no metal original, fora da vizinhança de um pixel de P/S/aresta; não surgiram componentes isolados. A camada base recompõe exatamente a geometria aprovada com a paleta do material; base+hardware recompõe literalmente a PNG baixada. Os dois layers têm cinco frames e a dimensão local correta. Cada paleta por tier usa somente os oito valores autorizados; nenhum alpha parcial ou luz fora do metal.

As nove GIFs têm cinco frames e durações100/40/40/220/80ms, total480ms de transporte nativo. Isso não altera475ms de gameplay/contatos140ou190ms; nenhum clip corporal foi montado nesta tarefa. As receitas nativas devolvidas mantiveram as cenas pedidas literalmente. Todos os arquivos baixados e as29 fontes anteriores permaneceram iguais antes/depois.

## Leitura visual e ressalvas

Foram lidas as três pranchas `evidence02/*_materials_native4x.png` e as três `*_materials_CPU47_1x.png`, com todos os cinco slots e starter como comparação. As pranchas ampliadas usam nearest e só exibem pixels existentes. As CPU47 aplicam47/56 à ferramenta numa prancha analítica; **não são uma captura do renderer com corpo, rotação, mão ou oclusão**. Essa composição ainda precisa ser validada pela root.

- **Cobre:** material quente imediatamente distinguível nas três direções. A faceta e o ponto de encaixe acompanham os planos visíveis, sem virar uma cabeça maior. O desenho da madeira permanece estável. O contraste colorido contribui bastante para a identificação; não substitui revisão do encaixe.
- **Ferro:** o colar/bevel interno pode ser lido ampliado, especialmente na face S, mas a proximidade da aparência do starter é perceptível em1×. A diferença não pode ser aprovada só porque existem novos comandos ou hashes. É preciso julgar com o personagem se o acabamento reforçado é suficientemente legível.
- **Lunar:** o acento turquesa permanece dentro do metal e acompanha o giro, sem aura. NoN é apenas um canal curto: não forcei um símbolo lunar frontal numa face estreita. Em1× esse detalhe também é discreto; requer a mesma leitura independente antes de propagar.

Dependendo da pose/material, somente3a5 pixels diferem da sua camada base colorida, embora o hardware declarado tenha4a8 pixels. Isso não é um defeito por contagem, mas explica por que integridade e padrões diferentes não garantem leitura construtiva. Os nove pilotos podem ser retidos se ferro/lunar parecerem somente uma rampa de cor ou se o hardware virar ruído na composição real. Não executei novo render para mascarar essa incerteza.

## Próxima decisão

QA independente dos nove materiais, seguido da composição com o personagem no mesmo gesto e troca de tier, antes de expandir às outras cinco direções. O master starter permanece aprovado apenas no seu escopo anterior; seus gates não aprovam automaticamente estes nove materiais. Não há novos fixtures, reader de tiers, matriz, controlador ou publicação normal neste lote.

Produção real coordenada pela root: três operações nativas gratuitas, zero geração AI, US$0. Este autor apenas preparou receitas, baixou originais e produziu provas analíticas, sem motor/desktop/novas chamadas de arte.
