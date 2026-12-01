# Paradas SE3/SE7 — hipóteses próprias de fontes

23/10/2026. Autoria de metadados para revisão externa, sem sprites novos, engine ou aceite próprio. Foram lidos inventárioSE, vizinhos e planosNE/NW, mas nenhuma decisão de outra vista foi transferida.

| Entrada | Rota proposta | Holds | Total |
|---|---|---|---|
| SE3 | R3→W3→idle |40/65/75ms|180ms|
| SE7 | R7→W7→idle |45/65/75ms|185ms|

A seleção usa W3/W7 da própria vista. Não aplica mecanicamente W0/W4 usados em NE/NW: essas alternativasSE são mais estendidas e, depois deW3/W7, podem acrescentar troca de apoio. R4/R0 reabrem a passada; R2/R6 prolongam a extensão anterior. As pranchas de vizinhos preservam essas alternativas para comparação, sem classificá-las como aprovadas ou erradas no motor.

**SE3:** R3 recolhe a primeira metade com botas próximas e braços ainda em contraposição; W3 recebe a bota que desce, aproxima braços e mantém uma extensão intermediária antes do idle. **SE7:** R7 fecha a segunda metade com pé já baixo; W7 abaixa contrabraços e conserva a sobreposição das botas antes do idle.65ms é hipótese curta de recepção do apoio, não medição da referência ou expediente para ocultar cortes. Todos os holds têm pelo menos35ms.

Registros reais: run(0,2),W3/W7(0,2),idle(0,0),canvas64²,pivô32,60. Metadados completos são cópias literais do catálogo resolvido. O registro não foi deslocado para fazer a planta coincidir. Cabeça/topo de alpha passa−52→−54→−55px; emSE3 o limite inferior passa−3→0→0px, emSE7 permanece0px. Isso aponta riscos de crescimento/plantada que precisam ser julgados artisticamente; bbox não mede chão ou anatomia3D.

**Riscos abertos:** joelho/perna deSE3 pode telescopar ou mudar de apoio; braços/torso deSE7 podem saltar de volume. Há mudança visível de olhos/franja entre run, walk e idle, que deve conservar identidade em47px e em movimento. Se não ler como extensão do assentamento, reter para ponte própria; não alongar timing, mudar registro, esconder a pose ou emprestar outra direção para encobrir o problema.

`candidate.json` por entrada restringe `transition_from` ao seu próprio frame. `provenance.json` registra PNG/hash/rect/pivô/registro e bboxes de diagnóstico. `timeline.json` e `CPU_*` apenas selecionam fontes em tempos racionais30/60/144Hz, com amostras finais de hold diagnóstico. Não são rasterGodot nem filme de atuação.

`readback01.json`:22 inputs estáveis,26 saídas analíticas, resoluçãoSE atual igual ao inventário. Zero geração incluída/custo, novos PNGs de jogo ou importação. `prepare01.py` recusa sobrescrever recibo/fontes de outra tentativa. A autoria leu chaves e CPU30Hz e considera as rotas hipóteses a revisar, **não as aprova**. Próximo gate: colega/coordenação independentes; somente depois eventual controlador. Cobertura e publicação normais não mudaram.
