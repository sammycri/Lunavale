# Cobre 2×2 ao sul na borda de alcance

Quatro extensões de impacto fecham as 32 marcas restantes da faixa +10,5, passos 11 a 14. O teste nativo caminhou até as mesmas posturas nos quatro níveis nas sementes 82424 e 84418. Cada uma manteve a célula já selecionada, (24, 15) e (5, 8), respectivamente. As 128 amostras que já tinham marca ficaram idênticas ao piloto anterior.

| Passo | Vão anterior | Deslocamento no impacto |
| --- | ---: | ---: |
| 11 | 13,416 px | (7, 12) px |
| 12 | 11,662 px | (7, 10) px |
| 13 | 10,817 px | (7, 9) px |
| 14 | 9,220 px | (7, 7) px |

A previsão anterior de contato com (6, 6) no passo 14 usava a pose resolvida em (0, 0), somada aos pés arredondados. O Godot arredonda cada origem separadamente após acrescentar seus deslocamentos de registro. Na semente 82424, a origem real do equipamento com (6, 6) é (764, 476), e a previsão anterior usava (765, 477). Com o corpo e as palmas nas suas origens próprias, o pixel previsto em (775, 495) deixa de ser visível na composição real. O raster corrigido reproduz a contagem de aço e a distância nos 32 casos nativos. [Diagnóstico por postura](scan_deep_south01.json)

O atlas de 12 recortes inclina o torso, redesenha as mangas no impacto e restitui a pega em duas posições de recolhimento. A picareta continua rígida, com o mesmo material, escala, fonte e ângulo, enquanto o equipamento e as duas palmas mudam de posição juntos. As bordas externas das botas preservam os pixels originais e os pés ficam no mesmo ponto no mundo. Os recortes finais registram 56 px de aço visível e de 8 a 12 px de união por palma nos casos medidos. [Prancha 1× e 2×](sul_pose_1x_2x.png) · [Atlas e assinaturas](art_receipt01.json)

O seletor mantém o golpe anterior quando ele já encontra uma marca. Cada pose adicional só entra para cobre 2×2 assinado, no canto superior esquerdo admitido, e quando a aresta do aço produz marca dentro dessa célula. A preparação fica literal até 190 ms. Os 32 golpes completos por teclado confirmaram 384 amostras de preparação sem sobreposição, marca ou dano. Houve um único callback, débito de 4 de energia, HP e recompensa esperados, duas posições de recolhimento e retorno ao repouso. [Recibo nativo](native_receipt01.json) · [Relatórios e logs](native_south_large_deep01.zip)

## Reprodução

Use `stage_south_large_deep01.py <projeto>` a partir do checkout original e do piloto `test-results/mining_seed_sweep_combined08_a`. A montagem verificou 176 pinos do piloto. Em cópia privada, `prepare_paid01.py <projeto>` gera a bancada por teclado. Execute `test_mining_south_large_k2_only01.gd` com `--sweep-large` e `test_south_large_deep_paid01.gd` com `--south-deep-paid`. Ambos aceitam `LUNAVALE_SWEEP_SEED` e usam o executor sem janela. [Patch](south_large_deep_patch01.diff) · [Pinos](source_pins01.json)

O carregamento privado valida os bytes e pixels do atlas uma vez na montagem. A integração pode passar pelo resolvedor normal de texturas com os mesmos hashes. O teste foi executado em D: sem janela, com a publicação do jogo preservada.
