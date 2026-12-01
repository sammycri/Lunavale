# BL-007.08 — impacto nordeste nas duas sementes adicionais

A prova sobre o controlador conjunto 09 corrigiu oito golpes de cristal 1×1 e oito de cobre 2×2. Cada golpe foi repetido por teclado a 30, 60 e 144 Hz. As 2.424 leituras vizinhas permaneceram idênticas em 2.472 observações. [Recibo e posições](receipt01.json) · [Laudos nativos](native01.zip)

| Superfície e rota | Marca em 82424 | Marca em 84418 |
| --- | --- | --- |
| Cristal 1×1, faixa −10,5, passo 28 | (1069,5; 199), célula (33,6) | (365,5; 327), célula (11,10) |
| Cobre 2×2, faixa +3,25, passo 8 | (775,5; 512,5), célula (24,16) | (167,5; 288,5), célula (5,9) |

No cristal, a picareta gira +16° em torno da pega e usa os dois recortes do atlas autoral já revisado. A preparação manteve seus pixels e o recolhimento passa por 180, 213 e 246 ms. A pose assinada volta aos 279 ms. O maior passo do gume no recolhimento ficou abaixo de 1,99 px. A receita só é considerada para o cristal assinado, depois das receitas existentes. [Patch do cristal](crystal_impact_authored01.patch)

No cobre, a célula superior esquerda podia dar testemunha global quando a mira já havia passado à inferior esquerda. A nova condição exige essa relação específica, ausência de contato na célula capturada e um novo contato dentro dela. A rotação curta de +8° usa a pega e os comandos da arte existente. Na recuperação, o maior passo do gume foi de 1,575 px e o registro preservou ao menos oito pixels de pele por pega. Aos 246 ms, os comandos voltaram aos da pose assinada. [Patch do cobre](copper_lower01.patch)

As 48 transações ocorreram uma vez, com custo de quatro pontos e sem alteração de HP ou marca antes de 140 ms. As marcas foram confirmadas no primeiro passo após esse instante e a ação voltou ao repouso. A verificação ocorreu em cópia privada do controlador 09, incluindo o atlas impact_recovery_authored.png. A revisão em janela e a campanha conjunta seguem para a próxima validação.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/seed_holdout01'
$project = 'test-results/e1_ne_holdout_novo'
python -B "$work/run_ne_combined_holdouts01.py" --project $project --godot $godot --output northeast-holdouts
python -B "$work/archive_ne_holdouts01.py" --candidate "$project/test-results/northeast-holdouts"
~~~