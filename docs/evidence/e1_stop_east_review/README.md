# Parada E: parecer independente da bancada inicial

20/10/2026. **Piloto retido para ajustar continuidade de entrada, seleção temporal e encerramento.** A identidade, roupa, mochila e volume geral permanecem reconhecíveis. Isso não basta para aprovar a sequência inteira como parada ou integrá-la ao controlador.

## Observação do movimento

As fontes 0–3 recolhem a passada e aproximam o corpo do apoio neutro. Tronco e braços acompanham esse primeiro assentamento sem troca evidente de personagem ou deformação grande de volume. Nas fontes 4–6, porém, as pernas voltam a levantar e abrir como uma nova passada; depois das poses quase neutras 2/3, esse trecho parece retomar o impulso antes do encerramento 7/8. Em uma bancada imóvel, a leitura é de outra passada no lugar. Isso precisa ser resolvido pelo ritmo/seleção e pela ligação ao deslocamento, não aprovado apenas porque existem nove imagens.

Recomendo experimentar primeiro um recorte temporal dos mesmos pixels, preservando o assentamento inicial e chegando ao apoio/idle sem esse segundo impulso. Uma alternativa concreta para avaliação é 0–3 e uma passagem curta ao apoio final, com duração autoral explícita. Não se aprova antecipadamente essa seleção: ela precisa de nova sequência e teste no controlador. Nenhuma fonte foi editada ou geração adicional solicitada por esta revisão.

## Entrada e saída

A fonte 0 é pixel a pixel igual à pose 6 usada pelo catálogo atual de corrida. Esse catálogo, entretanto, declara `registration_offset=(0,1)`, enquanto o candidato usa `(0,0)`. Com altura 47 e referência 56, a diferença antes do arredondamento é 47/56 pixel. Na bancada de pés Y=350, as duas origens arredondam para Y=300 e escondem o problema. Em pés Y=350,25, a origem da corrida arredonda para 301 e a do candidato para 300. Portanto a igualdade de pixels e o corte aparentemente estável dessa bancada não provam a emenda em posições fracionárias do mundo.

A entrada deve preservar o contrato de registro da referência, ou ser revista por uma solução autoral consistente e testada em posições fracionárias. Não mover o personagem ou normalizar cada silhueta para esconder uma emenda.

O encerramento gerado 8 é parecido, mas não é o idle original: há um pixel de alpha ausente no cabelo, em (26,5), e 160 diferenças de cor entre pixels visíveis, abrangendo cabelo/rosto/camisa no retângulo (21,5)–(44,39). No corte capturado entre os quadros 35 e 36 ocorre uma pequena troca de acabamento para o idle normal. Recomendo referenciar o idle original na saída, com seu registro original, preservando a fonte gerada 8 como evidência histórica. Isso elimina uma divergência desnecessária sem redesenhar pixels. A contagem é uma comprovação da diferença, não um limiar automático de qualidade.

## Evidência e alcance

`source_sequence_1x.png` reúne as nove fontes, idle e run6 na resolução nativa; `rendered_transition_1x.png` extrai a emenda real a 1× dos quadros 27–38 da captura. O [filme](review.mp4) preserva os 180 quadros a 30 fps entregues pelo coordenador, com imagem de jogo a 1× e a ampliação nearest da bancada. A ampliação ajuda a examinar pixels; o parecer de legibilidade considera também a imagem de jogo.

O relatório da captura limpa registra hashes de fontes antes/depois idênticos. A tentativa `attempt01_missing_import` contém erros reais de loader e permanece inválida, mesmo que exista um rodapé positivo. Seu console e resultado são referenciados no índice; não entram no parecer temporal.

Esta bancada chama `Main.draw_character` em posição fixa. Ela cobre somente uma soltura para leste a partir de run.source6, com candidato instalado na memória. Não executa a parada pelo input, não valida deslocamento, colisão, solturas em outras fases ou direções, pausa ou interrupções, e não publica clipes no jogo normal. O estado de E1 permanece aberto. `index.json` preserva os hashes, os bytes candidatos e as referências analisadas, separando capture-before/after dos arquivos apenas medidos na revisão.
