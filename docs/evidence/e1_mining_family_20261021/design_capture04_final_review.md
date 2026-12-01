# Parecer artístico final das recapturas 04 — SE/SW

**Aceito no escopo artístico das duas vistas corrigidas (`accepted: true`).** Foram inspecionadas integralmente as 56 pranchas válidas de SE/SW, com quatro tiers, 30/60/144 Hz, vazio/minério e dois ciclos por caso. Os 1.456 estados RGBA distintos representam os 5.504 PNGs originais dos 48 casos. Os 576 pares adjacentes de fronteira foram associados aos índices, tempos, poses e recortes do manifesto. A captura interrompida anterior não participa deste parecer.

A cabeça metálica já alcança a coroa do minério no primeiro quadro da chave 2 em ambas as vistas. O espaço no ar de cerca de seis pixels observado na montagem 03 não persiste; o acerto não espera a chave 3. A nova chave 3 mantém a ferramenta na região do golpe enquanto cabeça e tronco assentam sobre o apoio. A atuação segue impacto → assentamento, sem transformar o contato em uma retirada alta.

Nas emendas K1→2→3, os braços continuam conectados e as mãos acompanham a peça rígida. O cabeçote permanece fora do rosto. Em SW, a mão distante segue compacta e parcialmente encoberta pela bota elevada, mas o cuff e a pele visível sustentam a leitura de pega; este parecer não certifica uma palma inteira escondida. Não observei amputação, peça flutuante, troca de volume ou corte no ombro/pescoço/cintura nas sequências vistas. Os quatro materiais conservam a leitura do mesmo gesto e alcance.

A chave 4 desfaz o esforço antes do idle. O fim não retorna à pose alta por wrap, não mantém a pose de contato como repouso e não antecipa uma nova carga sem o segundo ciclo. Os casos vazios mostram o mesmo gesto livre. As posições dos pés e da câmera ficam constantes durante cada caso; as imagens não mostram teleporte global nem aproximação ao alvo criada para fazer a ferramenta acertar.

O contato nominal continua aos 190 ms. As capturas são amostras discretas e não devem ser retimadas para fazer esse número coincidir com um quadro:

| Taxa | Primeiro quadro de contato, tempo local da ação | Primeiro assentamento |
| --- | --- | --- |
| 30 Hz | 200 ms | 233,333 ms |
| 60 Hz | 200 ms | 233,333 ms |
| 144 Hz | 194,444 ms | 236,111 ms |

As imagens nesses primeiros quadros de contato já apresentam a ferramenta junto à pedra. O resultado visual não depende apenas do texto de impacto. Os dados registram dois tokens por caso, dois acertos nos casos com minério e zero nos vazios, coerentes com os dois ciclos; o oráculo independente permanece responsabilidade do QA.

O JSON de escopo e hashes está em `design_capture04_final_review.json`, SHA-256 `90ed2e7e54be75d9bc2997a92a9c4aecf6431f617312ca73b3a912563e0cbf22`. O manifesto lido é `capture_review04_diagonals/manifest.json`, SHA-256 `ccc7778ea3d5d217978847c47027c89d36425ad1704d7b8938319022c003586d`, com fonte exclusiva `capture04_diagonals_retry01/timeline.json`, SHA-256 `f6e6465d979b6155ac10191a06ace18859bbb194554751dd14db8e3b467fc633`. Perfil observado: `profile_pending04.json`, SHA-256 `f4c43043b473227fa3836b96bb88d5ef1d10e819b7298b4654bac6baeae15978`.

Foram recomputados os hashes do manifesto/timeline/perfil, das fontes congeladas, dos 56 PNGs de pranchas e dos 1.456 recortes RGBA nas pranchas. A lista completa de PNGs originais permanece no manifesto; sua auditoria integral de bytes é feita separadamente pelo QA. Nenhuma fonte, pose, metadata ou código do motor foi alterado durante esta leitura.

Limites: este parecer resulta da leitura integral da sequência de imagens e seus tempos, sem assistir a playback ou jogar em tempo real. Cobre o cenário/alvo controlado capturado, não toda silhueta de recurso ou terreno. Não estende seu aceite à oclusão da ferramenta em N nem substitui a revisão das seis vistas transportadas. A decisão de publicação da família completa depende também do QA final e da consolidação da coordenação.
