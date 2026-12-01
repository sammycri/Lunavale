# Mira no chão durante o uso de ferramentas

Ensaio pela cena normal do jogo, começando pelo título e prólogo com save isolado. Depois do prólogo, a bancada posiciona o herói num trecho caminhável da fazenda para enquadrar o mesmo terreno. Seleção de ferramenta, movimento do ponteiro, preparo, rega e caminhada entram pelo fluxo normal de input.

No norte, a comparação com a mira oculta mostrou 594 pixels diferentes no tile marcado. Em uma linha que atravessa a silhueta, dez pixels mostram a borda e nove pixels centrais do herói mantêm a cor original. Na rega, a mira passou de `(592,656)` para `(560,656)` com direção bruta `(0,1)` e repouso constantes. Os 256 pixels alterados na região comparada ficaram nas duas células. A água permaneceu no primeiro tile, a energia ficou estável e andar limpou a mira do ponteiro. Esse ensaio registra uma causa reproduzível para a diferença entre células. Os dados históricos da rega continuam sem os valores do ponteiro.

O teste passou sem janela e com cinco capturas nativas em 960×540. A montagem usa recortes com ampliação inteira e preserva os originais no arquivo. [Prancha](reticle_native_pairs01.png) · [Medição de pixels](reticle_pixel_review01.json) · [Relatórios e originais](reticle_native01.zip)

Para repetir, materialize `test_joint_reticle_native01.gd.txt` em `tests/test_joint_reticle_native01.gd`, execute `tools/run_scoped_candidate.py` em modo gráfico com uma saída nova e passe o relatório nativo a `review_reticle_pixels01.py`. Esse recorte não encerra a revisão conjunta de BL-011.04.
