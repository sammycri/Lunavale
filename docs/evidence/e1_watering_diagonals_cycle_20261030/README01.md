# Quatro ciclos próprios de regador diagonal — STARTER, candidato02

NE/NW/SE/SW têm12chaves próprias420/210ms:[0,30,70,110,140,170,210,250,290,330,370,400]. Água somente210≤ms<290(keys6/7). PrepararK4 everterK6/K7 preservam literalmente os stills aprovados612/0. K0/K11 compõem o idle normal completo. Não foi copiado o ciclo norte16quadros. Nenhum tier extra,Main,Core,manifesto,projeto ou publicação foi alterado;nenhum engine executado pelo autor.

Cada vista conserva identidade/cabelo/rosto/roupa/bolsa/pés e registro real64/P32,60/REG0,0. As articulações de buscar/erguer/verter/recolher foram desenhadas por vista via Workbench manual gratuito. Os dois regadores projetados de cada vista são exatamente os originais tool04:sem redesenho/estiramento/rotação de bitmap. Origin segue a pega primária;apoio secundário deriva da própria projeção rígida. A densidade continua56→47 e o limite normal das duas pegas é2px.

Fonte:N água desenhada antes de todas as camadas do corpo/ferramenta/cabeça;S água depois do ator/regador. O bico elevado(working_edge) e o contatoQ25no chão(contact_native) são pontos distintos,nunca uma ferramenta ajustada ao alvo. A fonte não chama Game,não escolhe alvo e não executa rega,custo,mapa,save ou evento de gameplay.

## Histórico íntegro e alias de atlas

`profile_cycles01.json`SHA b954… e seus24PNG novos permanecem intactos. Root apontou o risco conhecido de empate UV ao reduzir atlas de12células64→54:mesmo pixels idênticos no quadro704 podem ser amostrados diferentemente do quadro0. Por isso foi produzido sucessor `profile_cycles02.json`SHA1531… exclusivamente de endereçamento de raster:

- K11 das seis camadas usa a célulaK0/rect0,com RGBA integral idêntico;logicalkey11,relógio,flags,rig e ferramenta continuam os deK11.
- Body/head das dez keys ativas usam os PNGs128×64/rect0 já aprovados emrig_stills02,após prova de RGBA integral idêntico à respectiva célula do ciclo.
- Demais paths/rects,ordem de layers,poses,projeções,ferramentas,timing egrips são invariantes.

São104células comparadas integralmente,inclusive alpha/RGB transparente. A ponte inversa reproduz todo o perfil01;nenhum PNG ou um dos137arquivos da fonte anterior foi editado. Isso é mitigação de metadata com prova de identidade,**não aceitação nativa antecipada nem tolerância a costura**. Root ainda precisa observar o resultado no engine.

O cache tem40PNG fortes:24corpos novos,4tools originais,4idles e8body/head128originais. Todos os paths são referenciados;partes não selecionadas de atlas antigos continuam como proveniência,sem duplicar textura inteira porframe. Orçamento bruto estimado5.092.352bytes(~4,86MiB),sem import/overhead deGPU.

444checagens de fonte passaram:seis layers aceitasK4/K6/K7,head/feet inalterados,duas palmas opacas/conectadas,ferramentas rígidas inteiras,literalidade do atlas/GIF12/420 e endpoints. Outras104provas sustentam os aliases. Checksestáticas não equivalem a compilar/rodar Godot.

## Reader e galeria privados

`watering_diagonal_cycles_source02.gd` fixa perfil02 porSHA e valida tipos/clock/6layers/8gears/40fontes/bounds antes de decode. Decodifica48amostras e8projeções uma vez,retém40texturas fortes e não consulta catálogo normal de ação ou RootMain. Draw recusa canvas nulo e resolução parcial. Protótipos01 e recibo da ponte ficam preservados.

`review_watering_diagonal_cycles02.gd`:288composições(4×12×3origens fracionárias×alturas47/56),limites de keys1µs antes/exato,flow210/290±1µs,recoverysemwrap,pega≤2px,sourceRect64/canvas normal e0resolução faltante. Source clock é apenas apresentação,não teste de contato do jogo.

GPU:janela padrão1280×960,13colunas96(normal+12quadros),tudoactual47. São16PNG previstos:prancha original,8pranchas de crops literais2x/4x,body-only identity original,normal/K0/K11 original,no-body/head diagnostic original e4crops4x de diagnóstico. Os crops são96×128 do mesmo viewport,nearest;nenhum personagem é redesenhado em94/188como prévia.

A cabeça real usa máscara dos pixels opacos normais nas rows0..26,excluindo clothes27. Os48quadros equipados/água são comparados RGBA exato à cabeça normal. Os pés são conferidos numa página explicitamente **BODY-ONLY SOURCE DIAGNOSTIC**,pois o regador carregado pode ocultar pés naturalmente. Essa página omite ferramenta/água,sem apresentar seu aspecto como gameplay. Normal/K0/K11 exigem igualdade de toda a imagem54×54RGBA,sem máscara parcial. Outro diagnóstico remove corpo/cabeça para mostrar braços/palmas/regador/água emK4/6/7/8;é rotulado e separado da arte final.

## Execução do coordenador e gate

Somente projeto original `C:/Users/Sammy/Documents/ChatGPT/Lunavale Game`. CLI completa no handoff. Script: `res://tests/review_watering_diagonal_cycles02.gd`. Pastasfresh: `test-results/e1_watering_diagonals_cycle_20261030/{headless01,gpu01}/native`.

Root opera import/headless/GPU. Manter foco da janela durante capture e consultar `test-results/e1_native_capture_status.json` antes de abrir imagens/painéis. Diretório existente é recusado;guardar tentativa inválida e criar novo nome. Setup/hash/schema inválido não é gate. Depois de reports semfalha,outro agente revisa48poses reais,anatomia,projeções,oclusão,flow e endpoints. Somente após o gate dos4ciclos starter começar tiers. Nenhuma aprovação de Main/normal/E1 é inferida por esta fonte.
