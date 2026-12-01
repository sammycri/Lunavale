# Três criaturas da Mina da Aurora em movimento

As sequências foram capturadas na cena de distribuição da Godot 4.7.2 a 960 × 540 em uma tela privada. A bancada encontrou cada criatura no elenco gerado do piso, colocou a personagem ao alcance e deixou o controlador de ataque avançar a 60 Hz. Os GIFs mostram um quadro a cada quatro passos, em um recorte fixo de 282 × 212 ampliado em pixels inteiros. As imagens de sala preservam o enquadramento completo.

| Encontro | O que se vê | Captura |
| --- | --- | --- |
| Escavador de Veios, piso 2 | O focinho baixa e as patas afastam o cascalho. O rastro âmbar se forma antes da investida. O bicho atravessa o trecho marcado, sai da terra e recompõe o apoio. | [33 quadros do ataque](seam_digger.gif) · [Sala](seam_digger-sala.png) |
| Cospe-estilhaços, piso 5 | As nadadeiras de vidro formam a silhueta de perfil. A bolsa sob a boca incha, o tiro segue a direção indicada no corredor e a bolsa esvazia. | [31 quadros do ataque](shard_spitter.gif) · [Sala](shard_spitter-sala.png) |
| Sentinela de Ardósia, piso 9 | A placa de borda metálica acompanha a frente. O núcleo avermelhado fica exposto atrás. Depois da pancada, a chapa baixa enquanto a criatura recupera o equilíbrio. | [30 quadros do ataque](slate_warden.gif) · [Sala](slate_warden-sala.png) |

Cada criatura tem 16 poses por direção, com quatro apoios de marcha, respiração, preparação, golpe, seguimento, reação a dano, recuperação e queda em três poses. Os três atlas têm 128 recortes distintos cada. O mesmo rumo usado pela defesa da sentinela orienta a placa e determina a última vista da queda. [Fonte dos sprites](../../../assets/art/e7_aurora_foes/draw_poses.py) · [Seleção das poses](../../../scripts/aurora_foe_art.gd) · [Bancada de captura](capturar.gd) · [Provas de combate](../e7_aurora_variedade/README.md)

