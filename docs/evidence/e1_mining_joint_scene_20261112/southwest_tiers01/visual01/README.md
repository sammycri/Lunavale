# Sudoeste de cobre, ferro e lunar na cena da mina

Piloto gráfico privado do BL-011.05. O controlador `review_main_mining_southwest_tiers01.gd` executou os ciclos de oito poses nas pedras comuns de cobre 1×1 e 2×2. Cada combinação teve um golpe livre, um acerto na primeira posição admitida e um acerto na posição imediatamente anterior à colisão. A execução usou a faixa 0, comandos de jogo e captura de janela a 60 Hz.

## Resultados

- Seis sessões, 18 gestos e 558 PNGs originais. A janela teve foco em todas as amostras. Cada gesto tem 31 amostras, do repouso ao retorno ao repouso.
- As oito poses apareceram em todos os ciclos. A referência de chão do personagem permaneceu constante. Os desvios máximos de pegada das mãos foram 1,202 px e 1,226 px para a principal e a secundária ativa, respectivamente, dentro da tolerância assinada de 2 px. A revisão ampliada mostra o cabo apoiado na mão, o avanço do tronco no golpe e a volta da ferramenta junto ao corpo.
- No golpe livre, nenhuma fase apresentou cruzamento da ferramenta com pixels opacos da pedra. As 12 ações admitidas repetiram a célula, a posição, o custo, o HP, os itens, a XP e o ponto do efeito medidos no teste sem janela. O relógio do golpe permaneceu em 190 ms, resolvido no primeiro quadro de 60 Hz após esse instante, em 200 ms. As duas posições de acerto nos dois tamanhos exibem metal sobre a silhueta anterior da pedra nessa amostra. A pedra de HP 2 quebra no primeiro acerto dos três materiais e o quadro registra a ferramenta e o efeito após essa resolução.
- As diferenças entre os três materiais coincidiram com os pixels previstos pelos atlas e pelas camadas do herói nos 186 grupos de capturas. Em 120 grupos havia pixels de material visíveis. O recorte exclui a barra de itens.

A inspeção cobre a faixa 0 a 60 Hz. A matriz funcional separada cobre 30/60/120 Hz com a mesma fonte de poses. O piloto gráfico integra a evidência de sudoeste. A aceitação conjunta das oito vistas e dos quatro níveis continua pendente.

## Evidência e reprodução

- [Matriz funcional e fonte do controlador](../README.md)
- [Recibo e assinaturas dos originais](capture01/receipt01.json)
- [Contato e gesto livre em pedra 1×1](capture01/sudoeste_1x1.png)
- [Contato e gesto livre em pedra 2×2](capture01/sudoeste_2x2.png)
- [Doze amostras originais](capture01/signed_samples01.zip)
- Arquivo integral local `test-results/e1_sw_tiers_gpu02/native_sw_tiers_visual01.zip`, SHA-256 `3e766afcae9aa520fffb004fc8b19f3f48fd8b1c002b1340a77612c6ba9bb6b1`.

Na pasta do projeto, execute `python -B docs/evidence/e1_mining_joint_scene_20261112/southwest_tiers01/visual01/run_sw_tiers_visual01.py --godot <godot-console.exe> --output test-results/<nova-pasta> --gpu`. Em seguida, rode `python -B docs/evidence/e1_mining_joint_scene_20261112/southwest_tiers01/visual01/archive_sw_tiers_visual01.py test-results/<nova-pasta> --receipts test-results/<novos-recibos>`. A auditoria lê o baseline de `test-results/e1_sw_tiers_matrix01` por padrão. Use `--baseline` quando os relatórios da matriz estiverem em outra pasta. O gerador valida os insumos assinados antes de materializar o roteiro privado em `tests/`.
