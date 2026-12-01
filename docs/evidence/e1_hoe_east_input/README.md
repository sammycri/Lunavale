# Enxada E: parecer independente do piloto

O piloto da enxada inicial, voltado para leste, foi **aceito para liberar a autoria de S/N e das variantes de equipamento** em 20/10/2026. A aceitação resulta da revisão visual temporal e do uso no controlador real de Main; a contagem de verificações não substitui esse parecer. O catálogo de animações de produção continuou sem esse clipe durante a rodada. Não houve publicação da família nem conclusão de BL-011 ou E1.

## Observação visual

A sequência mostra levantamento acima do ombro, aceleração até o chão, recolhimento e retorno ao idle compacto. Os pés mantêm apoio estável durante o golpe. As duas mãos se distinguem sobre a haste, com escala e volume constantes; a cauda passa atrás do corpo durante a antecipação e a parte útil aparece à frente no contato. A separação em segmentos preserva um único equipamento rígido. A lâmina alcança a marca Q do solo, em vez de ser reposicionada para o centro do canteiro. Não observei o salto de apoio ou a extensão artificial de haste que motivariam rejeitar este piloto.

A revisão incluiu o filme de autoria de quinze poses, a prancha original e a sequência capturada em Main, extraída a 1× em `native_sequence.png`. A prancha apresenta o primeiro gesto e a volta ao idle por frequência. Os filmes abaixo preservam os trechos completos dos gestos, incluindo pausa e cancelamento. Quadros intermediários podem ser omitidos pela amostragem de vídeo a 30 fps; o quadro de contato 7 está visível nas três frequências de simulação.

- [30 Hz de simulação, vídeo a 30 fps](30/review.mp4).
- [60 Hz de simulação, vídeo a 30 fps](60/review.mp4).
- [144 Hz de simulação, vídeo a 30 fps](144/review.mp4).

## Comprovação funcional

`tests/test_hoe_pilot_flow.gd` percorreu título, início de história, caminhada e acionamento por eventos normais de teclado. Não atribuiu posição ou direção ao personagem. A única alteração adversarial direta foi trocar o nível de equipamento depois de iniciada uma ação, para comprovar o congelamento da intenção. O relógio foi fixado explicitamente em 08:00 para legibilidade. O perfil mineral aprovado foi instalado pelo startup normal de Main, sem a opção de perfil mineral de teste.

A rodada lógica passou 227 verificações. A rodada gráfica corrigida passou 735 verificações, em 251 imagens de 960×540, com 700 eventos e 1.479 atualizações simuladas. As nove ações concluídas nas frequências 30/60/144 Hz alteraram o solo uma única vez no quadro 7. O maior erro medido entre lâmina e Q foi 0,66 pixel lógico; a maior diferença entre mão e ponto de pega foi 0,77 pixel lógico. As imagens de contato também contêm pixels reais da lâmina até dois pixels do Q. As fontes tiveram hashes idênticos antes e depois, sem interrupção de foco durante a captura.

Foram exercitados contato normal, troca de slot e nível após a antecipação, movimento bloqueado durante a ação, pausa sem avanço do gesto ou efeito e cancelamento pelo menu antes do impacto. A seleção atual da barra pode mostrar outra ferramenta ou nível nos quadros do caso `frozen`; o personagem preserva a enxada inicial capturada no começo da ação. Isso comprova o contrato da intenção, sem apresentar arte de melhoria inexistente. Os níveis 1–3 retornam ausência de arte explicitamente e o renderer recusa essa composição.

## Recortes e limites

A captura foi feita por etapas. A caminhada normal entre canteiros foi executada pelo driver, mas não foi capturada continuamente; os vídeos têm cortes entre casos. Os intervalos omitidos estão listados em `extraction.json` e os tempos originais constam de `gpu_result.json`. Os filmes não representam uma rota inteira sem cortes, nem um ensaio de desempenho em tempo real.

Somente a enxada inicial E existe neste candidato. S/N, outras ferramentas e melhorias ainda dependem de autoria e de revisão. Não habilitar uma família incompleta no fluxo normal se os upgrades passarem a selecionar clipes ou equipamentos ausentes. A injeção deste piloto ocorre somente na memória do teste; o catálogo de produção é recarregado ao final. O harness exige a ausência inicial do clipe E e deve ser adaptado deliberadamente depois da publicação, antes de servir como regressão de produção.

A arte antiga do cenário vista no ensaio não recebe aprovação por este resultado. Tampouco se concluem qualidade dos NPCs, todas as direções/ações, certificação de plataformas móveis, desempenho, descoberta humana da dungeon ou E1 completa. Não foi acessado o save pessoal.

## Tentativa rejeitada e rastreabilidade

`attempt01_cadence/` preserva o primeiro resultado gráfico, harness e filmes. Embora seus contratos de contato tenham passado, um erro do acumulador de captura em 144 Hz produziu amostras extras em sequência. Essa tentativa foi **excluída do parecer temporal**. A correção subtrai o período e zera resíduos mínimos; a rodada limpa acrescenta uma verificação da distância temporal mínima entre imagens.

`index.json` registra os hashes dos relatórios, harnesses, filmes, contatos e prancha. `raw_frames_index.json` registra os hashes das imagens brutas de ambas as tentativas, preservadas localmente. Os diretórios `frames/` são ignorados pelo Git para evitar centenas de imagens duplicadas no checkpoint. Os filmes, quadros de contato e metadados permanecem versionáveis. Os logs precisam de `git add -f` por causa da regra global `*.log`.

Fontes congeladas durante o ensaio: Main, World, GameState, ArtLibrary, contratos de ação/contato, SemanticMotion, SemanticRenderer, manifestos, fontes da enxada, configurações e helpers do harness. Os hashes exatos constam dos campos `sources_before`/`sources_after` dos relatórios. O carregamento seguro de texturas importadas no catálogo mineral foi liberado somente após o encerramento desta rodada.
