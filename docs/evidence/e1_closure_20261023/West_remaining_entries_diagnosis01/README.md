# Próximo piloto oeste — diagnóstico das seis entradas restantes

**Recomendação: uma única entrada, Run7/left, com recepção literal Walk4.** É escolha de próximo trabalho, não aceite de fonte/controlador. Nenhuma candidata nova, timing, job ou pixel de jogo foi criado; sessão32 permanece intacta.

Li os17 sprites efetivos (oito run, oito walk, idle), com catálogo composto v3/actions/v4/v5, além das rotas históricas e das saídas W2/W3 aceitas. As pranchas próprias conservam canvas/pivô/registros e exibem 1×/ampliação nearest e CPU47 analítico, sem fitting. Fatos de alfa são medidas de silhueta, não prova de carga física ou rig.

| Entrada restante | Diagnóstico e risco principal |
| --- | --- |
|R0|Braço alto e apoio extremo à direita. W7 é um receptor mais relacionado que W0, mas W7→W4 ainda concentra fechamento da passada. A retenção anterior de R0 não é resolvida por W2/W3.|
|R1|W1 acompanha a extensão dianteira e baixa os braços; a alternativa R1→W1→W0 dispensa corrida extra. Porém W1→W0 retrai o contorno de apoio para dentro: pode ler como arrasto/inversão da passada. É uma hipótese posterior, não o primeiro piloto recomendado.|
|R4|Contrabraço alto e perna posterior ainda estendida. W5 pode reduzir extensão, mas a mudança R4→W5 e depois W4 precisa de recepção própria; não basta prolongar hold.|
|R5|Maior extensão posterior e braço lançado. A retração direta para W5 é forte; W6/W7 mudam o plano do passo, sem resolver por si o peso. Exige desenho/recepção mais específico.|
|R6|Perna dianteira lançada e silhueta baixa ainda suspensa. Não recomendo percorrer o loop até R7/W2/W3 com o ator parado; falta investigar uma aterrissagem própria desta entrada.|
|**R7**|**Já recolhe a perna livre e mantém braço/cuff baixos. W4 conserva essa fase dos braços e compacta a perna antes do repouso; é o prefixo mais curto e delimitado que não precisa correr em lugar. O terminal W4→idle continua aberto.**|

## Fonte apropriada e corte do próximo trabalho

Entrada real: `assets/art/motion_v3/hero/dash/left/07.png`, usada como **run** pelo catálogo, registro(0,2). Recepção: `assets/art/motion_v3/hero/walk/left/04.png`, também registro(0,2). Canvas64² e pivô32,60 permanecem literais. A extremidade de alfa inferior registrada passa de R7x29…33/y56 para W4x27…31/y59: há extensão/descida da perna a avaliar, não licença para transladar o ator ou alinhar sprites por bbox. Nas pranchas1×/CPU47, o braço permanece relacionado à mesma fase e a perna livre fecha sem reabrir um novo impulso.

W4 não é o mesmo estado corporal de W0: posição de braço/cuff, fase de pernas e parte da alça diferem. W2/W3 chegam a W0 e aprovaram apenas suas respectivas sequências completas. **Não escolher R7 por simetria com R3, nem copiar a ponte W0→AI1→AI4 como se já estivesse aceita.** A prancha `terminal_source_comparison_native` mostra W0/W4/AI1/idle lado a lado para expor essa diferença.

Após decisão da coordenação, o próximo escopo deve ser uma ponte corporal específica **W4→idle literal**, preservando a fase do braço, o assentamento do pé e o giro progressivo de cabeça/peito/ombro. Primeiro validar os bookends e a possibilidade de recuperação em leitura estática. Se forem necessários desenhos novos, autorizar uma única proposta limitada depois desse plano; nada foi gerado aqui. A arte AI1/AI4 existente pode continuar como referência de identidade/abertura do torso, sem ser fonte automaticamente selecionada ou aceita para W4.

Só depois do gate estático haverá candidata de **source_frame7 exclusivamente**, relógio próprio argumentado e probe isolado com entrada real R7 e costuras30/60/144. Não incluir R6, R0 ou outras entradas na mesma cobertura, nem inserir R0 após R7, encadear corrida até W2/W3, congelar ator para terminar um loop, compensar por registro ou esconder salto com hold/crossfade.

Evidência: `source_facts01.json` fixa28 inputs e os17 sprites normais; `catalog_*` compara todas as fontes; `R7_receiving_source_*` é a relação recomendada ainda sem ponte; `R1_receiving_relation_*` documenta a alternativa e seu risco. São pranchas analíticas, não captures Godot, animações temporais ou novos assets/candidatas. Nenhum gate anterior, catálogo, sessão ou publicação foi alterado.
