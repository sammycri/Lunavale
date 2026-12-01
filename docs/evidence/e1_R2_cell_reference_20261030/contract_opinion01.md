# E/W: contato visível recusado pelo R2 — parecer de contrato

Leitura independente em 30/10/2026. Escopo: referência estática já autorizada e reanálise matemática dos relatórios existentes. Nenhum jogo, engine, janela ou novo extrator foi executado. Não houve alteração em alcance, seleção, arte, rig, minério, efeito, mundo, Core ou manifest normal. Este parecer não aprova R2, publicação ou E1.

**Recomendação para decisão da coordenação:** a regra simétrica de célula vizinha já presente em `WorldGrid`/`WorkIntent` é a alternativa pura mais simples que elimina a recusa E/W observada. Se ela for escolhida, a prévia e o efeito devem obedecer à mesma célula capturada, sem o veto adicional de distância corpo→célula de 2 px. Isso resolve a contradição lógica dos dois casos E/W; não resolve, por si só, a apresentação das demais vistas. Portanto, trata-se de uma proposta de contrato para um candidato isolado, não de autorização para promovê-lo.

## O que a referência comprova

A leitura de 21/10 foi reutilizada e os trechos relevantes foram relidos em 30/10. O DLL instalado continua com SHA-256 `7f1e5b8e58d2758b78570ba771bbeb03d33522f62188bf6c32edf0cf626deaee`, idêntico ao da versão 1.6.15.24356 registrada na análise anterior. Versão/MVID provêm daquele recibo; a igualdade do arquivo foi verificada novamente. Os caminhos e hashes de todos os recibos, extratos privados e fontes consultados estão em `review01.json`. Nenhum CIL ou asset proprietário foi copiado para este dossiê.

| Fato estático observado | Fonte primária local / token | Consequência limitada |
| --- | --- | --- |
| O mundo usa tile de 64 unidades, fonte de 16 e ampliação 4. A célula do personagem deriva de StandingPixel/64. | `Character.get_Tile`, `0x06000510`; constantes do assembly | Célula de interação e posição contínua do ator são conceitos distintos. Não converter 64 em alcance radial do corpo. |
| O ramo de clique próximo consulta raio 1 comparando diferenças absolutas de coordenadas de tiles em cada eixo. | `Utility.withinRadiusOfPlayer`, `0x0600169a`; `Character.GetToolLocation`, `0x06000553` | Há precedente para vizinhança de células por eixos, inclusive diagonais sob as demais condições do ramo. Não é teste de distância entre pixels da lâmina e pedra. |
| Há fallback direcional em quatro direções, construído 48 unidades além da borda correspondente da bbox; há ramo especial de 64 para clique na própria célula quando a ferramenta não a aceita. Bbox normal do Farmer: 48×32 em mundo de tile64. | `GetToolLocation`, `0x06000553/554`; `Farmer.GetBoundingBox`, `0x06000910` | Não é um raio universal de 48 a partir dos pés. As medidas não justificam o R2 de Lunavale, cuja bbox candidata é 18×10 em tile32. Também não comprovam oito animações de Stardew. |
| `Farmer.useTool` consulta GetToolLocation no caminho local e passa as coordenadas para DoFunction. Pickaxe converte coordenadas em tile, chama a ação da localização e consulta objetos. O gesto começa antes dessa resolução. | `Farmer.useTool`, `0x06000937`; `Pickaxe.beginUsing/DoFunction`, `0x06001896/1897` | Há separação entre gesto e resolução por célula/objeto. Não se encontrou no caminho relevante uma consulta de alpha ou um teste corpo→célula≤2 antes de todo golpe. Isso não exclui outras condições fora do recorte lido. |
| Se o primeiro objeto não existe, a picareta tenta amostras transversais a ±8 unidades, convertidas outra vez em tiles. | `Pickaxe.DoFunction`, `0x06001897` | É tolerância dependente da ocupação. **Não importar:** viola nosso requisito de não procurar outro alvo depois do início. |
| O desenho da ferramenta é separado do corpo; norte usa plano distante e pode ficar oculto. | `e1_stardew_mining_motion_20261021/reference_motion.md` e recibo privado daquela leitura | Não mover N ao primeiro plano só para obter testemunho visível; oclusão não é distância infinita. |

