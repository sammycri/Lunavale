# Adendo02 — normalizar os bookends antes da AI pelo registro existente

23/10/2026. **Este adendo e `contract02.json` substituem somente a rota raw de registro da proposta01, que nunca foi executada.** A avaliação anatômica, os limites, a separação dos gates retidos e a proibição de integrar sem QA continuam. O novo action é `action02.txt`.

A root propôs uma operação **nativa determinística**, anterior à AI: criar nova derivada própria de W0 deslocada exatamente(0,1) no canvas64×64. Esse é o registro de exibição já existente, não uma translação escolhida depois de olhar a bbox ou a saída da AI. Idle já possui registro(0,0) e será usado em seus bytes originais; não precisa ser refeito.

O contrato matemático da nova W0registered é:

`registered(x,y) = W0original(x,y−1)` para y1–63; linha0 transparente RGBA0. O plano testa a igualdade de todos os4.096RGBA após a operação nativa, não só uma bbox/sola. A linha63 original é inteiramente RGBA0, então nenhum conteúdo é cortado. O resultado esperado tem672pixels opacos, a mesma paleta67, bbox20,6,42,60 e contato emy59/x27–31. O hash dos16.384bytes RGBA esperados fica em `contract02.json`; não existe ainda SHA de PNG produzido.

Os bytes da W0original e do idleoriginal continuam pinados. O PNG normalizado será salvo em caminho novo com ID/receita/recibo nativos; antes de submetê-lo à AI, a root compara a saída real à fórmula e fixa seu SHA. Se o serviço alterar escala, RGB, alpha ou qualquer pixel além desse deslocamento literal, reter a preparação e não executar o jobAI. Não pintar ou corrigir o resultado localmente.

Com as duas imagens condicionantes já no mesmo espaço, a AI recebe W0registered e idleoriginal, ambos com sola nativa59, pivô32,60, canvas64 e registro0. O piloto completo será inspecionado **em registro0 fixo para todos os seis quadros**: W0registered→AI1→AI2→AI3→AI4→idleoriginal. Uma candidata futura pode referir a W0original com seu registro histórico(0,1), pois a equivalência visual com a derivada terá sido provada; não é autorização para alterar os metadados antigos ou fazer outro ajuste. A AI não precisa adivinhar a diferença de um pixel entre os PNGs raw.

Mantém-se uma única operaçãoAI de4frames, que devolve índice0+4gerados e custa1geração conforme describe da root. A operação nativa anterior é copy determinística e consome zero créditosAI; registrar ambos os recibos/custos reais separadamente. Este adendo não executa nenhuma das duas. Root+QA revisam o plano antes da copy, e a prova de copy precede o jobAI. Nada de nova tentativa B manual, máscara1130/2966 atribuída aos gerados, fitting por bbox, alteração de timing para ocultar defeito, controlador ou publicação.
