# Adendo: observação das peças visuais

21/10/2026 — complemento ao `visual_construction.md`, preservado como registro da primeira inspeção. O bloqueio XNB foi resolvido posteriormente pela coordenação com `xnb@1.3.0` isolado. Examinei somente os três PNGs abaixo por `view_image` em resolução original, além dos recibos e das strings do `Maps_Mine.tbin`. **Não examinei Town ou Mine renderizados como mapas.** Nenhum jogo/save, Godot, teste, geração ou pintura foi executado nesta frente.

Fontes privadas em `.local-checkpoints/stardew-reference/visual-pass/decoded/`, ignoradas pelo Git; recibos `decode_receipt.json` e `mine_decode_receipt.json` registram os XNB originais inalterados. SHA256 dos PNGs conferidos:

| PNG observado | Canvas | SHA256 |
| --- | --- | --- |
| `Maps_spring_outdoorsTileSheet.png` | 400×1264 | `80b22e627dd2fc1928e405785f30ceb75865fb1c97bb67a6e90f217c7419b836` |
| `Buildings_Coop.png` | 96×128 | `b8ac335cfbd5171648ce169256e937fb2a52f5c4a26f21737ff99d4fbec5d4c5` |
| `Mines_mine.png` | 256×288 | `235b9a2f0f6f232b796d2a422bcc8af4aeb8649104f95aab1bc42663ea123361` |

**Observado.** O atlas externo reúne chão, bordas, curvas, transições, cercas, escadas e volumes maiores. Há peças distintas para miolo e terminação: a construção modular não depende de espalhar objetos completos sobre um piso indiferenciado. Árvores separam visualmente copa ampla e tronco estreito. Bocas de passagem recebem moldura rochosa e negativo central; sua legibilidade não decorre apenas de um ícone de interação.

No galinheiro, planos de telhado, beiral escuro, fachada e lateral têm desenho próprio. A porta pertence à fachada e o apoio é inferior; o volume do telhado não descreve uma área sólida de chão. O canvas equivale aritmeticamente a 6×8 módulos de16px, **não prova footprint6×8**. Ranhuras, contornos e grupos de luz mantêm densidade compatível entre planos sem transformar cada superfície em ruído.

O tileset da mina possui piso relativamente contínuo, bordas rochosas com alturas e encontros, madeira estrutural, portas/elevador, escadas e pequenos sinais luminosos. A massa rochosa é construída por planos e encontros; as peças funcionais recebem contrastes localizados. O atlas sozinho não informa onde cada componente foi colocado nem a distribuição procedural de minérios.

**Metadado inequívoco.** `Maps_Mine.tbin` contém `Mines\mine` nos bytes224..233, precedido pelo comprimento10 em220..223. O arquivo correspondente é `Content/Maps/Mines/mine.xnb`, verificado e decodificado pela coordenação. `Back`, `Buildings`, `Front` e `Paths` são nomes presentes; não atribuo colisão automática a cada nome/peça.

**Aplicação própria, inferida.** Manter tile32 e escala47/56 de Lunavale. Projetar primeiro um vocabulário próprio de pisos/terminações/planos e sua câmera comum; só depois compor os cenários. Validar a1× com herói47, mineral1×1, grande2×2 e entradas reconhecíveis: chão sustenta a leitura, materiais têm massas próprias, telhado/copa ocultam com bases e vãos explicitamente autorados. A ocupação mineral inteira aprovada é regra de gameplay; não se deduz do alpha nem se transfere para pilares, troncos ou telhados. Cor, motivos, silhuetas e pixels de Stardew permanecem exclusivamente referência privada de construção; nenhuma imagem foi incorporada à arte de Lunavale. Este adendo não aprova nossa mina atual nem suas colisões/composição.
