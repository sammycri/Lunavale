# BL-007.04 — revisão da primitiva prefixa01

21/10/2026. **Retida: há uma divergência reproduzível entre segmento inteiro e particionado.** A união convexa de dois retângulos congruentes, com orientação fixa e deslocamento retilíneo, representa corretamente o volume varrido desse segmento. O defeito está em usar área da união acumulada como limiar para localizar um contato que depois precisa ter área instantânea suficiente.

Em `ResourceGeometry.swept_head_contact`, linhas 242..266 da versão SHA256 `1822398d9a5c24acc868556ee9c6780eb3d06f922b3045f56a67a44e4ce97428`, a busca prefixa é monotônica para a **área acumulada**, mas não é equivalente ao primeiro instante em que a cabeça isolada satisfaz o mesmo EPS. Uma faixa rasa anterior pode fazer a união ultrapassar o limiar sem que a cabeça naquele ponto o ultrapasse. A tentativa adicional de 0,001 pixel permanece nessa faixa; o retorno `unstable_surface_intersection` descarta também a região mais profunda que vem depois no segmento. Não se trata necessariamente de um ULP entre dois clippings.

## Reprodução restrita

`probe.gd` cria somente em memória uma face sintética simples, com faixa rasa seguida de região profunda, e base que contém sua projeção. A configuração foi aceita pelo compilador; os campos de fonte foram emprestados apenas para construir metadata de geometria. **Não há PNG correspondente, auditoria de alpha, arte mineral, World, LOS ou gesto real neste caso.** O percurso sintético é deliberadamente longo para tornar o mecanismo isolado fácil de reproduzir, não a trajetória candidata E16→25.

Em `probe.json` / `attempt02.log`:

| Consulta à mesma face/percurso | Resultado |
| --- | --- |
| Segmento completo | `unstable_surface_intersection`, sem contato |
| Subsegmento que começa na região profunda | contato |
| Partição em 30 trechos | contato em fração absoluta 0,5769661315 |
| Partição em 60 trechos | contato em fração absoluta 0,5769661454 |
| Partição em 144 trechos | contato em fração absoluta 0,5769696851 |

Não há suposição de que a aproximação natural de um material real deva acertar. Este contraexemplo demonstra somente que a primitiva não preserva o resultado ao dividir a mesma trajetória válida, contrariando a garantia temporal pretendida. A sonda não foi inserida no runner ou nos testes normais.

A tentativa01 é **inválida**: o canvas sintético não continha a base, a configuração recusou `invalid_polygon`, e o primeiro harness prosseguiu indevidamente com o perfil legado. Preservei código, JSON e log em `*_attempt01_invalid*` / `attempt01_invalid.*`; seus contatos não são evidência da face sintética. O reteste02 corrigiu o canvas e passou a abortar caso a configuração falhe. Só o reteste02 sustenta o defeito acima.

## Direção de correção e limites

A coordenação propôs SAT contínuo do retângulo translacional contra a triangulação da face. É uma alternativa adequada: obter o intervalo temporal de interseção de cada triângulo e selecionar o menor tempo válido não depende de área acumulada. Precisa tratar velocidade projetada zero, contato inicial/final, intervalo fora de [0,1], empates e faces côncavas sem substituir sua união por um grande hull. O ponto devolvido precisa pertencer à cabeça e à face naquele instante; centroide do triângulo ou da união não oferece essa garantia.

A coordenação também decidiu **mudar explicitamente a semântica para toque inclusivo de fronteira**, em vez do limiar de área positiva atual. Isso é decisão de contrato físico, não um PASS herdado da versão01. A nova versão deve provar tangência verdadeira, tolerância espacial submilésima sem ampliar o volume e coerência de primeiro tempo/ponto em partições. O chamador ainda deve ordenar tempos absolutos entre segmentos/recursos, validar LOS/estado atual e consumir uma vez; esta função individual não implementa essas garantias. Ela aceita um segmento autoral fornecido, portanto tampouco valida por si só alcance máximo ou correspondência com o sprite.

`tests/test_mining_sweep.gd` foi lido: seus 23 checks cobrem uma travessia real de cobre e sua partição, mas não esta passagem rasa anterior, tangências ou o contrato do novo SAT. Não declarei nem executei utilidade, input, arte ou campanha a partir deles. A revisão executou somente a sonda headless própria, sem GPU, sem alterar runtime/testes normais. Main permaneceu `6044c3ee`; `project.godot` do usuário permaneceu `5bb294f9`. Ao tentar copiar a fonte01 depois da notificação do defeito, detectei a troca externa pelo SAT e não copiei os bytes novos como se fossem antigos. A coordenação preservou a fonte prefixa rejeitada em `prefix_primitive_01.gd.txt`, com o hash acima; a saída02 preserva também o SHA da versão efetivamente executada.
