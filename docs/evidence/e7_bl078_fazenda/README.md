# BL-078 · Casa do Recomeço, caixa de vendas e terra livre

O piloto trabalhado é o trecho da Fazenda do Recomeço entre a soleira da casa, a caixa de vendas e o campo ao sul da trilha. A fachada mantém a escala, o pivô e a porta existentes. A pintura do chão coloca pedras mais largas na soleira, pedras pequenas ao longo da passagem e um piso irregular na frente da caixa. Grupos de folhagem baixa marcam a beira do caminho. A placa aponta para “Casa e terra livre”. [Guia do piloto](../e7_comparativo_stardew/guia-melhorias-lunavale.md#bl-078--casa-caixa-de-vendas-e-terra-livre)

A campanha usa o terreno comum no antigo retângulo de cultivo. Os sulcos passam a aparecer ao preparar cada célula. O caminho visual mais curto termina antes da faixa de terra livre. As permissões continuam no mapa lógico e consideram pátio, caminhos, obstáculos, recursos e portais. A fatia histórica E2 usa sua textura e acesso originais. [Composição dos detalhes](../../../scripts/e3_farmstead.gd) · [Terreno e variante](../../../scripts/vertical_slice_terrain.gd) · [Regra de cultivo](../../../scripts/world_expansion.gd)

## Antes e depois

| Condição | Antes | Depois | Rota em vídeo |
| --- | --- | --- | --- |
| Seco, dia 1 | [Caixa e solo](seco-antes.png) | [Caixa e solo](seco-depois.png) | [Percurso seco](seco-rota.mp4) |
| Chuva, dia 4 | [Soleira](chuva-antes.png) | [Soleira](chuva-depois.png) | [Percurso sob chuva](chuva-rota.mp4) |

Nos vídeos, a versão anterior está à esquerda. A candidata está à direita. Os quadros foram capturados na cena de distribuição com resolução lógica de 960 × 540 e renderização Compatibility em um Xvfb privado. A taxa do vídeo é uma imagem a cada seis passos da simulação de 60 Hz. Câmera, horário, progresso e controles foram repetidos. [Célula cultivada longe do campo demarcado](terra-livre-depois.png)

## Aceite técnico

O ensaio saiu da casa, passou à frente da caixa e abriu a venda, cultivou as células `(23,18)` e `(13,19)`, seguiu pela margem do pomar e voltou para dentro pela porta. Verificou os quatro pés de maçã, a base sólida da caixa, o acesso livre, a proteção do pátio em `(25,14)`, a aplicação das ferramentas só nas duas células anunciadas, a umidade pela chuva e o progresso válido na travessia. Foram **33 verificações** na distribuição. A rota de cultivo e a decisão de célula têm cobertura complementar de BL-073. [Ensaio de trajeto](../../../tests/test_e7_farm_courtyard.gd) · [Ensaio de alvo e umidade](../../../tests/test_e7_farm_feedback.gd)

Os controles da rodada foram sintéticos, conduzidos pelo fluxo de eventos do Godot. O parecer artístico da E7 segue no cartão próprio. [Aceite artístico da fatia](../../21_backlog_producao.md#bl-02204-registrar-o-aceite-artístico-da-fatia)

