# Dois encontros novos no Abismo das Memórias

O **Furaquartzo** aparece a partir do piso 3 nas Falhas de Cobre e na Câmara das Raízes, quando existe uma criatura mineral no piso. As patas se firmam durante a preparação e a estocada, mantendo a direção mesmo ao receber um golpe. O cone âmbar fixa a direção antes do golpe e termina nas paredes. Sair pela lateral abre espaço para aproveitar a recuperação. [Aviso](quartz_borer_aviso.png) · [Estocada](quartz_borer_golpe.png) · [Recuperação](quartz_borer_recuperacao.png) · [Derrota](quartz_borer_derrota.png)

A **Mariposa de Esporos** aparece a partir do piso 5 nas Cisternas Silenciosas e na Câmara das Raízes, quando existe uma criatura alada no piso. Ela recolhe as asas antes de soltar um anel esverdeado. O centro livre permite se aproximar, enquanto se afastar além da borda é a outra saída. O contorno e o dano usam a mesma área registrada no preparo. [Aviso](spore_moth_aviso.png) · [Pulso](spore_moth_golpe.png) · [Recuperação](spore_moth_recuperacao.png) · [Derrota](spore_moth_derrota.png)

Os atlas originais usam doze quadros por espécie, com marcha ou voo, preparo em duas poses, golpe e seguimento, recuperação, reação a dano e três poses de derrota. O chão do Abismo é a referência para os pés ou a sombra. [Fonte de arte](../../../assets/art/e7_abyss_foes/draw_poses.py) · [Seguimento do Furaquartzo](quartz_borer_seguimento.png) · [Seguimento da Mariposa](spore_moth_seguimento.png)

## Progressão e compatibilidade

A espécie é escolhida a partir dos IDs do elenco completo de cada piso. O piso, a semente, o HP inicial, os IDs de abate e os recibos de recompensa continuam com o gerador V3 e o Save5 atuais. Reabrir após um abate conserva a escolha dos sobreviventes. A Aurora narrativa e os dois primeiros pisos do Abismo conservam o elenco existente. [Perfis de ataque](../../../scripts/aurora_foe_attack.gd) · [Integração](../../../scripts/vertical_slice_main.gd)

A referência de ação foi a clareza de combate de jogos como Hades. Em Lunavale, a preparação fixa a área antes do contato e a recuperação abre uma resposta diferente para cada criatura. [Notas de clareza de combate da Supergiant Games](https://www.supergiantgames.com/blog/hades-the-nighty-night-update-patch-notes/)

## Verificações

- **Combate e Save5.** 223 verificações passaram a 30, 60 e 144 Hz e no carregamento da campanha. A prova cobriu alcance, esquiva lateral, centro seguro, paredes, dano único, fases de animação, textura carregada, retomada e um único saque persistente. [Roteiro](../../../tests/test_e7_abyss_species.gd)
- **Expedição.** O percurso automatizado emitiu 8.704 eventos de entrada e atravessou os quatro pisos iniciais e os três biomas. Conferiu mapa, saque físico, o guardião e renovação explícita da expedição. O teste Save5 do Abismo passou 48 verificações. [Percurso](../../../tests/test_e3_exteriors.gd) · [Save5](../../../tests/test_abyss_save5_flow.gd)
- **Aurora.** Os seis padrões dos três guardiões passaram no percurso com 6.780 eventos de entrada. [Roteiro](../../../tests/test_e3_exteriors.gd)
- **Renderização.** A bancada abriu o cliente fonte em desktop privado no Windows com OpenGL Compatibility e RTX 3060 Ti. As capturas mostram o ambiente do piso 5 a 960×540 com os estados do controlador de produção. A bancada posicionou o personagem para observar cada área de ataque. O teste de variedade com jogador continua no roteiro do Abismo na E7. [Cartão de observação](../../21_backlog_producao.md#bl-03401-observar-variedade-e-escolhas-no-abismo)
- **Recursos.** Ambos os atlas passaram pela importação e pela verificação do inventário usado na exportação. Cada um tem doze quadros distintos e completos. [Inventário](../../../addons/lunavale_export/release_inventory.gd)
