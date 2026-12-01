# Picaretas melhoradas no nordeste em três frequências

A bancada reaproveita o controlador assinado da prova anterior, sem mudança na animação, na forma das picaretas ou na seleção por célula. As picaretas de cobre, ferro e lunar foram equipadas pelo método real de compra em uma história isolada. A amostra usa os mesmos minérios de cobre comum gerados, dois de 1×1 e as aproximações padrão, oeste e sul do 2×2.

Cada matriz combina balanço livre, primeiro golpe admitido e golpe após a primeira colisão a 30, 60 e 144 Hz. A caminhada até o ponto usa entrada a 60 Hz, e o relógio da ação varia. A prova complementar a 60 Hz posiciona o jogador no último ponto livre antes da entrada 1×1 e no primeiro ponto livre depois do deslizamento. Os resultados são pareados aos relatórios nativos do piloto inicial na mesma frequência. Os ensaios 2×2 a 60 Hz são comparados também com os recibos dos mesmos upgrades.

A comparação verifica a identidade do minério, os pés, o contorno, a célula, a geometria, a distância entre aço e minério e o ponto de impacto. O custo, a força, a mudança de HP e a coleta são conferidos separadamente. Os golpes admitidos esgotam o minério de HP 2 com a força 2, 3 ou 4, geram uma marca, custam 4 de energia e concedem um cobre e oito XP. O balanço livre tem as cinco poses e preserva HP, energia e inventário.

A bancada executou 153 ações, 34.914 verificações e 1.962 amostras pareadas de aproximação. Os 102 acertos tiveram contato de aço e uma marca. Os 51 balanços livres mantiveram custo zero, sem marca ou dano.

| Cobertura | Ações | Acertos | Balanços livres |
| --- | ---: | ---: | ---: |
| 1×1 a 30, 60 e 144 Hz | 54 | 36 | 18 |
| Limites do 1×1 a 60 Hz | 18 | 12 | 6 |
| 2×2 a 30, 60 e 144 Hz | 81 | 54 | 27 |

Nos seis balanços de limite do 1×1, o aço ficou a 1 px do minério. No 2×2, o golpe na colisão oeste preservou o plano frontal da cabeça em todos os materiais e frequências. Nenhum golpe admitido deixou vão, e nenhuma aproximação livre pareada mostrou contato antecipado.

O piloto permanece privado. A prova headless valida as fontes, os comandos e os efeitos nas posições medidas. A avaliação visual em janela, outros minérios e a publicação seguem pendentes. Nenhum arquivo de produção foi alterado.

## Reprodução

Na raiz original, execute `build_ne_tiers_clock01.py --materialize` na pasta pai. Rode `run_ne_tiers_clock01.py --godot <executável de console> --output test-results/<pasta nova> --size 1x1`, depois com `--size 2x2` em outra pasta. A opção `--size 1x1 --small-boundaries` reproduz os balanços de limite. `archive_ne_tiers_clock01.py` recebe primeiro o caminho de saída sem extensão e depois as três pastas de resultados. A comparação lê diretamente os arquivos assinados das provas [free04](../free04/native_ne_free04.zip) e [tiers01](../tiers01/native_ne_tiers01.zip). Os scripts materializados ficam em `tests/` e podem ser removidos após conferir o manifesto.

O [recibo](native_ne_tiers_clock01.json) e o [arquivo nativo](native_ne_tiers_clock01.zip) preservam os resultados, os relógios, as assinaturas e as posições.
