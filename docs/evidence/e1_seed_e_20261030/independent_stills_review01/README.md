# Revisão independente — semear leste: duas poses

Aceitas somente as duas poses-fonte (`pinch_at_pouch` e `open_release`). Isso libera a autoria do ciclo leste; não aprova ciclo, integração Main, transações de estoque, voo, família ou publicação.

A revisão leu a coorte de 28 pins do autor e os originais usados, os dois relatórios/processos nativos e a captura original 960×540. São 111 verificações técnicas, zero falhas, 52 pins de fonte/evidência. As poses conservam literalmente cabeça/rosto/cabelo, região central de gola/alça e pés do idle leste. As camadas de atlas são os arrays nativos literais. O grão na pinça é o grão próprio já aceito em S, sem grão pintado na pose aberta.

Na captura em escala real (altura47) e ampliação nearest3x, a mão recolhida fica na altura da bolsa; a pose aberta estende o antebraço a leste com punho conectado e palma lateral pequena. A mão distante permanece naturalmente ocluída. As variantes sem semente omitem o grão/guia e preservam o gesto livre. A linha fina da galeria é apenas guia de trajetória; não constitui VFX aprovado.

Os recortes `native_pose*_47_stock*.png` são recortes literais da captura e os `nearest4x` apenas ampliam seus pixels. `source_pose*_nearest8x.png` compõe literalmente as camadas nativas, sem edição de arte.

O primeiro teste local usou uma região larga demais para os pés e incluiu a guia diagonal exterior ao corpo, gerando um falso positivo. `attempt01_guide_mask_too_broad.json` preserva esse resultado. A máscara final delimita o apoio inferior (colunas0..37 do recorte de54); cabeça e apoio coincidem entre estoque1/0. Nenhuma fonte foi alterada e nenhum engine foi executado pelo revisor.

O próximo gate precisa validar as emendas idle→ação→idle, os intermediários, peso/tempo e soltura. A futura integração deve manter disponibilidade capturada, última semente com voo completo e ordem de revelação da muda já aprovadas em S04.
