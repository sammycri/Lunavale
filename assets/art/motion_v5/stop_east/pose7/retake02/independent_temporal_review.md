# E7 retake02 — parecer temporal independente

Data: 21/10/2026. Revisor: QA (`qa_recuperada`).

**Favorável para o próximo piloto de controlador desta seleção, sem publicação.** A recuperação própria `run7 original → raw1 → raw8 → idle original`, com duração de 0,20 s, é compatível visualmente na bancada fixa a 47 px. Este parecer não se aplica à ponte anterior `7→0`, que continua rejeitada.

## Leitura visual

Examinei a prancha bruta, o `strip_1x.png` realmente desenhado por `Main.draw_character` e os quadros consecutivos 24–35, tanto no tamanho nativo quanto ampliados 3× por nearest. A escolha exclui a retomada evidente de corrida em raw2..7. Na seleção efetivamente desenhada, a bota recolhe o avanço de run7 em raw1, o joelho permanece compacto e raw8 acomoda a perna junto ao apoio antes do neutro. Não observo a nova abertura longa da passada nem a nova inclinação propulsiva que motivaram a retenção anterior.

O antebraço faz um pequeno contramovimento em raw1 e baixa em raw8; ombro, cabeça, cabelo e volume da roupa conservam a identidade. O trecho raw1→raw8 é curto, mas não exige uma troca de apoio completa nem relança o braço para outra corrida. A passagem raw8→idle termina o assentamento. Não encontrei defeito visual bloqueador nesse recorte. A continuidade observada é desta seleção de quatro desenhos; não aprova os intermediários omitidos.

### Conferência explícita de cabeça/facing nos endpoints

Reabri raw8 e o idle original lado a lado na fonte nativa ampliada 8× e no par renderizado 31→32 a 47 px (incluído em `endpoint_render31_32_3x.png`). **Há uma diferença de expressão e cor:** o olho de raw8 é mais aberto/claro, enquanto o idle o estreita/escurece; também mudam alguns realces do cabelo. A troca é perceptível e não deve ser descrita como uma cabeça pixel a pixel idêntica. Não vejo aumento da massa da cabeça, outro formato dominante de cabelo, rotação de nariz/mandíbula para outra vista ou mudança de facing. No trecho curto leio acomodação da expressão, sem bloqueador de identidade. Isso não comprova uma animação de piscar deliberadamente autorada.

O diagnóstico auxiliar registra 264 pixels visíveis com RGBA diferente entre as duas fontes, 198 na região `y<28`, além de 3.236 diferenças de RGB totalmente transparentes, que foram excluídas da contagem visível. Só dois pixels mudam alpha: `(20,12)` no cabelo e `(25,24)` no contorno junto à cabeça. Esses números localizam o que foi conferido; não substituem o julgamento visual. A folha `endpoint_sources_8x.png` preserva run7, raw1, raw8 e idle sem alinhamento corretivo. O parecer favorável considera explicitamente esse acento de olho/luzes e não decorre apenas de a perna ter parado de relançar a passada.

## Tomada e rastreabilidade

- Godot gráfico executado uma vez, pelo `render_pilot.gd` do autor, em saída nova `assets/art/motion_v5/evidence/stop_east_pose7_retake02/`. Console limpo de erros/avisos do Godot, 180 PNGs a 30 Hz; MP4 derivado com 180 quadros, 960×540, 30 fps e 6,00 s. A base da inspeção de pixels são os PNGs; H.264 não é prova de igualdade de pixels.
- As três emendas 26→27, 80→81 e 134→135 saem de run7 e entram na candidata0/fase0. Em cada crop fixo `(202,270,96,100)` há **516 pixels da paleta do ator e zero pixels diferentes**. São emendas ocupadas, não crops vazios.
- A ordem realmente capturada no primeiro ciclo é `26:run7; 27–28:candidata0; 29:raw1; 30–31:raw8; 32:idle da candidata; 33:idle normal`. Todas as quatro poses da candidata aparecem, sem inferir um quadro omitido pelo filme. Os outros dois cortes também passaram.
- As **14 fontes acompanhadas** coincidem antes/depois da execução, com o disco ao congelar e com as cópias em `source_snapshot/`. O conjunto inclui Main, ArtLibrary, ActorMotionCatalog, os três catálogos, project.godot, candidata, bancada, renderizador da bancada e os quatro PNGs utilizados. A modificação local do usuário em `project.godot` foi preservada.
- Os endpoints são os PNGs originais declarados no contrato. Run7 mantém seu registro `(0,1)`; raw1/raw8 e idle usam `(0,0)`. Não foi aplicado ajuste de bbox, escala corretiva, arraste de bloco ou edição de PNG por esta revisão. A escala normal 47/56 e o pivô autoral comum continuam explícitos.

Detalhes verificáveis: `independent_temporal_review/audit.json`, `index.json`, `consecutive24_35_1x.png` e `consecutive24_35_3x.png`; tomada em `evidence/stop_east_pose7_retake02/result.json`, `review.mp4` e `frames/`. O recibo `completion_receipt.json` registra uma geração incluída; não foi feita outra geração nesta revisão.

## Limites

Esta bancada injeta as novas PNGs decodificadas no cache da ArtLibrary e usa a fase fornecida pelo relógio da própria bancada. **Não certifica importação/entrega, escolha real da pose ao soltar Shift, movimento em mapa, taxas 30/60/144 do controlador, interrupções, colisão, posição mundial versus câmera ou publicação.** Os pés ficam na posição fracionária fixa `(250,25;350,25)` e a câmera é fixa; o cenário é uma calibração. A duração e os intervalos ainda precisam ser observados no controlador real, inclusive a primeira saída de run7 após outra pose. Não aumenta cobertura publicada ou fecha a família de animações.
