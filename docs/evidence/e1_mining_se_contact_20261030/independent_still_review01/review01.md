# SE chão — contato estático retido por identidade facial

**Não liberar Main, ciclo ou tiers com esta fonte.** Defeito óptico `MINING-SE-GROUND01-FACE01`: a região inferior da cabeça não mantém a leitura humana/identidade do protagonista na projeção para baixo e à direita. O PASS técnico não substitui esse critério.

Abri os dois PNGs GPU originais integrais (`SE_three_fractional_stills_1x.png` e `SE_actual47_nearest2x_crops.png`), os arquivos nativos body/equipped/preview4× e o idle SE atual. Li primeiro o resultado47; as comparações nearest4× e o detalhe de cabeça nearest8× apenas explicam o problema encontrado. `crop_recipes01.json` registra os recortes literais e a posição da fonte idle, sem pintar ou ajustar desenho. Não executei motor/janela nem alterei arte, helper, código normal ou backlog.

## Bloqueador e correção necessária

Nas três composições reais47, a face redesenhada se projeta como uma massa de pele única à frente do cabelo. Nariz, maçã e queixo perdem separação, e o olho reduzido a um ponto não recupera o perfil humano do idle SE. A comparação literal mostra que a coroa é reconhecível, mas a metade inferior de cabelo/franja, olho e mandíbula muda bastante a identidade. O problema principal está em **`native01/body_base.png`, aproximadamente x40–54 / y34–48**. Os dois PNGs GPU e `literal_idle_candidate_head_nearest8x.png` o documentam.

Olhar para baixo e à direita exige redesenhar/ocultar partes do rosto; não exijo copiar literalmente o rosto ereto nem manter um olho visível a qualquer custo. A nova pose precisa transmitir essa inclinação com uma face humana coerente com o protagonista: franja, contorno de face/nariz/mandíbula e olho visível **ou oclusão convincente**. Preservar só pixels da coroa não demonstra isso. Rever novamente em47, nas três frações de galeria, e comparar com o personagem próprio antes de planejar o ciclo/Main.

Há uma preocupação secundária: os braços muito estendidos dominam a silhueta agachada e tornam menos imediata a leitura dos cotovelos/pelve/joelhos. Não a transformo em defeito antropométrico provado nem peço reautoria geral apenas por medidas2D. A correção facial deve ser lida junto do tronco/pescoço/ombros; verificar se a inclinação transmite o alcance sem impressão de alongamento dos braços. A fonte atual não recebe aceite anatômico completo por ter sockets próximos.

## Partes úteis e integridade

As duas pegas e o cabo curto permanecem legíveis; a ponta é distinguível. A ferramenta é a própria fonte SE literal, sem esticamento ou recoloração. O compositor separado declara honestamente Q25SE no chão, sem inventar uma pedra ou usar família `hoe` para contornar a recusa canônica. Esses fatos podem ser preservados na próxima autoria, mas não aprovam esta face.

Auditoria técnica independente: **99 verificações, zero falhas e43arquivos fixados**. Nativos headless98/0 eGPU106/0, registros estritos e foco aprovados,18fontes rastreadas iguais antes/depois e ao disco. Confirmei os hashes e dimensões reais, pixels de pele nas palmas, a recomposição NPZ→equipped RGBA e a transformação rígida para o Q25SE fixo. Os dois viewports foram decodificados por inteiro e conferidos contra seus hashes de arquivo/RGBA registrados. Os três locais são frações de galeria, não posições no mapa.

A fonte usa sample13/contrato15, pickaxe/down_right/chave2 e corpo80×96/pivot40,60/registro0/densidade56, render47. O teste nativo aprovado mantém a recusa normal `noncanonical_contact` e testa metadados/ângulo/origem/fonte/família/direção inválidos. Os helpers S/S4 e o renderer normal continuam literais. A primeira versão do meu observer exigiu igualdade dos RGB invisíveis na coroa; ela falhou por66pixels transparentes normalizados, embora alpha e209pixels visíveis fossem exatos. Os arquivos `*_attempt01` preservam a hipótese errada; o sucessor verifica alpha e RGBA visível sem tolerância. Isso não mudou o parecer óptico nem qualquer original.

Não há minério, alcance, contato com pedra, oclusão do mundo, FX, ciclo, input/Main, tiers ou publicação aprovados. A evidência atual e a retenção devem permanecer preservadas. Próxima etapa: nova autoria facial/anatômica localizada, nova composição de origem e novo parecer antes de Main/ciclo.
