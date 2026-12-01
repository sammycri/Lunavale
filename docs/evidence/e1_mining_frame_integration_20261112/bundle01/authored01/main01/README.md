# Cobre autoral no controlador de ensaio

O pacote registrou os sprites próprios de cobre 1×1 e 2×2. A receita oeste verificou o ID, o caminho e a assinatura dos pixels da nova superfície. Os demais dados da família e o piso gerado foram iguais aos do [controle](../../main01/README.md). A montagem recusou a troca de geometria enquanto a receita oeste ainda apontava para a fonte anterior.

Os quatro níveis passaram em 128 gestos a 60 Hz. Todos os 64 acertos mantiveram a célula, o dano, o custo, as recompensas e o progresso após Continuar. No 2×2 autoral, **15 dos 64 acertos da matriz ficaram sem marca**. A tabela resume os pontos em que a verificação do efeito falhou.

| Vista | Tamanho | Acertos sem marca |
| --- | --- | ---: |
| Oeste | 2×2 | 4 |
| Sul | 2×2 | 4 |
| Sudoeste | 2×2 | 4 |
| Noroeste | 2×2 | 3 |

Na sessão em janela com a picareta inicial, os 496 quadros focados repetiram o resultado sem janela. A prancha mostra os dois acertos sem marca no percurso padrão. O registro identifica cada célula e os pés do personagem nos casos que ainda precisam de ajuste. O sprite e o seletor da família seguem em ensaio.

[Prancha no instante de impacto](native01/cobre_autoral_contatos_2x.png) · [Recibo](native01/receipt01.json) · [Laudos e quadros originais](native01/native_bundle_main01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/main01'
python -B "$work/run_bundle_main01.py" --godot $godot --output test-results/e1_frame_bundle_main_repro
python -B "$work/run_bundle_main01.py" --authored --godot $godot --output test-results/e1_frame_bundle_authored_repro
python -B "$work/run_bundle_main01.py" --authored --godot $godot --output test-results/e1_frame_bundle_authored_graphics --materials starter --routes standard --gpu
python -B "$work/archive_bundle_main01.py" test-results/e1_frame_bundle_main_repro test-results/e1_frame_bundle_authored_archive --authored test-results/e1_frame_bundle_authored_repro --graphics test-results/e1_frame_bundle_authored_graphics/starter_standard
~~~
