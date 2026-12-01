# Recolhimento nordeste após o impacto

O piloto anterior corrigiu seis contatos no cobre 2×2. O início do K3 voltava imediatamente ao giro de base, com uma diferença de 15,1° a 35,1° em relação ao K2 corrigido. Esta versão carrega a mesma extensão para o primeiro quadro do K3 e a reduz com uma curva suave entre 180 e 246 ms. A diferença angular exata na troca fica nos 7,125° dos quadros de base. A picareta mantém os mesmos sprites rígidos e o mesmo pivô em cada vista. O K2, a célula inteira e o relógio do golpe conservam o resultado anterior. [Comparação animada](nordeste_recolhimento_2x.gif) · [Quadro a 187 ms](nordeste_recolhimento_2x.png)

| Pico do salto angular nas seis poses | Antes | Com recolhimento |
|---|---:|---:|
| Troca exata K2 → K3 | 35,125° | 7,125° |
| Primeiro quadro K3 a 30 Hz | 35,125° | 13,280° |
| Primeiro quadro K3 a 60 Hz | 35,125° | 7,332° |
| Primeiro quadro K3 a 144 Hz | 35,125° | 7,131° |

O recorte altera somente o punho e o antebraço. A palma dominante e a de apoio são derivadas do mesmo cabo. As duas devem coincidir com pixels de pele e pelo menos três pixels de pele no entorno imediato. A varredura CPU confirmou 876 poses, das quais 145 usaram um dos doze recortes das posições nativas e 731 usaram o sprite original. Um segundo ensaio conferiu mais 254 posições nos limites de arredondamento e nos intervalos entre eles. A translação do cabo é arredondada ao pixel e a rotação segue a curva. A partir de 246 ms a apresentação retorna ao K3 original. [Medições e posições do atlas](recovery_grips01.json) · [Atlas](recovery_grips01.png) · [Prova dos limites de arredondamento](check_recovery_thresholds01.py)

Uma prova CPU adicional projetou 1.248 posições próximas em passos de 1/8 px. O piloto K2 encontrou uma das cinco opções em 1.142 posições. O recolhimento ganhou sete recortes para 230 dessas posições, completando 49.382 conferências de apoio das mãos nessa área. Os outros 106 pontos de partida projetados ficaram sem opção K2. Em 90 deles o aço encosta por borda ou sobreposição, mas os recortes de impacto deixam uma pega descoberta. Os 16 restantes só encostam por um vértice. Eles ficam fora da validação do recolhimento e ainda precisam de uma aproximação jogável antes de virar casos de teste. O atlas final tem 19 recortes.

O ensaio em Godot sem janela executou 24 sessões, com um golpe curto e um longo nas quatro picaretas a 30, 60 e 144 Hz. Cada sessão percorreu 135 posições. Os 52 gestos livres, as células dos 83 golpes admitidos e as 77 marcas de controle mantiveram o resultado anterior. O ensaio conferiu 960 quadros de K3 das seis posições e 160 quadros de K3 nas transações reais. As duas palmas, a rotação, o pivô, a profundidade e os pés coincidiram com a projeção CPU. Todos os replays chegaram à mesma marca em (561,5, 103), célula (17, 3), com um callback, 4 de energia e o dano e a recompensa previstos para o nível. [Recibo](native_recovery01.json) · [Relatórios e fontes isoladas](native_recovery01.zip)

Para integrar, carregue o atlas assinado uma vez e aplique o recolhimento após o preparador NE no K3 de uma extensão já congelada. A seleção dos recortes usa o deslocamento base do corpo e as coordenadas das duas palmas no raster. O laudo cobre as seis posições nativas e a vizinhança projetada. Outros apoios que admitam a mesma extensão precisam da mesma conferência. A prévia animada foi composta dos rasters assinados. A leitura gráfica no jogo ainda requer uma captura. Nenhum script compartilhado ou ponteiro de publicação foi alterado.

## Reprodução

Use uma saída nova em test-results e o executável Godot console.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/recovery01'
python -B "$work/build_recovery01.py"
python -B "$work/check_recovery_thresholds01.py"
python -B "$work/preview_recovery01.py"
python -B "$work/run_recovery01.py" --godot $godot --output test-results/e1_ne_recovery_review01 --tiers starter copper iron lunar
python -B "$work/archive_recovery01.py" test-results/e1_ne_recovery_review01
~~~

## Integração no controlador conjunto

O atlas final de 19 recortes foi importado no Godot. A repetição nas quatro picaretas passou em 24 sessões, a 30, 60 e 144 Hz. Os dados de contato, pegas, pés, custos, dano, recompensas e retomada coincidiram com a prova isolada. As duas capturas em janela mostram o alcance curto e o longo durante a preparação, o impacto e o início do recolhimento. [Recibo conjunto](../joint01/native01/receipt01.json) · [Prévia na mina](../joint01/native01/nordeste_contato_recolha_2x.png)
