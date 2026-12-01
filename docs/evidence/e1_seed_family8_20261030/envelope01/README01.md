# Envelope candidato de semeadura8 + diferencial01

Preparação de perfil completo8direções para o reader de dados Root `body_action_family02.gd`. Nenhuma alteração no reader Root,helpers legados,fixtures,artes,Main,Game,manifestos ou projeto. Nenhum engine executado pelo autor. A família/controlador normal ainda não foi aprovada/publicada.

O perfil copia cada clip de fixture literalmente. Única adaptação:nas cópias S/E,acrescenta `held_grain_layer.depth=3` em todas as frames,pois seus helpers antigos aplicam esse valor no código apesar de o fixture não o declarar. Inverter essa adaptação reproduz os clips originais. Todos os outros valores,inclusive registros/pivôs e metadados históricos de review,persistem literais. Não reescrever os fixtures de origem.

Flight usa os valores dos helpers:release_socket S34,49/E47,41/N16,20/NE45,22/NW16,22/W16,35/SE50,43/SW27,47;heading de cada vista;160..250ms;arco4;distância25;referência47;anchor3,2;depth4S/E,−10N/NE/NW,30W/SE/SW. O grão S original8×8 é compartilhado.45PNG distintos são fixados por SHA. Nenhum alvo/terreno/Game aparece no envelope.

Perfil01 foi preparado quando faltava o parecer final W/SE/SW. Perfil02 muda somente status e acrescenta o recibo final dos ciclos554/0,ae4c961a…;os pares anteriores eram334/0. `directions` e `source_hashes` são idênticos entre01/02. Ponte/proveniências ficam preservadas. Os cinco recibos de fonte(S/E/N/NE+NW/W+SE+SW) são fixados na coorte;MainS04/E01/N não equivale a gate do controlador8.

O reader Root01(85410740…) aceitou estaticamente origem fracionária de sourceRect que o renderer recusa. Root produziu reader02(96f6e5c5…) com origem/tamanho inteiros para body/grão e recusa de canvas ausente/liberado. O harness usa somente02 e testa as corrupções relevantes. O autor deste envelope não editou nenhum reader Root ou golden helper.

## Escopo do harness

`tests/test_seed_family8_differential01.gd` compara6768prepares:8direções×47tempos×3origens fracionárias×alturas47/56/94×T/F. Tempos incluem todas11chaves e320ms com−1µs/exato/+1µs e11pontos intermediários. Comparação sem tolerância de keysets,tipos,números,phase/frame/bodyorigin/size/primaryhand,commands e textura resolvida. Somente anotações antigas `grain.plane` e `diagnostic_only` podem faltar no reader genérico e são registradas. Nenhum outro campo/transformação é normalizado. Resoluções incompletas não podem ser promovidas a equivalente.

23casos de corrupção/refusal cobrem schema/fontes/hash/caminhos/relógio,rect de body e grão com origem/tamanho fracionário,depths/held/anatomia e flight inválidos,além de resolver sem Texture2D. As recusas precisam limpar clips/texturas. Canvas nulo precisa retornarfalse em todasdireções/estoques. Cada corrupção ocorre só numa cópia em memória,sem tocar fonte. Perfil original e bytes da coorte devem terminar iguais.

Opcional `--rgba` cria dois SubViewports transparentes independentes256×256 e desenha comandos legados/candidatos através do mesmo renderer imutável. São528pares(8×11chaves×3alturas×2disponibilidades),comparação de bytes RGBA exata e retorno de draw verdadeiro. Registra hashes por par e salva os pares160ms/47/T(16PNGs originais),além de divergências. Não é um teste de Main,mundo,input,custo,save ou render de personagem94px como preview;94 é somente altura de ensaio de equivalência.

As texturas vêm de PNG decodificado uma vez e preservado em referências fortes. Reconfigurações negativas e resolução de comandos reutilizam o cache45. Há comparação do perfil completo antes/depois e hashes da coorte. Não há glob global.gd ou varredura de todas as texturas/scripts do projeto.

## Execução pelo coordenador

Somente projeto original `C:/Users/Sammy/Documents/ChatGPT/Lunavale Game`. Numérico: `--headless --path <original> --script res://tests/test_seed_family8_differential01.gd -- --evidence-root=res://test-results/e1_seed_family8_diff_20261030/headless01/native`.

RGBA: remover `--headless`,adicionar `--rgba` depois de`--`,usar fresh `test-results/e1_seed_family8_diff_20261030/gpu01/native`. O ensaio é offscreen,sem dependência de foco para passos de gameplay;Root continua coordenando uso deGPU e `e1_native_capture_status.json` para não interferir em outras capturas. Não abrir imagens/painéis enquanto status ativo.

Pasta existente é recusada. Precondição/pins inválidos produzem setup_abort01. Manter tentativas e criar sucessor fresh. Só relatórios nativos sem falhas + revisão independente podem aprovar equivalência do envelope/reader02. Uma diferença deve ser reportada ao autor Root do reader,nunca corrigida no helper golden ou dispensada. Depois virão os gates do controlador único8,sem concluir E1/publicar por estes testes isolados.
