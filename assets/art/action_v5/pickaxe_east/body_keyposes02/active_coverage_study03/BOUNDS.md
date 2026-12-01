# Enclosure e premissas numéricas

## Domínio geométrico

O domínio é `phase ∈ [.4,.7]`, `|feet.x|, |feet.y| ≤ 8192`, canvas64, pivot `(32,60)`, registro `(0,0)`, altura47/referência56, âncoras E literais P `(14,32)`, S `(14,24)`, aresta `(24,9)`. A guarda física de MiningPose continua distância quadrática origem→feet `≤ .0001`; a prova suficiente relaxa esse disco para uma caixa por eixo `.01000001`, cobrindo também arredondamento da comparação float32. A caixa é mais ampla que o disco e pode rejeitar spans que seriam válidos.

Os nós ativos foram lidos do relatório nativo fechado do perfil02: `.4 = (19.139476776123047,-16.192827224731445)`, `.5 = (16,-12)`, `.7 = (25,-12)`. O vetor tip é linear em cada um dos dois trechos, com rotação75° constante. A conta não altera o caminho nem consulta mineral/alvo.

Seja `s=float32(47/56)=0.8392857313156128`, `b=54/64`, `p=(32,60)`, `e=(10,-23)`, `g=(0,-8)` e `R` a rotação constante. A referência ideal por fase é:

```text
L(t) = tip(t) - R e s
D(t) = p s + L(t) + delta
N    = round(tool_before_round) - round(body_before_round)
hP   = palmaP_float32 * b
hS   = palmaS_float32 * b
G    = R g s
```

Os erros ideais são `|hP-N|` e `|hS-(N+G)|`. A translação mundial desaparece dessa expressão ideal; seus efeitos de precisão finita ficam nas guardas abaixo. Não se recalculam palmas, arte ou origem autoral em função de feet.

## Guardas separadas

| Termo | Limite por eixo / escalar | Papel |
|---|---:|---|
| Entrada relativa de arredondamento, float32 | `.004` | Erros locais de interpolação/rig e arredondamentos mundiais dos dois inputs antes de round |
| Deslocamento aceito de captured_origin−feet | `.01000001` por eixo | Movimento admitido; não é erro numérico nem tolerância nova |
| Palma primária / diferença após raster | `.003` por eixo | Multiplicação de socket pela dimensão54/64 e operações mundiais do erro |
| Palma secundária / grip secundário | `.003` por eixo | Inclui rotação/escala da separação e sua soma mundial |
| Norma calculada | `.00001` | Guarda escalar adicional para a distância float32 |
| Análise Python double | `1e-10` para fora | Cálculos das raízes/limites deste observador |
| Banda de raiz | `±1e-10` de fase | Ambas as células nas mudanças de floor/ceil ficam explicitamente cobertas |

**Não há aumento da tolerância de 2 px do Renderer.** A prova suficiente soma essas guardas ao erro estimado e exige o total `≤2`. A prova de impossibilidade subtrai as guardas antes de exigir `>2`.

O orçamento float32 é externo e deliberadamente conservador. Os dados deste perfil mantêm os intermediários locais abaixo de128. Um orçamento de 48 arredondamentos locais por eixo, meia ULP em128 `=2^-17`, com fator2 para a cadeia divisão/escala, custa `0.000732421875`. Esse número supera a contagem efetiva de operações por eixo de lerp, rotação, reconstrução nativa e compensação do código observado. Reservando `0.00004` para conversão angular/trigonometria, chega-se a menos de `.0008` local.

Os intermediários mundiais ficam abaixo de16384 (8192 mais offsets muito menores que128). Duas meias ULPs no limite16384 custam `.001953125`; somadas ao orçamento local, ficam abaixo de `.0028`, contido em `.004`. Para palmas e grip secundário, os produtos locais são limitados e duas somas/diferenças mundiais somam menos de `.0021`, contido em `.003`. A norma na vizinhança da decisão de 2 px é coberta por `.00001`. Esses são limites de engenharia sob round-to-nearest binary32 e erro trigonométrico absoluto ≤`2^-20`; não são uma prova do código de máquina/libm do binário instalado.

