# Capturas focadas do novo preparo W03

O Godot capturou 22 quadros originais de 960×540 no candidato privado. Os quatro golpes reais cobriram o menor e o maior alcance assinado com a picareta inicial e a lunar. Todos selecionaram a célula (29, 12) por teclado a 60 Hz. O foco foi confirmado antes e depois de cada leitura, e os pixels dos PNGs conferem com a viewport. [Laudo e hashes](report01.json)

A mão e o cabo descem entre os quadros de 117 e 133 ms, com a lâmina quase na vertical, junto ao lado esquerdo do cobre. O golpe de 150 ms conserva a pose e a marca de contato assinadas. Como o minério ocupa a área acima e à direita do herói, o lado esquerdo da cabeça da ferramenta ainda fica visível do lado de fora da massa no impacto. A mudança melhora a leitura da preparação e da descida. O enquadramento original e os recortes a 1× e 2× mostram o punho conectado e a pedra desobstruída. [Preparação extrema inicial](originais/starter/extremo_mao_alta.png) · [Descida extrema inicial](originais/starter/extremo_descida.png) · [Impacto extremo inicial](originais/starter/extremo_impacto.png)

A lunar quebra o minério na chamada real. Dois quadros diagnósticos mostram a pose de impacto com a pedra viva antes dessa chamada. O relógio foi restaurado e cada golpe real manteve uma cobrança e uma marca. A legenda de bancada ficou oculta e as partículas do golpe anterior foram limpas entre os casos. [Lunar extrema com pedra](originais/lunar/extremo_impacto_pedra_viva.png) · [Quebra real](originais/lunar/extremo_impacto.png)

O laudo acompanha o [resultado dos 840 golpes](../matrix01_report01.json) do mesmo leitor privado. A cópia de ensaio conserva os atlas importados e as fontes do teste.

```powershell
$dir = 'docs/evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/direction01/native_gpu01'
python -B "$dir/run_gpu_direction01.py" --godot '<Godot console>' --label gpu02
```

