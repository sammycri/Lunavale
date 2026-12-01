# Ponte O/W0 — máscara exata proposta, antes da autoria

21/10/2026. **Somente definição de máscara e atuação; nenhuma pintura autorizada por este pacote.** A máscara pertence a W0 literal. Não é uma ponte W4, correção de idle normal, novo candidato de parada, timing ou liberação de controlador. O [plano anterior](../bridge_plan01/PLAN.md) e o [parecer independente](../independent_review01/README.md) permanecem intactos.

## Fonte, referência e coordenadas

- **Base W0:** `assets/art/motion_v3/hero/walk/left/00.png`, SHA256 `eb110ff7f3d6d0840431f346a0151c8b86b79611bfc185e017121462b081bc76`. Canvas/rect64×64, pivô(32,60), registro(0,1), escala-base56. Cópia literal em `references/W0.png`.
- **Referência final somente leitura:** `hero/idle/left/00.png`, SHA256 `9ee1831dc84a72e2b516f56bd5394abed034eb805e9075646a754f0673681b1e`, registro(0,0). Não copiar a cabeça final para o pescoço antigo, mover a referência ou editar seu PNG normal.
- **Comparação W4 somente leitura:** `hero/walk/left/04.png`, SHA256 `f614d7d4f68043399968780d22e7d9a5742e747371d98b56be4b2ce3b9514ac9`, registro(0,2). A bolsa, braços e pernas são seus, e não recebem esta máscara por empréstimo.

Todos os pontos da máscara são **pixels inteiros nativos de W0**, x/y de0 a63; intervalos incluem ambos os limites. O registro é aplicado apenas na composição diagnóstica das referências. Nada foi incorporado ao bitmap ou compensado por cabeça, bbox, sola ou largura.

## Área permitida proposta

São **558 pixels exatos**, dos quais445 estão opacos e113 transparentes na fonte. As partes não se sobrepõem. `mask_contract.json` contém as scanlines inclusivas de cada região e a lista integral dos558 pares[x,y]; os retângulos gerais do plano anterior não são permissão adicional. `allowed_source_RGBA.json` conserva o RGBA original de cada ponto permitido.

| Região | Pixels | Limite e propósito |
| --- | --- | --- |
| Cabeça/cabelo/rosto/orelha | 405 | Scanlines manuais y4..24. Envelope máximo x19..42; inclui margem pequena para o giro e para redesenhar contorno/mechas, sem liberar todo o retângulo. |
| Pescoço/gola/inserção de ombros | 65 | y25:x26..37; y26:x27..38; y27:x27..39; y28..29:x26..39. Conectar cabeça inclinada, pescoço, gola e abertura superior do peito. |
| Peito/alça/manga superior | 68 | y30:x26..39; y31..32:x26..40; y33:x32..39; y34..35:x32..39. Exclui a faixa frontal protegida a partir de y33. |
| Ligação central da camisa | 20 | y36..40:x32..35. Permite a terminação da abertura do peito junto ao restante literal; não inclui antebraço baixo, cuff ou quadril. |

`permission_map_diagnostic_10x.png` mostra a lista de permissões por cores. `W0_permission_overlay_diagnostic.png` sobrepõe essas cores à fonte literal para revisão; **não é uma pose pintada**. Os grids de coordenadas mostram os pixels de W0/idle sem aplicação de registro. As margens transparentes permitidas são espaço de contorno, não uma ordem para preenchê-las ou ampliar toda a cabeça até a máscara.

## Zonas protegidas e igualdade exigida

Os **3538 pixels restantes** são protegidos integralmente. `protected_scanlines_exact_complement` enumera esse complemento no contrato; não depende de cor, alpha ou classificação anatômica automática. Caso a autoria seja autorizada depois, todos esses pixels devem manter RGBA exato, inclusive RGB sob alpha0. A alteração de alpha só poderá acontecer nos558 pontos permitidos.

As seguintes proteções explícitas pertencem ao complemento:

| Zona protegida | Pixels | Motivo |
| --- | --- | --- |
| x26..31/y33..40 | 48 | Preserva a pequena faixa frontal com pele/cuff e sombras. Em particular, a pele em(28,35..37) e o dourado adjacente não viram alça só por conveniência de desenho. |
| x36..39/y36..40 | 20 | Preserva a ligação inferior do antebraço/manga próxima aos cuffs. A nova parte superior precisa chegar a essa ligação existente. |
| Todos x0..63/y41..63 | 1472 | Mão/cuffs inferiores, quadril/roupa inferior, pernas, botas e exterior dessas linhas permanecem literais. Não preservar só a última linha de sola. |
| Todos x0..63/y0..3 | 256 | Margem superior protegida. O topo pode ser redesenhado em y4, sem translação de canvas ou mudança de registro. |

Essas zonas nomeadas não substituem o complemento inteiro: todo exterior das scanlines permitidas continua protegido. A metadata antiga `hand=(24,42)/hand_authored=false` não é uma palma medida e não define nem desloca qualquer proteção. A máscara foi localizada nos pixels reais, com interpretação conservadora da faixa frontal; não rotulei toda a faixa marrom como alça para liberá-la.

## Atuação proposta para uma única pose

O piloto seria uma **orientação intermediária desenhada**, entre o perfil de W0 e o3/4 do idle: nariz ainda voltado à esquerda, abertura parcial de bochecha/mandíbula, olho/orelha concordantes, coroa e tufos reconhecíveis. O contorno pode recuperar uma linha superior em y4 mantendo registro(0,1), o que coloca a borda registrada entre W0 e idle; isso deve resultar de novo desenho, não de arrastar o bloco da cabeça. Não fixo ângulo3D numérico que as fontes não medem.

O pescoço e a gola acompanham essa orientação. O ombro/peito abrem parcialmente a frente da roupa; a alça alta deve curvar no novo plano e chegar ao trecho inferior preservado. A manga superior precisa continuar até o antebraço/cuff literal. Mãos relaxadas, quadril e pernas não iniciam um impulso ou giro novo. Paleta de referência: união RGBA de W0/idle, armazenada no contrato, sem introduzir outro estilo de luz ou roupa.

**Limitação deliberada:** a proteção da faixa frontal inferior restringe quanto da alça/peito pode girar. Esta pose só pode preparar a mudança superior, não prometer resolver o giro de todo o corpo até idle. Se o encaixe exigir mover o cuff/mão, alterar a faixa frontal abaixo de y32, abrir o quadril, deslocar botas ou ampliar a máscara, reter o piloto e apresentar a necessidade antes de pintar. Não resolver com manga separada, recorte/arraste de bloco, escala, espelho ou offset.

Após aprovação separada da máscara, a entrega de autoria poderá ser **W0 literal→um piloto→idle literal**, com partes/recortes e delta, nativa1×/3× e CPU47 rotulada, avaliando as duas emendas. Essa sequência ainda não existe. Uma pose intermediária não garante que uma pose baste; quantidade final, tempo, W4 e os prefixos O0/O4/O5 continuam abertos, especialmente R5→W5. Nenhum dos oito controladores está liberado.

## Preservação

As três cópias de referência são byte a byte iguais às originais, conforme `source_preservation.json`. A `.gdignore` mantém grids, mapas e referências fora da importação do jogo. `define_mask.py` só define permissões e compõe documentos diagnósticos; não criou uma imagem de personagem alterada. `index.json` fecha este pacote documental. Zero Workbench, sprites/pixels de jogo, jobs, gerações incluídas, USD, Godot, GPU, registro, catálogo, launcher, idle normal ou runtime alterados.
