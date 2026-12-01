# Relógios da mineração no controlador base

A matriz de oito direções e quatro níveis foi repetida com atualizações de ação a 30 e 144 Hz. A caminhada e a entrada nos menus usam o mesmo driver a 60 Hz em cada execução. Cada frequência passou em 128 gestos, 64 acertos, 48 quebras e oito retornos por Continuar. Foram 7.116 verificações a 30 Hz e 28.236 a 144 Hz.

A comparação com a [rodada de 60 Hz](../combined01/README.md) conferiu posições dos pés, células selecionadas, ramos, pontos de efeito, dano, custo, XP, remoção, recompensa e save. O evento ocorreu no primeiro quadro de atualização após o marco de contato. A navegação permanece fixa para comparar a mesma posição em cada relógio. As sessões de 30 e 144 Hz foram sem janela e usaram os dois percursos de cobre do piloto.

[Recibo](native01/receipt01.json) · [Relatórios e logs](native01/native_rates01.zip)

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/rates01'
python -B "$work/run_frame_rates01.py" --rate 30 --godot $godot --output test-results/e1_frame_rate30_01
python -B "$work/run_frame_rates01.py" --rate 144 --godot $godot --output test-results/e1_frame_rate144_01
python -B "$work/archive_frame_rates01.py" test-results test-results/e1_frame_rates_archive_new
~~~
