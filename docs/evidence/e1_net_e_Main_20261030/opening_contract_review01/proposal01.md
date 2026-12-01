# Rede E/inicial — contrato proposto para a abertura

Recomendo um **único teste de contato aos 160 ms**, com disco lógico autoral de raio 10 na boca da rede e corpo lógico de raio 3 no inseto. A interseção é fechada: distância²≤169. O centro é `hero+(58,75;−13,428571)`, obtido dos anchors congelados, não dos pixels. Os coeficientes são um candidato Lunavale; os números ainda não têm aceite de jogabilidade ou Main.

A captura atual passa nos testes antigos, mas falha visualmente. Nos quatro readbacks reais, front24/side6/behind6 desaparecem a cerca de 39,84/64,51/68,88pixels da boca raster. O front60 deste lote também deve virar MISS: sua distância ao centro lógico proposto é cerca de13,44, ligeiramente fora do limite 13. Não aumentar o raio para preservar esse caso. Novos positivos precisam estar realmente na abertura; um inseto perto dos pés pode exigir que o jogador recue antes do golpe. Errar continua sem custo de energia e com recuperação 360 ms, sem minigame.

No evento, considerar insetos vivos na **posição atual**, após o avanço nativo de tempo, e LOS nativa entre herói e inseto. Entre elegíveis, recomendo o mais próximo **da boca**, com desempate estável pela ordem atual dos insetos. Essa é uma mudança explícita: o legado ordena pela distância aos pés. A direção/tier/região continuam capturados; a espécie e o alvo continuam atuais. Remover 68 e a exceção de proximidade 12 como autoridade deste perfil; cabo, costas, asas e alpha não autorizam captura.

Uma varredura temporal pode melhorar tolerância posteriormente, mas exige outro contrato e poses intermediárias: entre 80 e 160 ms a boca salta de≈ (46,16;−36,93) para(58,75;−13,43). Interpolar um volume que não é mostrado, ou testar a união no final, pode capturar onde o aro nunca foi visto ou depois de ele passar. O piloto pontual oferece o menor incremento verificável; não exige arte nova.

Próximos critérios, nesta ordem:

1. Helper puro e perfil explícito E/inicial, centro F32 autoritativo e distância escalar64, sem Game/PNG; centro, limites 13±1/64, negativos/fracionários e entradas inválidas.
2. Seleção entre elegíveis: remoção, LOS, empate estável e inversão de ordem boca versus pés. Os quatro casos antigos ficam preservados como contraprovas, não como sucessos obrigatórios.
3. Main privado sucessor com IDs reais, 30/60/144 Hz e insetos móveis; 320/160/360, pré-checagem 3 e taxa 3 só no sucesso, capacidade e idempotência permanecem nativos.
4. Capturas reais dos novos positivos, bordas e antigos misses, mais guardas de captura de contexto/pausa/cancelamento. Só aceitar se o inseto desaparecer junto da boca.

O JSON irmão fixa 16 fontes/readbacks e contém cálculos reproduzíveis. Esta nota não implementa a proposta, não aceita o Main antigo e não amplia a família nem publica no jogo normal.
