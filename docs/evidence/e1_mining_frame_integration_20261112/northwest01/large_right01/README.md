# Noroeste no cobre 2×2, faixas +3,25 e +10,5

Piloto privado de BL-007.08 para a aresta inferior direita do cobre autoral. As duas sementes de teste tinham 56 golpes sem testemunha dentro da célula, distribuídos em dez posições locais. Em 12 golpes, o aço alcançava outra célula da mesma reserva. O novo gesto usa o mesmo cabo rígido com as duas mãos registradas, preservando a preparação e os pés.

## Validação

- As duas sementes 82424 e 84418 percorreram as rotas com setas até o colisor. Espaço congelou a mesma célula e o mesmo recurso das rotas anteriores. Todas as 56 lacunas fecharam nos quatro níveis de picareta. O noroeste do cobre 2×2 teve 340/340 contatos por semente.
- Os 56 golpes pagos custaram 4 de energia, aplicaram dano uma vez e emitiram uma única marca dentro da célula congelada. Houve 42 quebras com recompensa e 8 XP. A comparação preservou integralmente as 624 observações anteriores com marca, incluindo as 104 da faixa −10,5, além dos 16 controles W03.
- A análise de pixels conferiu pelo menos dois pixels de madeira em cada palma e erro máximo de registro de 1,991 px. O início do retorno coincide com o impacto e volta ao quadro assinado em 246 ms. O maior deslocamento da ponta entre amostras consecutivas de 1 ms foi de 2,236 px. A preparação em 0, 100, 117 e 139 ms ficou sem contato. A passagem até 140 ms ficou de 1,383 a 6,816 px mais curta. A análise do retorno não detectou um segundo toque a 30, 60 ou 144 Hz.
- Em 32 golpes, o ponto de referência da ponta ficou na célula vizinha enquanto a aresta do aço cruzava a célula congelada. A marca segue a aresta real no interior da célula, registrada no recibo ao lado da referência da ponta. O ensaio nativo usou Godot headless. A prancha foi composta em CPU a 2×.

## Integração e reprodução

`northwest_large_right01.gd.txt` trata exclusivamente a célula inferior direita da superfície de cobre 2×2 assinada. O apoio local pertence ao retângulo (44,87,16,4,2). A diferença y−x fica em [41,44] para a faixa +3,25 e em [31,34] para +10,5. Na primeira, a rearticulação desloca a mão 8 px para a direita, gira o aço −6° e eleva de 1 a 4 px conforme a altura local. Na segunda, desloca 1 px à direita e eleva de 1 a 3 px. A seleção lógica é anterior ao teste da arte e a correção só entra quando a testemunha anterior falta dentro da célula congelada. W03 e os dois pilotos anteriores continuam com precedência.

A função `share_sleeve` em `run_nw_large_right01.py` expõe a validação de contato e o registro de mangas do piloto −10,5 para um segundo atlas, preservando o comportamento padrão e reaproveitando os recortes coincidentes. Os novos recortes têm 78×70 px, em texturas de 780×140 e 780×210 px, com pinos no `atlas01.json`.

Na raiz do projeto, aponte `$godot` para o executável console e use uma pasta de ensaio nova. O arquivador compara com o ZIP assinado de `large_extreme01`.

```powershell
$work = "docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01"
$private = "D:/Lunavale_QA/nw_large_right_replay"
python -B "$work/build_nw_right_arms01.py"
python -B "$work/audit_nw_large_right01.py" test-results/nw_large_right_cpu01.json
python -B "$work/run_nw_large_right01.py" --godot $godot --archive-project test-results/mining_seed_sweep_private03 --output $private
python -B "$work/archive_nw_large_right01.py" $private test-results/nw_large_right_cpu01.json $work
```

`native_nw_large_right01.zip` reúne as fontes materializadas, os pinos, os relatórios e as rotas. O jogo normal continua com o pacote publicado.
