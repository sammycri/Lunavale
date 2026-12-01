# Impacto noroeste entre os apoios originais

A 144 Hz, os passos curtos expuseram oito posições com vão, cada uma repetida nos quatro níveis. As sementes 82424 e 84418 expuseram outras 17 posições. O maior vão do recorte mede 3,61 px. A preparação da picareta permanece a mesma. As correções entram quando a célula 1×1 já foi admitida e a pose assinada ainda deixa o aço separado da pedra.

Cinco ajustes mantêm o corpo e alteram a ferramenta rígida por até 2 px ou 16°. Nos dois apoios centrais mais distantes a 144 Hz, o cobre e a pedra usam uma extensão de 2 px para cima e −3°. Os antebraços sobem junto com o cabo e o recorte volta à sola original. A arte acrescenta um quadro de impacto e cinco estados de recolhimento, usando o mesmo registro de linhas que reproduziu, pixel por pixel, seis referências dos atlas anteriores. O ferro mais próximo nas duas sementes usa uma extensão para a direita de 1 px e +2°, com a arte existente.

| Amostragem | Vãos corrigidos |
| --- | ---: |
| 144 Hz, semente 81427 | 32 |
| 60 Hz, semente 82424 | 36 |
| 60 Hz, semente 84418 | 32 |

Os 100 impactos corrigidos passam a tocar pela aresta dentro da célula congelada em profundidade −10. A bancada repetiu a seleção, os pés e a primeira colisão de todas as rotas. Os 4.988 acertos anteriores a 30, 60 e 144 Hz e nas duas sementes mantiveram o mesmo ponto de contato. Os 16 controles W03 de cobre 2×2 mantiveram os alcances e as marcas assinadas. A prova cancela os golpes depois de medir a pose e antes do dano.

A preparação e o quadro final são iguais aos originais. O K2 mantém o contato até 179 ms. O K3 começa em 180 ms na mesma posição da cabeça e perde toda a extensão até 246 ms. A verificação do retorno encontrou no máximo 1,966 px de erro na pega e pelo menos dois pixels de madeira sob cada palma. Nenhuma amostra a 30, 60 ou 144 Hz separou e voltou a tocar durante a recolha. [Prancha em escala 2×](noroeste_144hz_2x.png)

O primeiro teste da cópia recusou os atlas porque a rotina normal de fontes admite apenas caminhos sob assets. O executor privado usa os arquivos de evidência com verificação independente de bytes, pixels e dimensões. A futura integração deve colocar os dois PNGs no diretório de arte e usar a leitura normal do catálogo. O lote não abriu janela ou alterou o seletor, o jogo normal ou o ponteiro de publicação.

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02'
python -B "$work/build_rate_sleeve01.py"
python -B "$work/audit_nw_rates02.py" --output test-results/nw_rates_cpu_novo.json --search
python -B "$work/run_nw_rates02.py" --godot $godot --output test-results/nw_rates_privado_novo
python -B "$work/archive_nw_rates02.py" test-results/nw_rates_privado_novo test-results/nw_rates_cpu_novo.json test-results/nw_rates_laudo_novo
~~~

[Módulo](northwest_rates02.gd.txt) · [Registro dos atlas](atlas01.json) · [Recibo](receipt01.json) · [Relatórios e fonte materializada](native_nw_rates02.zip)

