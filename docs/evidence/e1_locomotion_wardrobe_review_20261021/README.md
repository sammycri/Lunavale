# BL-011.03 — continuidade de alça/bolsa na corrida real

QA, 21/10/2026. **S é a frente clara: a alça diagonal frontal do idle S/0 está ausente em todos os oito quadros de run S.** Não é um defeito criado apenas pela retake da parada. Nas outras sete vistas não encontrei uma ausência inequívoca comparável nesta inspeção de roupa. Isso não é aprovação completa das animações.

O exportador `observe.gd` executou `ActorMotionCatalog.reload()` e consultou **`Motion.visual("hero")`/`Motion.sample` reais após os overlays v3/actions/v4/v5**. Foram72fontes: idle0, o endpoint das paradas, mais run0..7 em cada uma das8direções. Os caminhos que contêm `hero/dash/` são nomes legados de PNG; o estado resolvido desta auditoria é `run`, sem fallback. A auditoria não substituiu run pelo dash novo do overlayv5 e não deduziu registro a partir do catálogo-base.

## Leitura das fontes

| Vista | Registros run0..7 | Leitura da alça/bolsa em relação ao idle0 |
| --- | --- | --- |
| S / down | `(0,4)` | **Alça diagonal ausente em0..7.** A roupa frontal limpa não conserva a leitura da bolsa do idle; é o bloqueador claro. |
| SE / down_right | `(0,2)` | Alça diagonal acompanha o tronco nos8quadros. Mão/manga encobrem partes sem apagar toda a leitura. |
| E / right | `(0,1)` | Perfil estreito: trecho de alça junto ao peito/pescoço e região da cintura variam com o braço. Não classifiquei essa oclusão lateral como sumiço frontal completo. |
| NE / up_right | `(0,0)` | Alça cruzada nas costas permanece nos8quadros; bolsa/cintura acompanham o corpo. |
| N / up | `(0,2)` | Alça cruzada nas costas permanece nos8quadros, com partes do volume lateral encobertas pelas mãos. |
| NW / up_left | `(0,1)` | Alça oblíqua das costas permanece nos8quadros. |
| W / left | `(0,2)` | Perfil estreito, com faixa castanha no peito/pescoço e oclusão do braço. Não identifiquei ausência total inequívoca comparável aS. |
| SW / down_left | `(0,4)` | Alça diagonal frontal continua nos8quadros; varia o encobrimento pela manga. |

Inspecionei as pranchas nativas e ampliadas2×; E/W tiveram conferência adicional3× dos quadros0/3/4/7 junto do idle. Não marquei um bolso escondido pelo braço como inexistente. A conclusão forte é a falta da **alça diagonal emS**, não a classificação de cada pixel castanho da cintura como bolsa/ausência de bolsa. O rosto, o apoio, a fluidez ou outra roupa não foram certificados por esta tabela.

As pranchas em `sheets/` usam PNG/rect/pivô/registro realmente resolvidos. São diagnósticos CPU na escala **nativa64**, com colocação literal em canvas80×80 e ampliação nearest; **não são capturas de Main a47px**. Não houve reenquadramento por bbox, espelhamento inventado, edição de pixels ou GPU. `attempt01/catalog.json` conserva cada caminho, frame, registro e fase de amostra. O engine.log está limpo; o PASS nele significa exportação de fonte estável, não qualidade artística aprovada.

## Uma correção piloto proposta, ainda não executada

Proponho **só S/run7 candidato**, em uma derivação nova de roupa, com custo **0incluídas/US$0 via Workbench gratuito**. A fonte é `assets/art/motion_v3/hero/dash/down/07.png`, amostrada como run S/7; a referência de roupa é `hero/idle/down/00.png`. O objetivo é desenhar a alça e a leitura da bolsa do mesmo traje sobre a inclinação já existente, sem alterar postura para copiá-la do idle.

O contrato da derivação deve preservar todo o alpha e os pixels fora de máscaras locais declaradas de roupa. Cabelo/rosto, mãos/cuffs, silhueta corporal, pernas/botas e apoio ficam literais. Canvas64×64, pivô32,60, registro0,4, escala e geometria não mudam. Não copiar uma faixa rígida retangular do idle por cima de braços: a alça acompanha o peito desta pose e passa sob a mão onde houver oclusão; a bolsa só usa o espaço existente de roupa, sem expandir o contorno para disfarçar mudança de volume.

A saída esperada é um PNG candidato/receita/máscaras e comparação antes/depois/idle, para revisão estática1× primeiro e posterior Main47 quando autorizado. Não se publica apenas run7: isso faria a alça piscar dentro da corrida0..7. Se o piloto funcionar, a coordenação define a mesma correção de roupa **individualmente nos outros7quadros S**, preservando suas poses, e depois as derivadas da parada S/retake02 que continuam sem alça. Os originais da geração não são sobrescritos; cada derivada recebe proveniência e revalidação. Não há motivo, neste achado, para gerar outro lote de movimento ou refazer as outras7vistas.

Este plano não autoriza pintura, serviço pago, nova geração, GPU ou publicação. A retake02 S continua retida; não empresta aceite a2/3 nem substitui silenciosamente o contrato de entrada original por uma roupa modificada. As fontes dos pilotos E e das ações E/N continuam intactas.

## Rastreabilidade e limites

79fontes acompanhadas foram copiadas e os hashes coincidem antes/depois da exportação e na leitura das cópias/disco. Incluem os4catálogos efetivamente lidos, ActorMotionCatalog, observador, `project.godot` local e72PNGs. `inventory.json` mapeia as imagens; `audit.json`/`index.json` identificam os bytes. Não é baseline de todo o repositório. A consulta não abriu Main/World, não chamou save pessoal, não exercitou troca de estado/input ou modificou runtime/manifesto/ledger. Idle0 é o endpoint específico; outros quadros de idle, walk, dash, ferramentas, roupas alternativas e NPCs estão fora deste recorte.
