# Ferro e lunar — revisão construtiva dos seis pilotos E/S/N

**Proposta artística, sem render, PNG, receita ou alteração de fonte.** Li os originais GPU02 `frame_001/010/013/026.png` em1×/2×: cobre distingue-se; ferro e lunar continuam próximos do starter, sobretudo E/N. Não li toda a coorte nem antecipo o parecer independente. Oito starters, cobre, bancada, loader e receitas01 ficam protegidos.

A exigência de alpha/contorno exatamente iguais entre tiers foi uma restrição nossa. O usuário pediu corpo/animação reutilizável e equipamento trocável, o que exige pegas/rig consistentes; **não exige cabeçotes de silhueta idêntica**. Na revisão, proponho autorizar pequenas diferenças de construção no encaixe/cabeçote, com limite explícito, em vez de tentar tornar3a5 pixels interiores suficientes para identificar um upgrade.

## Construção proposta, sem aumentar a ferramenta inteira

| Material | Mudança física limitada | Por que pode aparecer em47px |
|---|---|---|
| Ferro | Encaixe reforçado de perfil escalonado: ombro curto de metal e retorno lateral do colar, até1–2px nativos além do contorno local. Face principal mais escura, bevel curto reto claro; não uma placa larga nem pá/machado | EmE o escalonamento muda o perfil abaixo da cabeça; emN a face lateral estreita ganha um ombro e dois planos de valor distintos.1–2px nativos representam≈0,84–1,68px na composição1×, e uma faixa sólida é mais estável que um rebite isolado |
| Lunar | Encaixe facetado de duas pequenas faces, com retorno inclinado/assimétrico, canal turquesa curto integrado a uma dessas faces. Perfil local diferente do degrau reto do ferro; metal azul-petróleo com face clara contida | A própria peça e o contraste dos planos devem identificar o material emE e nas facesN expostas. O canal ocupa alguns pixels ligados à peça, não um ponto brilhante sozinho. Sem aura, símbolo frontal forçado, novas pontas de alcance ou elipse lunar sobre a mão |

As duas pontas curvas continuam reconhecíveis como a mesma família; ponta de trabalho, contraponta, eixo do cabo e sua cauda curta permanecem. A ampliação é **local no colar**, não escala uniforme, cabo mais comprido ou cabeça inteira mais pesada. Madeira e seus apoios não serão redesenhados para criar espaço. A peça deve se reprojetar por ângulo/chave; o detalhe não vira um carimbo visível em todas as faces.

## Poses expostas e espaço real

EmE/S, a peça pode trabalhar nas faces do encaixe acima da mão secundária, conservando as zonas das pegas. Nas vistasE de carga/retirada vistas na GPU há cabeçote exposto; o perfil curto e a faixa de valor podem sobreviver em1×. NoN carga/avanço o metal aparece acima da cabeça; no recolhimento há uma faixa pequena e parcialmente ocluída. O desenho deve se orientar para esses planos existentes, sem mover profundidade, corpo ou mão para exibi-lo.

**EmN K2/K3, a ferramenta fica ocluída no corpo nas amostras010/013, respectivamente.** Não aumentar ou trazer o cabeçote à frente para demonstrar tier. Proponho nenhuma expansão de alpha nessas duas projeções, reprojetando a construção dentro do volume existente. Legibilidade será julgada onde há superfície exposta; ausência de reconhecimento durante oclusão real não se resolve desenhando através do personagem. A continuidade3D dessa redução aparente também precisará de revisão.

`geometry_constraints01.json` propõe envelopes de autoria por chave, não pixels já aprovados. E/S continuam crops40×56 e segmentos `[0,0,40,33]/0 + [0,33,40,23]/−20`. Todos os envelopes novos ficam emy≤24: não atravessam a divisão33 nem o recorte. N mantém48×64 **sem segmentos**; seus envelopes visíveis terminam emy39/43/48, cabendo no canvas. P/S, aresta, rect, escala, flags, origem, rotação e profundidade por chave são registrados literalmente. Não é necessário alterar descritores de equipamento para esta proposta. Se o desenho legível exigir isso, parar e propor a mudança e suas contraprovas antes de implementar.

O limite1–2px é normal ao contorno **local** do colar, dentro do envelope e fora das zonas protegidas; não permite preencher todo o retângulo. Manter centrosP/S/aresta RGBA e vedar nova alpha/hardware na vizinhança2px das pegas. Conservar a ponta e proibir qualquer nova extremidade que avance além do alcance já projetado no vetorP→aresta. Não prometer igualdade de todas as cores das vizinhanças: os planos metálicos podem mudar de rampa, como os21 casos já observados.

## Como validar a alteração do critério

Criar versões novas só após parecer. Guardas antigas de igualdade integral de alpha continuam válidas para os rasters01; uma nova guarda versionada permitirá delta de silhueta **somente** nesses envelopes/limites, preservando madeira/cauda, pegas, aresta/reach e partições. Caber no crop é condição necessária, não prova de não cortar a peça no renderer ou de boa anatomia.

Após eventual render: NPZ/PNG, contorno/conectividade, máscaras permitidas, paleta e contato/alcance factuais; depois composição no mesmo SemanticRenderer e corpo, lendo nativo1×/47px com oclusão literal. Nenhuma legenda ou zoom pode ser a razão de reconhecer ferro/lunar. Crescimento que cubra dedos/rosto/roupa à frente, recorte de peça, salto de peso entre chaves ou nova aparência de ferramenta gigante retém o piloto. Não dispensar a validação de contato por manter a coordenada da ponta.

Escopo de uma eventual autoria posterior: seis fontes/material×direção, agrupáveis em três jobs nativos gratuitos de duas views, zeroAI. **Nenhuma chamada está preparada ou autorizada por este documento.** Aguardamos o parecer de GPU02 e a decisão da root; W7 não foi consultado nem reenviado.
