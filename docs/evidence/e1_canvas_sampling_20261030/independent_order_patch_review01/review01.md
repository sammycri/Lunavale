# Ordem de registro do Renderer — revisão independente

**Favorável à alteração exata de uma linha, junto aos metadados N equivalentes, para prosseguir a integração. Não é aprovação de publicação da família.**

Comparei o Core atual `cdcefc…` ao snapshot literal `81ebbe…` usado pelas provas anteriores: somente `body_origin` mudou de `(registered_feet-pivot*factor).round()` para `(feet-pivot*factor+Vector2(registration)*factor).round()`. O clone GPU05 é exatamente esse Core, removendo apenas `class_name` para evitar conflito de classe. Main continua byte a byte no SHA `c1bf946…`. A ordem agora coincide com o desenho normal do Main quando os metadados são iguais; equipamento, contato, profundidades, tamanho e tolerância não mudam.

**A combinação necessária é a linha mais N em P32/60, R0/2.** Não afirmar que só a linha corrige o N antigo P32/58, R0. O clone de metadados preserva sockets, contato, layers, origem/rotação de ferramenta, canvas e dataset; o Renderer continua validando o contrato canônico.

Decodifiquei e comparei os 108 PNGs de GPU04/05. Os 36 controles normal/original ficaram idênticos entre execuções. Em GPU05, a representação equivalente com a nova ordem é exatamente igual ao normal em **todos os 18 pontos**, zero pixels de diferença no viewport completo. O N original difere em 115/449/1023; trocar somente metadados em GPU04 ainda falha em 561/1023. Portanto, os dados sozinhos não resolvem o conjunto. Li a prancha dos quatro casos críticos e os três originais integrais do primeiro caso; `GPU_comparison18.json` fixa todas as medições.

Headless05/GPU05 registram 138/354 checks, zero falhas. O scan nativo de pegas prepara 622.080 combinações: quinze chaves N, quatro tiers, 96 X e 108 Y. Sem inválidos; máximos primário 1,414214 e secundário ativo 1,450389, abaixo do limite inalterado de 2 px. Esse scan é numérico, não animação/Main. Os oito clips da mineração publicada têm registro zero, com perfil/ponteiro preservados; nesse caso a expressão efetiva de origem permanece a mesma. Não substitui as regressões exigidas.

Auditoria independente: 389 checks/0, 194 pins. O hash antigo do Core nos relatórios históricos foi validado contra o snapshot literal, enquanto o Core novo foi validado separadamente pelo diff exato; não houve enfraquecimento geral dos pins. Nenhum motor/janela executado, nem arquivo de Core, arte, normal ou backlog editado pelo revisor.

Próximos gates: família 32 no leitor aprovado com preview desativado, GPU conjunto, rota normal do disco e regressões. Sem promessa de todas as frações do mundo, FPS ao vivo, publicação ou E1 concluída.