As operações observadas usam Vector2/real_t e arredondamento por componente. A fonte primária do Godot descreve essa estrutura em [vector2.h](https://github.com/godotengine/godot/blob/master/core/math/vector2.h) e [vector2.cpp](https://github.com/godotengine/godot/blob/master/core/math/vector2.cpp). Esses links apontam para master e não certificam equivalência byte a byte com o compilador/binário4.7.2 instalado. Uma futura prova nativa focada continua necessária; este estudo não executou o motor.

## Todas as frações, sem grade de origens

Para cada intervalo fechado de fase, calcula-se o mínimo/máximo de cada eixo de D nos endpoints lineares. Ao intervalo se somam a caixa de deslocamento e a guarda numérica. O possível N inteiro fica no retângulo:

```text
floor(nextafter(min D - guarda, -infinito))
    ≤ N ≤
ceil(nextafter(max D + guarda, +infinito))
```

Como o retângulo é um relaxamento, inclui combinações entre eixos que talvez não ocorram juntas. Isso preserva suficiência, às custas de conservadorismo. A margem estritamente positiva também inclui a exceção de empates de arredondamento longe de zero quando os dois inputs cruzam o sinal em meias unidades; não se presume que D inteiro dê sempre um único N.

As raízes de `D_eixo ± guarda = inteiro` particionam cada trecho linear. Cada raiz recebe uma banda fechada para fora; não se decide um intervalo pelo ponto médio. Cada uma das66células é testada como intervalo completo. A norma é convexa; o maior erro sobre cada retângulo é limitado pelos extremos de componente, somando as guardas de palma e norma. A união cobre `.4..7` sem buraco, inclusive `.5` e o fim `.7`.

Esse é um certificado suficiente de todas as frações **condicional ao orçamento aritmético declarado**. Um intervalo sem certificado pode ser apenas conservador: por isso o relatório não chama todo ponto de uma lacuna de falha real.

## Testemunhas necessárias, separadas do enclosure

Para demonstrar que fontes adicionais são necessárias, criam-se origens float32 perto de200, bem dentro do domínio. Para um D com parte fracionária f, escolhem-se inputs de corpo `200-f/2` ou `200+.5-f/2`, colocando corpo e ferramenta em células de arredondamento que forçam floor ou ceil. Depois se quantizam feet e captured_origin uma única vez e se verifica a guarda de deslocamento real.

Só é usada uma testemunha quando uma banda de `.001` em torno de cada input mundial inteiro produz o mesmo resultado de round. Esse limite local contém o orçamento `.0008` e as ULPs mundiais menores perto de200. Se a banda cruzasse uma meia unidade, a testemunha seria descartada. Não se usa uma inferência a partir de uma origem ambígua.

Nas quatro fases escolhidas, cada fonte real falha em pelo menos uma testemunha forçada. Os pares de fases admitem alvos primários forçados separados por mais de `2*(2+sqrt(2)*.003+.00001)`. Nenhuma palma fixa, em qualquer coordenada, pode atender os dois discos. Isso prova o limite inferior 4 no domínio/guardas definidos, sem alegar mínimo absoluto 6 e sem contar o fracasso de uma caixa conservadora como impossibilidade.

## O que fica fora

Não se certificam corpos com canvas/pivot/altura diferentes, origem além do domínio, outro tier/direção/perfil, função trigonométrica com erro maior que a premissa, arte ou socket futuros, movimento além da guarda, preparo, recuperação, seleção efetiva por tempo, oclusão ou contato físico. A redução visual da sobra do cabo não muda esta geometria enquanto as âncoras/trecho útil permanecerem literais; ainda assim a nova ferramenta precisa de revisão visual própria.
