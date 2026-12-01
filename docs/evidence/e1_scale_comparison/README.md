# BL-013 — comparação isolada de densidade e câmera

Experimento separado do piloto BL-010 e da campanha. Fontes, manifest e cena010 não são alterados. Nenhuma geração de arte, exportação ou operação de save.

As quatro variantes usam a mesma composição, pose fixa do herói e Camera2D real, em viewport960×540: densidade47/56 e1:1, cada uma com posição de câmera fracionária ou arredondada ao inteiro. A segunda densidade transforma o mundo inteiro por56/47, levando o corpo47→56, props ao tamanho nativo e contatos à mesma proporção. Não há escala específica por objeto. O HUD permanece em CanvasLayer independente, incluindo as reservas mobile do estudo.

Cada sequência contém96 quadros a30fps: breve repouso, deslocamento24×12 pixels lógicos e breve repouso. O enquadramento usa o mesmo centro de composição canônico(520,275), transformado pela escala;1:1 mostra menos mundo na mesma tela. Sem smoothing, zoom ou animação do personagem para isolar a amostragem. Isto não valida o controlador/câmera da campanha, toque ou aparelhos reais.

`render_scale_comparison.gd` grava PNGs originais e `capture.json` com transformação, câmera, regiões medidas, geometria e hashes. `analyze_sampling.py` somente lê PNGs e grava JSON; não modifica imagens. Compara regiões opacas internas de casa, oficina e arco contra quadro0, buscando a melhor translação inteira±1px e descartando3px das bordas. Mudança após esse alinhamento indica alteração de amostragem, sem contar o simples deslocamento inteiro. A métrica não é uma avaliação perceptiva completa e não inclui alpha, oclusão, animação ou smoothing.

Os MP4 servem para inspeção temporal; as métricas usam apenas PNGs originais. Quadros brutos permanecem localmente nos quatro subdiretórios, ignorados no Git para não acrescentar centenas de imagens. PNGs representativos, vídeos e JSON ficam no pacote.

## Resultados de20/10/2026

384 quadros GPU, quatro variantes sem erro,96 quadros/3,2s por variante. Godot4.7.2 Compatibility/OpenGL, NVIDIA RTX3060Ti; snapping global de vértices/transforms desativado e smoothing desligado. A posição inteira é aplicada explicitamente à Camera2D da variante. As três regiões de fonte medidas têm alpha255 em todos os pixels.

Percentual médio de pixels RGB diferentes durante o pan, após melhor registro inteiro contra o quadro0:

| Densidade / câmera | Casa | Oficina | Arco |
|---|---:|---:|---:|
|47/56 / fracionária|20,592%|23,730%|31,981%|
|47/56 / inteira|0%|0%|0%|
|1:1 / fracionária|0%|0%|0%|
|1:1 / inteira|0%|0%|0%|

O primeiro caso chega a30,837%,36,011% e48,387% em quadros individuais. Isso mede **mudança temporal de amostragem**, não porcentagem de arte perdida nem de pixels errados. Com47/56, um texel ocupa menos de um pixel lógico e a fase fracionária da câmera altera quais texels aparecem. Arredondar a câmera elimina essa alternância nas regiões estáticas medidas, mas não recupera os detalhes espaciais descartados pela redução.

Inspeção1×:1:1 mantém melhor a leitura dos pequenos detalhes das fachadas e do rosto do herói. Também aumenta tudo em19,15% na mesma viewport: com a composição canônica inalterada, parte do poço entra na reserva esquerda e a copa superior fica sob o HUD. Não foi feita reacomodação para esconder esse custo. A densidade1:1 é um candidato favorável para preservar o raster nativo, mas precisa de enquadramento/layout e geometria recalibrados juntos;47/56 com câmera inteira já corrige a oscilação estática desta prova.

O0% de1:1/fracionária significa estabilidade interna dessas regiões após registro independente. Não certifica alinhamento relativo entre objetos, deslocamento do ator, diagonais, input, animação, oclusão, jitter de smoothing ou apresentação em aparelho. A decisão do perfil de produção e o fechamento BL-013 pertencem à integração/revisão desses casos. BL-012 não é liberado por este experimento isolado.

## Decisão da coordenação após esta prova

Para a integração BL-013, manter escala global47/56 e composição atual, com origem de câmera em coordenadas inteiras e quantização raster consistente. Isso preserva a leitura já aceita em960×540 e evita reacomodar o mapa para o corpo56. Não significa que cada pixel nativo sobreviva à redução, nem autoriza escalas individuais ou por quadro.

A integração também prevê escala inteira da janela sobre viewport960×540, com barras explícitas, para evitar fase física alternada em fatores como1,5×. Essa medida, a câmera manual, a separação de ações do HUD e o teste final com ator móvel pertencem ao trabalho do coordenador. **Não foram demonstrados pelas quatro sequências deste pacote**, que mantêm a pose fixa e apenas movem a Camera2D. O aceite final BL-013 depende dessas provas adicionais.

Arquivos de inspeção:

- `fractional_scale_fractional_camera_1x.png` / `.mp4`
- `fractional_scale_integer_camera_1x.png` / `.mp4`
- `native_scale_fractional_camera_1x.png` / `.mp4`
- `native_scale_integer_camera_1x.png` / `.mp4`
- `capture.json`: câmeras, geometria e regiões de cada quadro.
- `sampling_metrics.json`: medições completas; `analyze_sampling.py`: cálculo reproduzível somente leitura.

Preservação conferida antes/depois: manifest010 SHA-256 `330b047c184e7cc860375ac6aee750aed952c2cba9cbea4ff5a0d4b938bc813f`; cena010 `c7f761af52e82d21a777c509a4bbe4523f5b9ca3954b3b357b71e5abdb2cdebb`. Nenhum arquivo do piloto010 foi modificado nesta comparação.
