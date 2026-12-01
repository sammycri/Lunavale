# Ferro03b — correção restrita de inclusões; revisão visual pendente

21/10/2026. A coordenação reteve ferro03 porque as duas inclusões pareciam aros/cavidades e, juntas, um rosto. Autorizou uma única correção autoral gratuita das inclusões, preservando alpha, planos e apoio da03. Este candidato03b está capturado no Main e aguarda a decisão visual do material. Não há perfil novo.

ID Workbench `1b2101ec-b105-46b2-b946-f2d121780fa0`, derivado do original03 `a2e6864d-d698-4285-b7fc-60f1b83e9be1`. Fonte03b: `iron/source_original.png`, SHA256 `9529e90eb6feb4a3918d676f5407c41fc09ab209505890f3010c48e3260d94a9`. Fonte02 e fonte03 intactas. Receita original do serviço, pedido, duas mudanças, recibo, camadas e exportações estão em `iron/`.

Somente os nós `magnetite` e `glints` foram redesenhados. As inclusões ficaram alongadas, oblíquas e assimétricas, preenchidas com metal escuro e brilhos pequenos em uma quina. A auditoria de arrays do serviço comprova alpha idêntico e as camadas `shadow`, `host`, `planes` e `breaks` byte a byte iguais; `ore` e `light` são as únicas diferentes. Mudaram 22 pixels achatados. Canvas40×40, envelope exclusivo [5,9,35,35], 513 pixels opacos, sem alpha parcial. As medidas preservam o contrato da correção; não aprovam a qualidade do material.

Revisão observada: a inclusão frontal perdeu o aro claro fechado e virou uma mancha oblíqua preenchida. A superior perdeu seu contorno claro fechado, mas o metal escuro abaixo da borda clara do próprio host ainda pode ler como cavidade. Em 1× não identifico mais dois aros/rosto dominantes. Esse risco fica explícito para a decisão da coordenação, sem novo retoque automático.

As imagens principais são:

- `evidence/family_1x.png` e `family_unlabelled_1x.png`: duas capturas reais960×540, com/sem rótulos dos materiais.
- `evidence/game_crops_1x.png` e `game_crops_8x.png`: recortes das capturas, ordem herói47/pedra01/cobre03b/ferro03b/cristal02; chão atual acima, neutro abaixo. Regiões exatas documentadas em `evidence_crops.json`.
- `evidence/iron_game_1x.png` e `iron_game_8x.png`: o mesmo raster real do ferro no Main, para inspecionar leitura/pixels.
- `evidence/native_sources_1x.png` e `native_sources_8x.png`: quatro fontes nativas sem alteração.
- `evidence/iron03_03b_native_1x.png`/`8x.png` e `iron/evidence/service_before_after_8x.png`: comparação da correção.

O harness usa o `Main.draw_character` real de 47 pixels e a mesma matemática de retângulo, escala47/56, pivô visual20,33, branco e nearest da bancada02. Mantém chão/tint corrente da mina1 e neutro anterior. Fonte raster nunca foi pintada por Python: Python apenas leu métricas/arrays e montou recortes e ampliações de evidência com nearest. `result.json` confirma 29 fontes idênticas antes/depois; seus bytes estão congelados em `evidence/source_snapshot/` com `snapshot_manifest.json`. O runtime registrado nesta captura é o atual, diferente da antiga rodada02; não foram trocados bytes nos snapshots históricos.

A importação do PNG foi somente CLI headless. O projeto local do usuário conservou SHA256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. A captura gráfica encerrou normalmente e a GPU foi liberada. Não houve contato com save pessoal, configuração de perfis, teste de mineração, nova geometria ou publicação no catálogo. Logs originais e cópias de texto estão em `evidence/`.

Cristal02 permanece com limitação: E/W canônicos têm alinhamento parcial; nos raios fixos E(−2,5) e W(+2,5) a face fica fora da banda transversal da cabeça por cerca de1px lógico. Nenhuma fonte/perfil de cristal mudou. A análise canônica completa dos quatro perfis anteriores continua em `../material_family_pilot02/geometry_candidates/analysis/`.

Custo desta correção: 0 gerações incluídas/US$0. O kit mantém 14/25 incluídas consumidas, 11 livres, 0 pendentes; nenhuma compra. Nenhum novo modelo foi chamado. O aceite visual ainda não autoriza superfície em vazio/sombra, aumento do alcance ou mira por alvo. Depois do parecer da coordenação, eventual perfil deverá vir dos planos reais da fonte, com auditoria própria antes da caminhada natural.

Coordenação e animação aceitaram03b restritamente como insumo visual, preservando a ressalva do sulco superior; parecer em `independent_iron03b_visual_review_animacao.md`. Depois desse gate, o perfil próprio passou somente pure audit:17verificações/2.250amostras/7fontes estáveis, sem transparência/sombra. Oito raios canônicos+dezesseis desvios fixos têm janelas não vazias, com margens estreitas ainda explícitas. Handoff em `geometry_candidate/README.md`; nenhum solver de contato, World/input ou publicação foi executado. Cristal continua limitado.
