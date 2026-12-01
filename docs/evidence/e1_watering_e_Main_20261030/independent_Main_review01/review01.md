# Rega E Main — funcional aprovado, emenda visual retida

**Não fechar o gate óptico Main nem publicar.** Defeito `WATER-E-MAIN02-RASTER-SEAM01`: entrar em K0 e sair de K11 muda o raster do idle, embora pés e câmera permaneçam parados. O corpo avança visualmente cerca de1px na horizontal e muda algumas linhas de amostragem. A identidade facial rebaseada e a mecânica permanecem favoráveis; isto não reabre o antigo defeito de troca de pessoa.

Abri13viewports originais integrais (30Hz:00002/00003/00010/00015/00016;60Hz:00018/00019/00021/00024/00029/00057;144Hz:00046/00076). Li também12recortes próprios de emendas em nearest4× e24poses/fluxos em nearest2×. Receitas e índices globais estão nesta pasta. Os301PNGs de gameplay foram decodificados e fixados por hash, mais um cartão decoder separado. Não executei motor/janela nem alterei fontes, arte, normais ou backlog.

## Emenda comprovada e critério de correção

| Taxa de simulação | Idle normal→K0, índices globais | K11→idle normal, índices globais |
|---|---|---|
|30|2→3|15→16|
|60|45→46|71→72|
|144|132→133|193→194|

Os seis pares estão em `actual_normal_idle_action_bookend_seams_nearest4x.png`. Nos três casos, o idle normal anterior/posterior é exatamente igual dentro do recorte fixo `(454,256)–(497,320)`, e K0/K11 também são exatamente iguais entre si: **zero pixels diferentes em cada controle de mesmo caminho**. Ao cruzar idle normal↔ação, há **436pixels RGBA diferentes** no mesmo recorte, concentrados no corpo. Não são solo regado, toast ou câmera: o alvo fica fora desse recorte, e os controles e metadados se mantêm estáveis.

Pés reais: `(623.280456542969,688.4375)`, transformação de canvas `[1,0,0,1,-143,-376]`, em todos esses pares. Os metadados reais de desenho registram:

- Idle normal: PNG64×64, pivot32/60, origem de corpo mundo596/638, destino54×54, fonte `motion_v3/hero/idle/right/00.png`.
- K0/K11: canvas96×84, pivot40/60, origem590/638, destino81×71, fonte `rig_cycle02/body_atlas.png`, com o mesmo idle embutido em8/0. Registro0 e fator nominal47/56 nos dois caminhos.

A imagem mostra a diferença; a mudança de origem/arredondamento e de proporção raster dos canvases é compatível com esse artefato, sem alegar uma causa única do motor já provada. Os dados completos estão em `actual_seam_metrics01.json`. Corrigir o contrato de raster/registro entre locomoção e ação e revalidar as emendas e frações afetadas. **Não aprovar offset por fase, ajuste por câmera, movimento do ator ou alteração de pés para mascarar o salto.** Não há razão demonstrada para refazer rosto, lata ou todas as poses por este defeito.

## Corpo, bico, fluxo e mecânica preservados

As poses interiores mantêm rosto/roupa, pescoço, pegas e lata legíveis no cenário. Inclinar, despejar, desinclinar e guardar continuam compreensíveis. Nas capturas30/60/144, o filete sai do bico elevado, chega ao Q25 do chão e desaparece depois da fase de fluxo; não é forçado a sair da alça ou do centro da célula. O idle não conserva água ou lata. A fonte/compositor anterior continua aceita, mas esse aceite não elimina a diferença entre caminhos de desenho no Main.

Funcionalmente: headless02 tem **9casos,1.057observações,1.137passos de ledger e24contatos**; GPU válido tem **3casos,455observações,547passos e12contatos**. Os JSONs registram15.841/9.207checks, zero falhas. Consoles15.842/9.208 incluem um check extra da abertura do arquivo durante `_save`, depois de fixar `report.checks`; não são contagens conflitantes de casos.

São dois gestos de rega por caso, mas somente o primeiro válido altera o solo e custa3. Repetição/vazio/incompatível não repetem efeito/custo. O preparo válido usa input real para enxada e semente, consome uma semente e cria a planta pelas transações normais; não injeta um plot já regado. Conferi cada passo do ledger independente de energia/rest/regen e sua aritmética, além dos contatos observados. A subclasse altera somente apresentação; Main/Game continuam autoridade de solo/custo.

Os oito guardas passam: slot/tier/facing/spam capturados, pausa antes do contato, pausa durante fluxo (segmentos/bico/aterrissagem/relógio exatos), cancelamento por API de mapa, energia0 após cultivo real, fronteiras210/290/420ms, save/load privado e cancelamento pelo menu de título. São controles representativos. Os guardas têm154observações sem imagens; a óptica GPU cobre somente os três casos válidos, um por taxa. Há301PNGs reais (40+78+183), **não455PNGs**, mais um decoder da chave final que não é frame de gameplay. Os passos não medemFPS de apresentação nem substituem playtest humano.

## Cache, fontes e isolamento

Auditoria independente: **9.892 verificações, zero falhas e1.422arquivos fixados**. Os1.100registros do freeze original permanecem literais; freeze02 acrescenta somente o harness02 (1.101). Os mapas nativos têm1.102entradas, incluindo o freeze atual separado; todas são iguais antes/depois e ao disco. Perfil/arte rebaseados e normal manifestSHA3d602 permanecem intactos. Os dois registros/consoles são estritamente aprovados; cada rodada usa um Main e seu teardown libera os recursos. O progresso pertence ao namespace privado e o relatório registra nenhum acesso ao save pessoal.

O cache normal **não foi validado contra um cache vazio fictício**: as duas inicializações por rodada observam zero chaves após reload, chamam o leitor público e obtêm as cinco chaves completas do JSON do disco, com comparação integral antes do merge e na restauração. `actors:{}` e `equipment:{}` são valores legítimos desse manifest normal3d602; `has_clip=false` também é esperado, pois a rega candidata é adicionada somente em memória. O probe nativo preservado confirma o comportamento do leitor lazy. A tentativa01 por erro de cache e timeout240s continua reprovada e preservada; não é descartada como sucesso de Main.

Próximo gate: corrigir a emenda, repetir o ensaio restrito com imagens de entrada/saída/fluxo e conferir novamente o resultado funcional/integridade pertinente. Nenhum aceite de quatro tiers, oito vistas, terreno final, fluxo geral de jogo, publicação ou fechamento da E1 decorre deste lote.
