# Parada E/source4 — seleção em revisão

21/10/2026. Um piloto `animate_image` com canvas fixo 64×64 gerou oito poses mais a referência. Job `b0b07041-2f05-4884-8bc7-f2d8232c0f96`, asset `a3c2463c-5966-54c5-9f31-89d0697e140f`; recibo confirma uma geração incluída, US$0. Orçamento de parada: 3/5 consumidas, nenhuma reservada, duas restantes. Não há outra geração autorizada por este piloto.

Os nove downloads originais, URLs, hashes e dimensões estão em `source_frames/downloads.json`. A referência devolvida0 alterou 187 pixels RGBA visíveis e três de alpha em relação ao PNG enviado: não substitui a entrada real. Os quadros2/3 abrem outra passada e foram excluídos da candidata. O final8 também não substitui o idle original. Todos permanecem intactos para diagnóstico.

`candidate.json` usa o dicionário completo da corrida E/source4 original, fontes1/4/5/6/7 e o dicionário completo do idle original. Duração proposta 0,22 s, fases `[0;0,12;0,27;0,41;0,55;0,70;0,86]`. Fontes64×64, recorte inteiro e pivô32,60; intermediários têm o mesmo registro0,0, entrada conserva0,1 e saída0,0. Nenhuma escala, bitmap ou correção de registro por quadro foi aplicada.

Parecer autoral da coordenação: a reseleção mostra descida do apoio e fechamento dos braços sem executar a passada aberta2/3. A ligação1→4 e a subida do tronco6→7 precisam de revisão independente em movimento. Não se presume que selecionar quadros torna o resultado bom.

O filme e a prancha reais estão em `../../evidence/stop_east_pose4/`. A bancada usa `Main.draw_character` e sampler de produção com estado candidato instalado só em memória, corpo47px em posição fracionária fixa. Há 180 quadros/6 s/30 fps e 17 fontes estáveis congeladas, sem erros Godot. As emendas26→27 mostram a origem4 e entrada; a sequência segue até o idle em33. Isto não prova controlador, deslocamento/soltura real, outras fases ou direções. Nenhum catálogo normal foi alterado.

Na auditoria temporal, as emendas26→27 e80→81 são idênticas;134→135 conserva um erro de fronteira numérica do relógio `fposmod` da bancada e não mostra a entrada0. Esse terceiro corte não pode ser apresentado como emenda aprovada. A seleção pode ser avaliada nos dois primeiros loops corretos, com a limitação explícita; entrada real ainda exige o controlador.

Próximo gate: leitura independente desta seleção, depois controlador real em30/60/144 se favorável. A cobertura aceita continua3/64 até ambos os gates; este piloto não a aumenta.
