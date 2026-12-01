# QA corporal independente — sudoeste retido

SW2/SW3 ficam **retidos antes do rig** pelo defeito QA-SW-BODY-01. Li fonte03, contato e assentamento em1×/6×. Cabeça/face, torso frontal e palmas estão ligados, mas uma haste teal/marrom posterior permanece rígida à direita enquanto a massa do tronco abaixa e vai à esquerda. A reentrância transparente faz esse pedaço parecer gancho/cauda ou costas antigas recortadas, ligado somente abaixo.

O núcleo está em x40..44/y39..43; o autor preservou o ROI x40..45/y39..47 como `fixed_satchel` em `prepare_bodies.py`. O material é ambíguo — possível bolsa/roupa posterior — e não deve ser chamado de ombro anatômico com certeza. É necessário articular sua ligação ao torso inclinado, sem apagar costas inteiras ou esconder o defeito atrás da ferramenta.

Os patches passam na auditoria técnica:983/1010alterações RGBA exatas,414pixels de cabeça por pose preservados nas translações,12pixels de apoio literais e palmas de pele real. Há26/21registros de sobreposição sobre a bota superior. Isso preserva a origem e o apoio, mas não torna a haste visualmente aceitável.

Preservar candidatos atuais, cabeça, palmas e apoio; apresentar reparo em sibling com comparação nativa e6× antes de qualquer rig. Fontes, hashes e limites em `qa_sw_body02_retained.json`. Nenhum motor executado; nenhuma arte/runtime alterados.