Referências de continuidade: `docs/evidence/e1_tile_reference_20261021/local_mechanics.md`, `current_system.md` e `docs/evidence/e1_stardew_mining_motion_20261021/reference_motion.md`. Os extratos completos permanecem privados em `.local-checkpoints/stardew-reference/20261021-tiles-tools/`; sete métodos tiveram cross-check de bytes CIL entre dois leitores na análise anterior, e os sete registros continuam iguais. GetToolLocation foi relido no extrato, mas não está entre aqueles sete cross-checks: não aumentar a alegação.

## Por que o R2 recusa E/W

O seletor normal atual já escolhe uma célula adjacente: `floor(origin/32) + passo_da_direção`, ou o tile de ponteiro adjacente explicitamente aceito. Ele não consulta ocupante/alpha. O candidato R2 acrescenta outro requisito: a distância euclidiana entre a bbox 18×10 do ator e o quadrado inteiro da célula deve ser ≤2. O contorno da picareta, porém, pode tocar a face desenhada da pedra antes desse limite. Assim os dois contratos são independentes e podem discordar sem existir falha na transação nativa.

O gate diagnóstico preservado `3f7e4b8d…` registra exatamente isso: E/W no centro têm testemunho visual verdadeiro e gap 0, mas R2 nega, HP permanece 2 e custo 0. São seis contextos headless (duas vistas × três deltas) e dois GPU. A observação não autoriza usar o testemunho de pixels como regra de dano.

Reanálise independente em `review01.json`: **207 verificações, nenhuma falha**. Todos os 72 contextos headless e os 24 GPU selecionam a mesma célula adjacente direcional, sem ponteiro explícito. Retirar somente o veto R2 admitiria matematicamente todos eles; mudariam precisamente os 24 centros headless / oito centros GPU. Os outros 48/16 contextos já eram admitidos. Isso é **contrafactual de admissão**, não execução de dano/custo/LOS: os hits observados continuam 48/16 e as recusas observadas continuam 24/8.

| Centro GPU retido | Gap visível observado | Resultado nativo R2 observado | Consequência se a admissão for neighbor8 |
| --- | ---: | --- | --- |
| E / W | 0 / 0 | Recusa, HP2/custo0 | A recusa por distância deixa de existir nesses dois casos. |
| S / SE / NE / NW / SW | 2 / 8,6023 / 7,0711 / 4,1231 / 13,8924 | Recusa, HP2/custo0 | Também passam pela admissão: a apresentação destes centros precisa ser avaliada, não presumida correta. |
| N | Indeterminado: 65/65 pixels da cabeça da ferramenta ocultos pelo próprio ator | Recusa, HP2/custo0 | Admissão muda, mas não se infere contato visível da oclusão. |

As medidas são do minério 2×2 canônico de cobre, starter, três aproximações e navegação 60 Hz já capturados. Não extrapolar para pedras 1×1, outros tiers, doze aproximações ou corrida. O defeito SW nos **dois pontos já admitidos** continua separado: gaps 5,831/4,1231, ferramenta visível, sem oclusão própria. A autoria SW própria no plano Q25 é necessária independentemente da decisão de alcance.

## Regra proposta, sem implementação

