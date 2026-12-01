# BL-007.08 — alcance sudeste a 144 Hz

Os 24 vãos estão nos passos 7 e 8 da faixa central, em cobre, ferro e cristal 1×1, nos quatro níveis. As duas posições dos pés de cada material produzem a mesma projeção da ferramenta após o arredondamento. A cabeça fica um pixel acima e à esquerda da posição que o primeiro apoio corrigido alcança a 60 Hz. Corpo e palmas usam seus próprios pontos de arredondamento e diferem um pixel entre os dois passos. A diferença aparece no alcance visual de K2. A célula, a visada, a transação e o relógio já concordavam. [Piloto anterior](../README.md)

| Material | Célula | Vão anterior | Marca após ajuste |
| --- | --- | --- | --- |
| Cobre | (8, 19) | √29 px | (260, 618), vértice |
| Ferro | (32, 18) | √29 px | (1032, 581), vértice |
| Cristal | (22, 23) | 5 px | X 711,5 e Y 741, aresta |

O módulo privado acrescenta o alcance (+4,+4) depois das alternativas já aceitas, somente para uma superfície 1×1 assinada e quando a pose sem ajuste tem vão. A correção usa o mesmo recorte esquerdo de K2. As palmas e a ferramenta se deslocam juntas e a posição do corpo permanece fixa. O recorte mantém 3 e 8 pixels de ligação das palmas em K2. A meia extensão em K1 e o retorno em K3 permanecem (+2,+2), como no alcance (+3,+3). O deslocamento extra só aparece de 190 a 230 ms. A marca permanece na célula selecionada.

## Prova em cópia privada

- As matrizes em 30, 60 e 144 Hz fecharam os 24 vãos e preservaram os 2.664 contatos sudeste anteriores, com a mesma posição dos pés e o mesmo registro de mira, visada e limite de colisão. Pedra manteve os resultados nos três relógios.
- Os 216 estados raster das posições corrigidas conservaram a ligação de pelo menos três pixels de cada palma visível e ficaram sem sobreposição visível antes de K2.
- Os 24 golpes completados por teclado a 144 Hz acertaram uma vez no primeiro quadro depois de 190 ms, em 28/144 s. O custo foi 4 por golpe. A marca coincidiu com a pose preparada. HP, minério e XP seguiram a regra de cada nível.
- Os oito replays de cobre 2×2, duas colunas em quatro níveis, repetiram os 1.080 registros e as oito transações anteriores. A amostra inclui as repetições por coluna e 648 registros admitidos.

A integração privada usa `candidate05.gd.txt` como sucessor do módulo sudeste. A família combinada já encaminha a preparação no quarto argumento de `shift_at`. As fontes compartilhadas ficaram intactas. Esta rodada foi sem janela e cobre os corredores amostrados.

## Reprodução

Use uma cópia do projeto em `test-results` com texturas importadas e preserve as fontes assinadas das rodadas combinadas. Para sondar o perfil anterior, omita `--candidate` e escolha uma saída nova.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/rates01'
python -B "$work/run_se_rates01.py" --project $copia --godot $godot --output southeast-rates-candidate01 --candidate "$work/candidate05.gd.txt" --rates 30 60 144
python -B "$work/run_se_rates01.py" --project $copia --godot $godot --output southeast-rates-paid02 --candidate "$work/candidate05.gd.txt" --paid --materials copper iron crystal
~~~

Para o controle 2×2, instale o módulo candidato em `scripts/mining_frame_southeast.gd` apenas na cópia. Execute `run_native_large_cuffs01.py` de [large02](../../large02/README.md) nas faces `left` e `right` com os quatro níveis, usando saídas `southeast-rates-large-left01` e `southeast-rates-large-right01`. Restaure depois o módulo original da cópia. O comparador lê as saídas da cópia e o lote anterior.

~~~powershell
python -B "$work/archive_se_rates01.py" "$copia/test-results"
~~~

[Recibo](receipt01.json) · [Relatórios nativos](native01.zip)
