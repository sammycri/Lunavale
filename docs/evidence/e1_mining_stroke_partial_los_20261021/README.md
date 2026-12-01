# BL-007.04 — obstrução parcial e dependência do dt

**Reteste posterior:** a correção por malha espacial global resolveu esta reprodução; ver `refined03/README.md` e seus novos resultados. Os achados abaixo descrevem a fonte histórica fea9f80a e permanecem preservados.

21/10/2026. **Defeito confirmado no gancho candidato:** a consulta inteira recusa um recurso cujo primeiro ponto está obstruído, embora a mesma passagem posterior tenha LOS; dividir o movimento em updates permite o acerto. Não é falha de energia, origem ou volume. A coordenação recebeu a reprodução; o cartão permanece aberto.

Fixture headless declarada: ator `(777,696)`, direção RIGHT, cobre03b em `(800,700)` com HP3, perfil candidato E original16→25, sem deslocar ator/minério durante o golpe. A única alteração de cenário é uma pequena obstrução retangular sintética; não representa arte de parede ou a frequência desse arranjo nos mapas. Geometria, World/LOS e ação são os códigos reais. Cada repetição começa por calibração explícita; o uso da ferramenta chega pelo input normal de **Espaço**. Não há caminhada, captura gráfica ou prova de descoberta humana.

## Reprodução refinada

`refined02/observe.gd`, `refined02/result.json` e `refined02/attempt01.log`: obstáculo **Rect2(787;701,875;0,5;0,25)**. O ator está fora de sua caixa expandida por9×5. Primeiro contato geométrico em ponta `(793,683)`, impacto≈`(794,9822;684,8928)` e destino LOS≈`(794,9822;696,8928)` é obstruído. Um ponto posterior de interseção, ponta≈`(797,3125;683,4792)`, tem destino≈`(797,4896;696,8912)` livre.

Além da LOS real amostrada do World, uma auditoria independente testa o raio contra as quatro arestas do mesmo retângulo expandido: primeiro raio bloqueado, posterior livre. A auditoria é diagnóstico, não substituição do solver ou da LOS de gameplay. Assim a divergência abaixo não depende somente de um canto pulado pela amostragem de8pixels.

| Mesma trajetória/cena | Resultado |
| --- | --- |
| Consulta inteira0→0,5s | sem contato |
| Consulta dividida32/30/60/144 partes | contato em todas |
| Espaço real + único update0,5s | HP3→3, energia100→100 |
| Espaço real +30Hz | HP3→2, energia100→96, contato observado0,166667s |
| Espaço real +60Hz | HP3→2, energia100→96, contato observado0,166667s |
| Espaço real +144Hz | HP3→2, energia100→96, contato observado0,159722s |

O gesto termina em todos os casos, ator permanece `(777,696)`, sem minério/recompensa porque o acerto não depleta HP3. Setup: zero problemas; oito eventos de teclado. As14fontes acompanhadas coincidem antes/depois e têm cópias exatas em `refined02/source_snapshot/`. Main executado SHA256 `fea9f80a2d0d9d482ed3a6bbbb75e2a12cb7d2a0bdd479dcb7c681849a6b6263`; Geometry `7927d5ef`; MiningStroke `66bbadd1`. Não se afirma estabilidade da árvore inteira. Save isolado e cena/áudio foram liberados; `project.godot` do usuário foi preservado.

## Causa e primeira observação preservada

`mining_stroke_contact` obtém apenas o **primeiro** toque geométrico por recurso no trecho recebido. Se a LOS desse ponto falha, pula o recurso para o restante desse trecho. Em updates menores, o trecho seguinte começa com a cabeça já intersectando a face e produz outro ponto/raio; por isso ele pode aceitar a continuação. O SAT contínuo individual está fora dessa decisão de LOS e não precisa ampliar a cabeça para corrigir o problema.

O `observe.gd` e o `result.json` na raiz preservam a primeira busca: obstáculo y701,625, mesmo resultado funcional e14fontes estáveis. Essa rodada usa somente a LOS real do World; sua abertura posterior pode incluir um canto não amostrado. Não foi apagada nem tratada como evidência única de raio geometricamente livre. A rodada `refined02/` adicionou o critério de raio×retângulo exato e encontrou y701,875 após112candidatos, mantendo origem, minério e trajetória fixos. O domínio de busca está explícito no JSON; o obstáculo escolhido permanece fixo nas consultas e ações comparadas.

Nenhuma fonte normal, teste, runner, volume, distância, LOS, arte ou catálogo foi alterado por QA. Não se conclui kit, oito vistas, profundidade ou BL-007.04 a partir desta investigação.
