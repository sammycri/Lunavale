# BL-007.08 — alcance autoral sul, cobre 2×2

Estado: **candidato focal revisado, não publicado**. Data:2026-11-20. Nenhum job de geração, crédito ou USD; nenhuma GPU/área de trabalho utilizada nesta revisão. SE e o terceiro caso norte não foram modificados.

## Resultado

8/8 execuções no Main passaram: célula superior direita(30,11) e guarda superior esquerda(29,11), nas quatro tiers0..3. Depósito procedural de cobre `ore:1:1:false:1`, seed82424, reserva(29,11), tamanho2×2; superfície autoral `copper_2x2_large01_take02`, retângulo de apresentação(927,346,67,67). O personagem caminhou com eventos de teclado até cada aproximação, selecionou picareta e golpeou por Espaço. A preferência de geração V2 e cada tier são fixtures explícitas, sem alegação de progressão natural para os equipamentos. O estado foi restaurado e o slot isolado removido.

- Direita: aço fechou contato de borda em(976,362.5), na célula capturada;1 marca e1 callback.
- Guarda esquerda: contato de borda em(952.5,357), mesma célula capturada;1 marca e1 callback.
- Contato autoral continua190ms; amostragem60Hz consome a transação em200ms. Custo4; dano respeita força da tier, limitado pelo HP disponível. A animação termina normalmente.
- Preparo até183.33ms:0pixels de penetração na superfície, todas as tiers.
- As duas palmas continuam ligadas ao corpo durante impacto/recuperação: mínimo6pixels de sobreposição no impacto à direita e8na primeira recuperação. Sobreposição é uma evidência de encaixe, não substitui julgamento de anatomia.

## Alteração autoral

A pose profunda anterior foi criada para a faixa esquerda e incluía avanço lateral+7. Apenas liberar sua seleção para a faixa direita não resolveu o contato; essa tentativa foi rejeitada. A variante nova usa avanço frontal(0,12), com poses próprias de corpo/braços no impacto e recolhas(0,6)/(0,3). Reaproveita exatamente o autor de camadas aprovado `build_south_art01.paint`, incluindo paleta, dobra de torso e suportes fixos. As palmas e a ferramenta recebem a mesma translação; tamanho, rotação, recorte, pixels e haste da ferramenta permanecem iguais. Os pés mantêm os pixels de apoio do kit. Não houve deslocamento do minério, alteração de alvo, FX compensatório ou retarget.

O atlas de entrega preserva os12slots antigos pixel a pixel e acrescenta3slots. A seleção nova é restrita à coluna direita da linha superior da reserva2×2, à superfície/bytes assinados e a contato observado dentro da célula capturada. A guarda esquerda mantém a receita anterior. Preparo e retorno após285ms permanecem originais.

## Revisão visual e limites

Foram inspecionadas as folhas de poses renderizadas por composição offline nearest-neighbor dos comandos nativos extraídos do Godot, incluindo preparo, descida, impacto e recuperação. O contato mais profundo lê como dobra do corpo com apoio preservado, duas mãos no cabo e recuperação em duas etapas; a ferramenta conserva a silhueta e o comprimento. O GIF disponibiliza todos os29samples a60Hz. Este recibo **não afirma captura GPU, playtest humano, aprovação artística global ou cobertura de todas as posições fracionárias/seeds**. A retirada do minério após golpe fatal não é simulada na folha: os comandos são amostrados antes da transação contra a mesma superfície, para comparação geométrica entre tiers.

Imagens: `south_right_sheet.png`, `south_right_contact.png`, `left_guard_sheet.png`, `left_guard_contact.png`.
Movimento: `south_right.gif`.
Dados: `native_summary01.json`, `motion_review01.json`, `native_motion01.json.gz`(relatório completo), `motion_run01.log`.

## Fonte recuperável e integração

1. Aplique `south_right_deep01.patch` sobre `scripts/mining_frame_recipes/south.gd`. Use `git apply --ignore-space-change` se a cópia usar finais de linha LF. O arquivo completo candidato e a base exata estão em `source/candidate/scripts/mining_frame_recipes/south.gd.txt` e `source/base/south.gd.txt`.
2. Copie `source/candidate/assets/art/action_v6/mining_frame_family_candidate01/south_right_deep01/poses.png` para o mesmo caminho relativo do projeto. Faça a importação Godot normal desse PNG. O loader continua verificando SHA256 de arquivo, pixels canônicos e canvas960×96.
3. O ensaio isolado carregou esse mesmo PNG como ImageTexture no cache de arte do harness para evitar reimportar todo o acervo. A única diferença de entrega é o URI, explicitamente registrado no recibo. Nenhuma alteração de main/art_library foi necessária.
4. `source/authoring/reproduce.py` usa apenas as imagens capturadas em `source/authoring/references/` e as funções autorais preservadas para reconstruir o PNG; requer Pillow. Não depende do espelho de teste nem de serviço externo. A fonte aprovada original está arquivada ao lado. A coordenação executou o reproducer numa cópia temporária e obteve os mesmos bytes do atlas arquivado.
5. `source/harness/` contém o ensaio e os dois helpers com o URI final, como `.gd.txt` para evitar compilação incidental; remova apenas `.txt` ao executá-los num projeto isolado. Depende dos módulos normais do jogo; hashes do runtime ensaiado estão em `receipt01.json`. Não substitui o runtime completo do projeto.

`receipt01.json` fixa hashes das fontes, PNG e arquivos arquivados. SHA256 do PNG: `0938bde2f1d57babb005e83655e1c51246ff1fd5d7dcd256509e6024224ff8a5`.

As primeiras tentativas de carregamento sem cache/importação falharam e não contam como PASS; permanecem no espelho diagnóstico. O único resultado de execução arquivado como aprovado é `motion_run01.log`, correspondente aos8casos relatados.
