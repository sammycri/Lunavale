# Parecer gráfico independente — BL-013

**Parecer favorável para encerrar BL-013 e liberar seus dependentes BL-011/012**, sujeito ao escopo documentado. Revisão em 20/10/2026, sem alterar runtime, regravar a cena ou gerar arte.

O material foi produzido pelo responsável de cenário e revisto independentemente pelo responsável de QA. A inspeção visual usou sequências de frames originais a 1×, comparando as três taxas, além das capturas de contato e pesca. Os quatro MP4s foram conferidos quanto a tamanho, duração, quantidade de frames e SHA-256. Esta revisão não afirma ter assistido a cada frame em reprodução contínua nem aprova uma animação pela mera diferença entre quadros.

## Seleção efetivamente revisada

O [índice final do pacote](../e1_visual_space/manifest.json) seleciona movement_30, movement_144, fishing_60 e transformações de janela do attempt_02; apenas movement_60 foi substituído pelo retry_60. O lote02 mantém suas duas falhas históricas causadas pela pausa do percurso60. Não deve ser descrito como um único ensaio com149PASS.

| Registro | Frames | Duração do MP4 a30fps | Fonte |
|---|---:|---:|---|
| movement_30 | 877 | 29,233s | attempt_02 |
| movement_60 | 868 | 28,933s | retry_60,62checks sem falha |
| movement_144 | 866 | 28,867s | attempt_02 |
| fishing_60 | 208 | 6,933s | attempt_02 |

Todos os vídeos são960×540,30fps; 30/60/144 descrevem atualizações da simulação, não performance medida. Foram selecionados2.819 frames. Os hashes dos vídeos conferem com o índice; as oito stills60 conferem com retry_60. Conferidos32 caminhos de fonte em cada relatório: runtime e artes são comuns; apenas o harness de captura mudou entre os lotes para tratar retomada de foco. Cada lote registra seus hashes antes/depois.

Hashes SHA-256 conferidos nesta revisão:

| Arquivo | SHA-256 |
|---|---|
| Índice manifest.json | 8ffee9bb2e0a3271e8aa69b5c3692c254defd8c803b18fdfb86c92e31e0ef379 |
| movement_30.mp4 | 14af88a6bf85bebe1800ed971bf0da0a682424cdb93f03d1ea40749fc8a303cf |
| movement_60.mp4 | 2949a5ea3940c61149468b183bfded8f04eabf94472d16295ba9e4fbbd15160c |
| movement_144.mp4 | f4fce8258b278c49a2938082723cd475a2fcfbd663fcb4154afbb35bd3810e94 |
| fishing_60.mp4 | a5fc894dc0d9833ee16acb92deb48e823220dc5083d9c1c027c609b2ba4b3fb8 |

Na repetição60, o frame275 mostra a pausa verdadeira. Frames274 e276 mantêm o herói em (494,667;291,067); a retomada pelo menu não o reposiciona. A lacuna de244ms de relógio real está declarada e não foi convertida em tempo simulado. Os percursos144 e a pesca foram capturados em segundo plano com eventos injetados: servem à prova gráfica/controlador, não à entrada humana nativa ou ergonomia.

## Trechos examinados e conclusão

- Casa: frames98/99/104/121 de30Hz;95/96/100/118 de60 e144Hz. A entrada no volume reduz a opacidade imediatamente, antes que o herói desapareça. A passagem posterior permanece legível; o objeto mantém seu pivô e proporção.
- Arco: frames676/686/703 de30Hz,668/680/695 de60Hz,667/679/694 de144Hz, mais o retorno no frame724 de144Hz. O corpo atravessa o vão e permanece visível quando a cabeça cruza a projeção do lintel. A opacidade recupera fora da sobreposição; não há colisão transformando o vão em parede.
- Copa: frame534 de30Hz e528 de60/144Hz, comparados com os percursos de entrada/saída e a prova funcional. Herói visível, tronco e copa permanecem em seu tamanho. A árvore é ornamental, não aprovação de uma árvore madura.
- Margem: frames850 de30Hz e840 de60/144Hz, com trace de pressão de2s. O corpo fica em chão seco no limite pintado. Depois do contato, posição final e posição de contato coincidem nos três percursos.
- Construções: stills norte/sul da casa e oficina e seus pressure probes mostram a separação entre o piso fechado e o telhado. A projeção autoral48px nativa é aceita para este perfil: frente e traseira bloqueiam, contorno e faixa acima−52 ficam livres.
- Pesca: lançamento, espera, mordida e resultado. Corpo, ponteira, linha e boia ficam legíveis na banda central; texto de instrução fica acima. A HUD normal volta após a captura. A comprovação de contato/energia/recompensa vem do controlador e dos testes separados, não de uma foto.

Nos trechos comparados não apareceu a alternância de amostragem espacial observada na antiga câmera fracionária. O índice registra origem de canvas inteira em todos os frames selecionados; a [comparação controlada anterior](../e1_scale_comparison/README.md) permanece a prova específica da redução de shimmer em regiões estáticas. A escala47/56 perde detalhe espacial da fonte; quantizar a câmera não recupera esse detalhe.

As transformações medidas são1× sem barras em960×540,1× com barras240/135 em1440×810 e2× sem barras em1920×1080. Os PNGs são render targets lógicos, não fotografias do desktop. A revisão leu o [probe independente de área segura](../2026-10-20_e1_touch_safe_area.md), que cobre16 combinações reais de getters e12 recortes sintéticos, e suas regressões197/83. Esta revisão não repetiu esses testes nem atribui certificação física de notch ou dispositivo.

## Limites e dívida remanescente

O aceite cobre a convenção de espaço, câmera, contato de chão, ordenação e visibilidade essencial da amostra integrada. Não aprova as animações legadas, empunhadura/alcance de ferramentas, todos os mapas, aparência final das bordas, rotina de NPCs, descoberta, diversão ou execução em Android/iOS. A faixa escura da bancada e a redução de detalhe47/56 permanecem explícitas.

Foi observado um detalhe de polimento fora do bloqueio de BL-013: o rótulo flutuante de resultado da pesca corta “Lambari-de-cobre”, porque main.gd limita draw_string a110 unidades. O toast completo conserva a informação. Registrar para revisão de feedback/UI, sem confundir com corte de personagem/ação por câmera.

BL-014 continua somente [especificado em preparação](../BL014_validator_preparation.md), aguardando os entregáveis reais de BL-011/012 e o encerramento pela coordenação. Nenhum validador de pipeline foi implementado ou executado nesta revisão.
