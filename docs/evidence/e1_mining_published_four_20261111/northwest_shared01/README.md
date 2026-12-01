# BL-011.05 — noroeste com cobre comum 1×1 e 2×2

Bancada privada em Godot 4.7.2, a 60 Hz, com o Main publicado fixado em 74167b3a e a pose noroeste publicada da picareta starter. A bancada carrega o mesmo cobre 1×1 e 2×2 já medido nas bancadas leste e oeste e usa o seletor de células da cabeça da picareta restrito à revisão. O movimento e os golpes usam eventos de entrada. Os laudos conferem que o Main, o projeto e os PNGs têm os mesmos hashes antes e depois. A publicação e os outros materiais/direções ficam fora do escopo medido. [Referência histórica noroeste](../README.md)

| Verificação | Resultado |
| --- | --- |
| Três gestos de controle por reserva | 6 gestos, com 4 golpes válidos de 1 dano, 4 de energia e 1 marca cada. Os dois golpes a duas células foram vazios e gratuitos. |
| Controle histórico 2×2 com os mesmos pés e célula | O primeiro golpe passou de um vão de 1,414 px para contato fechado. O controle no limite da colisão também fechou. |
| Seis aproximações contínuas até a colisão da pedra | 203 posições. Em 15, o aço já toca o minério enquanto a seleção ainda indica a célula vizinha. Uma posição tem seleção admitida e vão de 2 px. |
| Contraprova com Espaço em seis posições críticas | Os quatro toques precoces selecionados permaneceram sem dano, custo ou marca. Um controle 1×1 fechou e marcou. Um golpe 2×2 causou dano e consumiu energia com vão de 2 px e sem marca. |

O defeito confirmado ocorre na aproximação 2×2 com deslocamento −5 px, passo 25, pés (x 1004,361, y 433,908) e célula selecionada (30, 12). O aço mantém 50 pixels visíveis, sem cobertura pelo minério. As máscaras antes e depois da ordenação medem o mesmo vão de 2 px. O resultado nativo foi HP 2 → 1, custo 4, nenhuma marca e estado de apresentação recusada. O contraste entre os contatos antecipados e esse golpe indica que os limites de seleção da célula e do contato visível ainda divergem nessa diagonal. A comparação deve orientar uma revisão localizada da pose ou da admissão antes de expandir a matriz para cobre, ferro e lunar. [Laudo das aproximações](native_northwest_shared01.json) · [Contraprova dos golpes](native_northwest_critical01.json)

## Repetição

Na pasta original, com as texturas da bancada já importadas, a primeira preparação regenera os dois modelos assinados em texto. A cópia em tests ativa somente a bancada privada. A segunda preparação lê a varredura arquivada, fixa os seis pontos e gera o teste de golpes reais. Use pastas de saída novas.

~~~powershell
$work = 'docs/evidence/e1_mining_published_four_20261111/northwest_shared01'
python -B "$work/prepare_northwest_shared01.py"
Copy-Item "$work/review_main_mining_northwest_shared01.gd.txt" tests/review_main_mining_northwest_shared01.gd
Copy-Item "$work/test_mining_northwest_shared01.gd.txt" tests/test_mining_northwest_shared01.gd
python -B "$work/run_northwest_shared01.py" --godot $godot --output test-results/e1_northwest_shared02

python -B "$work/prepare_northwest_critical01.py"
Copy-Item "$work/test_mining_northwest_shared_critical01.gd.txt" tests/test_mining_northwest_shared_critical01.gd
$env:LUNAVALE_MINING_REVIEW_VIEW = 'up_left'
$env:LUNAVALE_MINING_REVIEW_NW_SCOPE = 'sweep'
foreach ($size in @('1x1','2x2')) {
    $env:LUNAVALE_MINING_REVIEW_FOOTPRINT = $size
    python -B tools/run_scoped_candidate.py --godot $godot --script res://tests/test_mining_northwest_shared_critical01.gd --output "res://test-results/e1_northwest_critical02/$size" --mode headless --timeout 120 -- --only-60
}
~~~

Os dois arquivos ZIP preservam laudos nativos e registros de execução. As varreduras e controles tiveram 2.632 verificações técnicas aprovadas. A contraprova teve 1.318. A incompatibilidade visual segue aberta. [Nativos da matriz](native_northwest_shared01.zip) · [Nativos da contraprova](native_northwest_critical01.zip)
