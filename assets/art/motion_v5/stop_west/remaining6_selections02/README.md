# Seis entradas oeste — hipóteses próprias

29/10/2026. Preservam W2/W3 aceitas e não acrescentam cobertura aprovada. `prepare.py` executou e conferiu 19 insumos/fontes, sem motor, novas gerações ou edição de pixels. Pranchas apenas colocam cada arquivo/metadado no seu registro literal.

| Entrada | Rota | Duração |
| --- | --- | --- |
| W0 | R0 → W7 → W4 → A41 → A44 → idle | 245 ms |
| W1 | R1 → W1 → W0 → A01 → A04 → idle | 240 ms |
| W4 | R4 → W5 → W4 → A41 → A44 → idle | 245 ms |
| W5 | R5 → W5 → W4 → A41 → A44 → idle | 240 ms |
| W6 | R6 → R7 → W4 → A41 → A44 → idle | 240 ms |
| W7 | R7 → W4 → A41 → A44 → idle | 205 ms |

A01/A04 são insumos da ponte corporal **W0** própria usada nos pilotos W2/W3. A41/A44 são a **nova seleção explícita dos quadros1/4 da ponte W4** antiga, job `9da589ae-c01d-4316-be87-b8605d4d2d46`. O nome histórico `run7_walk4_interpolation_source01` designa a rota que pretendia usar a ponte; seu primeiro frame AI é Walk4 registrado e seu destino é idle, não Run7→Walk4. Os cinco originais foram conferidos contra o recibo. **A sequência completa continua retida** por abertura frontal excessiva em2/3. A seleção1/4 não é aprovada por descartar os quadros ruins e precisa demonstrar que o movimento intermediário é suficiente.

As bases W0 e W4 são próprias: não espelhamos uma imagem ou emprestamos o assentamento da outra perna. Entrada de cada candidata é seu run literal e terminal é o idle normal exato; não há novo registro, pivô, crop ou ajuste por bbox. Cada hold está em `candidate.json`. As seis chaves foram inspecionadas pelo autor em3×; permanecem riscos concretos em cada `open_visual_gate`.

Próximo critério recomendado: primeiro a revisão da própria seleção W4 e do prefixo W7, em paralelo com W1 que usa a ponte W0 já revista. Só depois validar os quatro outros prefixos. W0/W4/W5 concentram recolha; especialmente R5→W5 pode telescopar a perna. A41 precisa girar o corpo sem virar mais frontal e voltar em A44. Não usar timing, offsets ou uma aprovação do terminal para ocultar esses problemas.

Eventual piloto usa `tests/review_run_stop.gd --direction=left --candidate=res://assets/art/motion_v5/stop_west/remaining6_selections02/sourceN/candidate.json`, com diretório de evidência novo. Revisão artística de fonte precede aprovação temporal. A arena de controlador não prova colisão/navegação ou publicação; 30/60/144 Hz, emendas e interrupções precisam dos seus resultados próprios. Nada foi incorporado no catálogo normal ou launcher nesta entrega.
