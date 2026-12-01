# Rega E ciclo01 — retido na revisão óptica

**Não liberar Main starter. O ciclo precisa corrigir as emendas entre idle e ação.**

Defeito `WATER-E-CYCLE01-SEAM01`: em **K0→K1(20ms)** mudam de uma vez a massa/franja do cabelo, o desenho do rosto/olhos e os blocos de cor do casaco/peito. A aparência de ação permanece atéK10; **K10→K11(400ms)** faz a troca inversa. O braço pode dobrar para pegar/guardar a lata, mas a mudança simultânea da cabeça e da roupa parece substituição de desenho. Ela é visível na grade nativa1×, no crop2× e nos12quadros do GIF fonte. O recorte literal `native47_seams_K0_1_2_9_10_11_nearest4x.png` isola os pares sem reconstrução ou pintura.

O alvo correto de repouso está presente emK0/K11. Essa igualdade dos extremos não torna o caminho contínuo. A correção deve manter a identidade do idle E corrente durante o gesto, rebaseando cabeça/roupa e anatomia interior ou criando uma ponte corporal convincente. A coordenação autorizou reabrir os stills anteriores caso a preservação literal deles comprometa o ciclo; não os tratar como imutáveis artisticamente. Depois, revisar de novo a fonte completa e suas composições nativas antes do Main.

Há insumos bons a preservar: lata rígida própria, alça/bico legíveis, apoio de duas mãos nas fases necessárias e troca para uma mão no saque/recolhimento. Não vi mão extra ou arrasto dos pés. Inclinar/despejar/desinclinar é compreensível;K6/K7são as poses estáticas aprovadas e o filete ilustrativo está ligado ao bico, ausente nos preparos e no repouso. O defeito acima impede aceitar o conjunto mesmo com essas partes favoráveis.

Abri originais `cycle_starter_1x.png`, `cycle_actual47_crop2x.png` e o sheet fonte. Decodifiquei e li os12quadros GIF no strip nearest4×; li também a prancha de emendas47px. O GIF tem20/30/30/40/40/50/40/40/40/40/30/20ms=420ms; não contém água. A água separada da galeria só aparece emK6/K7(210–290ms). A leitura ordenada das poses/holds e a amostragem pura30/60/144não são filme Main nem garantia deFPS.

Headless672checks eGPU676,72poses numéricas por execução, sem falhas. Meu exame de integridade76checks/0,31pins, confirmou fontes estáveis e camadasK4/K6/K7literais. Essas provas não substituem o critério óptico que falhou.

Sem autorização de Main, efeito real de rega, solo/custo/save/input, tiers,56pxgráfico, oito vistas, publicação ou conclusão deE1. O revisor não abriu janela nem executouGodot, não editou arte/fontes/normais/backlog. Detalhes e pins em `review01.json` e `technical01.json`.
