# Isolar evidências do importador

A importação G1/01 terminou com saída0 e importou quatro PNGs, mas foi retida por um WARNING: Godot encontrou `project.godot` dentro do snapshot histórico de `pickaxe_north/projection_keyposes04/main_holds01/evidence/gpu01/`. Main e GPU não foram executados nessa tentativa. O console original permanece no pacote G1.

Foi acrescentado somente `main_holds01/evidence/.gdignore`, sem alterar as fontes do jogo, os snapshots ou o índice histórico. Os161 arquivos desse índice continuam byte a byte idênticos; `preservation.json` registra a conferência. A adição é posterior ao fechamento histórico e não foi inserida retroativamente em seu índice.

O runner `tools/test.ps1` agora persiste `test-results/import.log` e recusa avisos na importação, assim como já fazia nas suítes. As54 suítes anteriores continuam válidas no escopo de seus consoles e fontes congeladas. O runner usado naquela rodada ocultava o console de importação quando a saída era0 e não recusava WARNING nessa etapa; portanto aquela evidência não certifica importação sem avisos. Não se afirma qual foi o console não preservado.

A nova [importação G1/02](../../../assets/art/action_v5/pickaxe_east/body_keyposes02/G1/main_hold01/evidence/import02/audit.json) passou com saída0, zero issues,102 fontes literais estáveis e quatro recursos nativos. A tentativa01 permanece retida. Em seguida Main headless e GPU02 passaram no dossiê próprio do hold; isso não reclassifica GPU01, retida por perda de foco. O runner novo foi validado sintaticamente e usa o mesmo comando de importação real dessa retomada; não foi alegada uma nova regressão integral depois da mudança do logger/guarda.
