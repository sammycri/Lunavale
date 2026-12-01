# Recolhimento ao sul, fonte privada

A fonte recuperada do Workbench é o desenho `cc79cd02-c07d-4224-9871-b5312aa6d1b8`, com oito poses originais. A auditoria refez os 25 hashes dos downloads, compôs cada NPZ na ordem das camadas do Workbench, conferiu os pixels visíveis e a transparência contra os oito PNGs integrais e confirmou a cabeça sul literal. A mão de apoio toca pixels opacos da vara em todas as seis poses em que está ativa. Na guarda N, cinco pixels da vara ainda ficam visíveis atrás do corpo.

- Os cancelamentos K0–K3 guardam a vara pelo lado esquerdo da tela.
- Os cancelamentos K4–K6 e a saída K7 sem sucesso guardam a vara com um arco pela cintura.
- A captura K7 acrescenta a puxada C e segue para o mesmo repouso. O caminho recebe a decisão de captura do controlador; as poses têm apenas autoridade visual.

A [auditoria](raw_review02.json) aponta as duas pranchas cronológicas revisadas e o manifesto da origem. A [migração](migration01.json) registra 22 PNGs novos exportados literalmente e um total de 49 texturas fortes com lançamento e repouso. O [leitor](../../../scripts/review/rod_south_exit_source01.gd) reaproveita o relógio e desenho da saída leste. A primeira pose usa o leitor sul de lançamento já aceito. A última usa o idle sul original de 64×64, com pivô 32,60.

Para o próximo ensaio, a [bancada](../../../tests/review_rod_south_exit_source01.gd) está pronta e tem [59 fontes fixadas](source_freeze01.json). Execute com `tools/run_scoped_candidate.py` e `--script res://tests/review_rod_south_exit_source01.gd` em destinos novos, importando os assets antes da primeira execução. O modo GPU deve registrar uma prancha de todos os percursos e 19 amostras de 60 Hz. As ligações de entrada, o retorno e o relógio de 30/60/144 Hz fazem parte do ensaio.

O exame das poses e a migração estão concluídos. Permanecem pendentes a execução nativa desta bancada e a revisão do ciclo no controlador. Nenhuma alteração foi feita no jogo normal.