1. No início, converter os pés contínuos para `C0 = floor(origin/32)` e canonizar a direção. Sem ponteiro elegível, escolher `C = C0 + passo8`. Com ponteiro válido, usar somente o seu tile se pertence à vizinhança imediata e não é C0; manter a política explícita atual para ponteiro inválido, incluindo sua recusa no candidato quando ele não corresponde à célula nativa. Não introduzir fallback novo ou permitir que um ponteiro recusado vire outro alvo silenciosamente.
2. A admissão espacial é `C != C0 && abs(C.x-C0.x)<=1 && abs(C.y-C0.y)<=1`, com limites representáveis e correspondência ao pedido capturado. Sem raio2, distância ao contorno, alpha, ocupante ou direção especial E/W. Sem grid-snap do ator. A vizinhança é a mesma em todas as oito vistas.
3. Congelar região, origem, heading, célula, tier, sequência e contexto nativo como hoje. Prévia destaca essa mesma célula e explica bloqueios; corpo e picareta não escolhem alvo. Troca de slot, câmera, ponteiro, animação ou pixel de ferramenta não retargeta a ação.
4. No marco nativo, revalidar o snapshot/estado/região e resolver **uma vez** o ocupante da célula capturada, com compatibilidade de ferramenta/tier, LOS/cantos, energia, HP/recompensa e consumo transacionais existentes. Vazio, removido ou recusado não busca vizinho. O gesto livre continua. Efeito visual usa apenas o evento nativo e não passa a controlar dano.

Essa política retoma um contrato de seleção já documentado em 21/10, mas retirar o veto opt-in R2 é uma decisão atual de design. O relatório não a executa nem trata o histórico como aceite atual. Não propor exceção E/W, raio diferente por direção, mineral aumentado ou ferramenta deslocada para esconder a contradição.

## Limite e próximo passo mínimo

Nenhuma regra que veja somente coordenadas de células consegue garantir que todas as artes futuras pareçam tocar o alvo: duas artes diferentes podem compartilhar a mesma célula e a regra deve responder igual. O que neighbor8 garante é consistência da admissão espacial para a célula destacada; a família visual precisa cobrir esse domínio por autoria própria e validação separada. Preservar R2 e corrigir a indicação de fora de alcance é outra escolha possível, mas apenas feedback não satisfaz por si só a expectativa relatada de bater quando a lâmina já encosta.

**Decisão necessária da coordenação:** escolher o contrato simétrico de célula ou manter corpo→célula2. Minha preferência técnica é o primeiro pela interação em blocos solicitada e pela ausência de necessidade de um veto físico tão curto na referência; não é reprodução exata do algoritmo do Stardew. Antes de uma promoção, um sucessor isolado deve executar primeiro os dois centros E/W conservados, confirmar célula/preview/um único efeito e reaplicar guardas existentes de vazio, remoção, ponteiro, parede/canto e sequência. Reusar os registros existentes; não repetir uma auditoria global para decidir essa hipótese. Os outros seis centros e as aproximações/fast cases pendentes continuam limites explícitos, e SW só segue após sua fonte própria.

**Lacuna objetiva do Stardew:** o recorte estático não comprova célula congelada no início para todos os caminhos de mouse/controle. Pelo contrário, useTool consulta GetToolLocation no momento da chamada e o overload lê lastClick/estado de entrada. Não concluir retarget de fato sem rastrear quem atualiza lastClick/facing durante a animação. Se essa equivalência for requisito, a próxima observação mínima é um único experimento manual autorizado, com posição fixa e direção/clique mudados entre início e efeito, registrando a célula inicial/final e o alvo atingido; ou um traço estático restrito aos escritores desses dois estados. Isso não é necessário para manter nosso requisito de snapshot imutável, e não foi iniciado aqui. Não há motivo para abrir o jogo ou ampliar a engenharia reversa nesta frente.

Recibo executável da reanálise: `review_reference01.py`; resultado: `review01.json`, SHA-256 `5108ba3541e42859943dc907c675c63645bf204cab539dd9a79db7cf2846a926`. O código lê fontes/relatórios e escreve somente este dossiê. Nenhum resultado contrafactual é registrado como teste nativo passado.
