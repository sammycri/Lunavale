# BL-007.08: domínio contínuo e impossibilidade de uma cabeça pequena fixa

**Uma pose de contato fixa por vista, com a cabeça pequena prevista para B, não pode tocar visualmente o minério 2×2 de todas as frações admitidas por neighbor8. Alongar o cabo ou mudar uma única postura não resolve essa incompatibilidade.** É preciso escolher o contrato sistêmico antes de mais autoria. A receita B permanece sem submissão e sem PNG.

## Domínio e contraprova

O pedido de Sammy fixa mundo em blocos iguais, pedra 1×1/2×2, gesto livre e movimento contínuo. A regra mais forte “o mesmo vizinho da célula dos pés para qualquer fração” foi uma decisão nossa documentada em `25_grade_e_interacao.md`; não deve ser tratada como a única interpretação possível daquele pedido.

Em chão livre, para cada passo direcional `s`, o domínio de pés é a união das quatro células `F−s`, onde `F` é o footprint do minério, retirando a região em que o corpo 18×10 colide com a reserva inteira. Paredes, outros recursos e LOS podem reduzir esse domínio num mapa particular. O ponteiro não é necessário à contraprova: o subconjunto de teclado já basta.

Para a reserva atual `[928,352]..[992,416]`, o retângulo proibido dos pés é `[919,347]..[1001,421]`, incluindo a fronteira de contato. Considere os seguintes pés, ambos fora dele:

| Pés contínuos | Célula dos pés | Vizinho SE selecionado | Ocupante |
| --- | --- | --- | --- |
| `(959.875,320.125)` | `(29,10)` | `(30,11)` | O mesmo minério 2×2 |
| `(896.125,383.875)` | `(28,11)` | `(29,12)` | O mesmo minério 2×2 |

Uma sala livre com esse único recurso admite ambos e LOS livre, ignorando somente o próprio minério. **Não alego que os dois extremos tenham sido percorridos nativamente na sala 82424**: são uma configuração permitida pelo contrato geral. Nenhum resultado novo de input, geração, parede ou navegação foi inventado.

Projete os dois pés na diagonal transversal `u=(1,−1)/sqrt(2)`. Sua separação projetada é **90,156 px**. O alfa da mesma fonte própria congelada, rasterizada 67×67 pelo lookup já usado no diagnóstico, contém 2125 células opacas e tem largura fechada de apenas **53,033 px** nessa direção.

Se uma cabeça fixa `H`, deslocada por uma pose fixa `t`, toca a rocha `R` em ambos, necessariamente:

`largura_u(H) + largura_u(R) ≥ |u·(origemA−origemB)|`.

O deslocamento `t` cancela. Logo a cabeça precisaria largura projetada de **37,123 px**; concedendo **4 px** conservadores para arredondamento de origem e células raster, ainda precisaria **33,123 px**. A cabeça B 16×11 nativos tem diâmetro máximo **16,296 px lógicos**, mesmo girada na orientação mais favorável. Nem braços diferentes nem cabo maior alteram essa desigualdade se a mesma pose se repete em todas as origens. Ignorar oclusão pelo próprio corpo torna a prova mais favorável à ferramenta; não é a causa da falha.

Isto refuta a cobertura universal de uma cabeça pequena fixa na proporção escolhida. Não refuta uma cabeça gigantesca, poses que mudem com o contexto ou outro contrato visual. A prova e os hashes estão em `certificate01.json`; alfa foi consultado apenas offline, nunca como autoridade de dano. Não foi escolhido um endpoint para passar um caso.

## Três contratos possíveis

Todos podem preservar blocos iguais, footprints 1×1/2×2, dano por célula inteira, gesto livre e movimento contínuo. Diferem no domínio exato de seleção e no significado da apresentação.

| Alternativa | O que preserva / muda | Custo e risco |
| --- | --- | --- |
| **1. Apresentação adaptada à célula capturada** | Mantém neighbor8 e todas as frações. A pose usa a relação origem→célula congelada, inclusive no vazio; não consulta ocupante/alfa para escolher alcance. Exige atuação e pegas próprias, segmentos rígidos e um envelope humano explícito. | Maior autoria/rig, menor mudança na lógica. Antes de sprites, provar que o envelope pode cobrir o domínio. Mirar o centro de todo tile não é automaticamente alcançável nem prova contato com sua silhueta. Uma adaptação por célula é um novo contrato de apresentação, não “a mesma pose sem fitting”. Nenhum limite humano pode virar veto oculto de HP. |
| **2. Seleção por ponto contínuo da ferramenta** | Mantém gesto livre e dano no ocupante da célula selecionada, sem microacerto de pixels. A célula deriva de um ponto de alcance lógico relativo à origem; pode mudar quando o personagem anda dentro do tile. Muda explicitamente a promessa neighbor8 por fração e o comportamento do ponteiro/indicador. | Mudança média em seleção/UI/captura/regressões; pode reaproveitar mais poses fixas. O fallback primário da referência seleciona por ponto: 32/36 são apenas a comparação dimensional da referência a partir do centro da bbox, não comprimento certificado de ferramenta nem constantes prontas para os nossos pés. Escolher parâmetros próprios e versionar o domínio. Isso tampouco garante contato de alfa com toda borda vazia de um sprite insetado. |
| **3. Convenção visual de área/impacto na célula** | Mantém neighbor8 integral e poses humanas fixas. O golpe representa atuação no bloco; o feedback corresponde à célula congelada. A ponta não precisa coincidir em pixels com toda superfície. | Menor alteração lógica; exige decisão artística consciente e feedback convincente. Não chamar faísca remota de contato físico, não inventar witness, nem esticar picareta. Pode ser inadequada se ferramentas comuns tiverem de parecer estritamente físicas; avaliar a linguagem visual do jogo antes de aceitar. A referência comprova separação lógica/desenho, não esta convenção exata em todas as frações. |

## Decisão recomendada antes de produzir

Congelar a decisão entre **adaptação humana à célula** e **seleção por ponto contínuo**, se o objetivo continuar sendo contato físico convincente. Se a prioridade for neighbor8 invariável com uma única pose por vista, aceitar explicitamente a convenção simbólica e trocar o gate visual impossível. Não prometer simultaneamente os três requisitos incompatíveis: domínio integral atual, cabeça pequena/pose única e contato fechado em toda fração.

Não restaurar o veto R2 de 2 px. Ele mede corpo→célula, não contato da cabeça; já recusou os centros E/W que tinham contato visual fechado. Repeti-lo rejeitaria casos bons sem explicar o domínio. A opção 2 muda a seleção de forma explícita e previsível, em vez de manter o tile destacado e negar seu efeito por outra distância escondida.

Próximo passo mínimo: Root escolher uma das três convenções e seu alcance de produto; registrar a substituição de requisito e preservar as provas históricas. Só então fazer uma prova de envelope/dados de uma vista, antes de nova arte ou campanha de testes. Os três pés atuais continuam úteis como regressão limitada; nunca provam o contínuo. Nada foi alterado em Main, regra de dano, minério, ator, collider ou backlog por esta análise.
