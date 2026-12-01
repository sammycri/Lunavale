# Impacto nordeste em cobre 2×2

O arquivo contínuo W03 contabiliza sete vãos no 2×2 somando as vistas. Seu ensaio focal nordeste registrou 135 posições, 52 gestos livres e 83 golpes admitidos. O único vão nativo do focal está na faixa −7, passo 44, célula (17, 3). Repetir a transação ali reduziu a reserva de 2 para 1 HP, gastou 4 de energia em um callback e deixou a marca sem posição. [Laudo contínuo](../../continuous01/README.md)

A reprodução CPU conferiu a silhueta assinada, a profundidade, o aço visível e as coordenadas do contato dos 83 golpes. Em seguida, substituiu a silhueta de controle pela do cobre autoral, com o mesmo recorte de mundo e os mesmos pés. A projeção do cobre autoral em (17, 3) ainda aguarda repetição por teclado. [Código de reprodução](audit_ne_k2.py) · [Leituras por posição e nível](replay03.json)

| Célula escolhida | Profundidade no K2 | Controle | Cobre autoral projetado |
|---|---:|---|---|
| (17, 3) | +10 | 56 contatos dentro da célula, 1 vão | 51 contatos dentro da célula, 6 vãos |
| (17, 4) | −10 | 17 contatos dentro da célula | 17 contatos dentro da célula |
| (17, 4) | +10 | 5 contatos dentro da célula, 4 em célula vizinha | 5 contatos dentro da célula, 4 em célula vizinha |

Nos seis vãos da arte autoral, o K2 está a +10, com os 38 pixels de aço desenhados à frente e zero oclusão. O caso nativo mais distante exibe aço em (560, 95), com a rocha de controle mais próxima em (559, 98). A borda autoral mais próxima fica em (564, 102). A troca forçada para −10 no mesmo K2 perdeu entre 1 e 12 pixels nos passos 40 a 42 com a arte de controle. Nos cinco passos −7 em que a arte autoral deixou um vão, forçar o aço para trás manteve o vão e também não ocultou pixels. Aos 100, 117 e 133 ms, a preparação nativa dos seis casos não apresenta sobreposição. O ordenamento já reserva o aço em primeiro plano para o K2 quando a reserva está viva e o ponto de ordenação da rocha fica adiante dos pés.

| Faixa | Passo | Vão controle | Vão autoral | Menor deslocamento inteiro do aço que dá contato na célula |
|---:|---:|---:|---:|---:|
| 0 | 44 | 0 | 2 px | (0, +2) |
| −7 | 40 | 0 | 1 px | (0, +1) |
| −7 | 41 | 0 | 3 px | (0, +3) |
| −7 | 42 | 0 | 4 px | (0, +4) |
| −7 | 43 | 0 | 5 px | (+3, +4) |
| −7 | 44 | 2 px | 6,71 px | (+3, +6) |

Os quatro níveis repetem esses valores no CPU. Os deslocamentos da última coluna movem apenas a projeção do aço no ensaio. O ponto de contato entra em (17, 3), mas a referência de prioridade do efeito fica em (17, 2). Se a própria referência também tiver de entrar em (17, 3) por translação rígida, o mínimo sobe para 7 a 13 px nesses seis casos. A referência já fica fora da célula nos cinco contatos de controle que passam nessas posições. Exigir essa referência dentro da célula introduziria uma condição nova em 18 dos 57 golpes admitidos em (17, 3).

O próximo ensaio de gesto pode manter a transição de profundidade e a célula inteira congelada. No recorte mais distante, vale autorar a descida do gume com antebraço e pegada juntos, marcar o pixel físico dentro da célula e confrontar o passo 44 com os controles dos passos 40 a 43. A preparação e o recolhimento do gesto novo, bem como os quatro pontos já marcados na célula vizinha, ficam para validação. Nenhuma mudança foi feita no jogo instalado.

## Reprodução offline

Na pasta principal, com Pillow disponível, escolha um arquivo de saída novo.

~~~powershell
python -B docs/evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/audit_ne_k2.py --out test-results/e1_ne_continuous02_replay.json
~~~
