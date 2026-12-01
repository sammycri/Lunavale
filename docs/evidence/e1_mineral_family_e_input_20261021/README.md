# Quatro perfis candidatos — aproximações E por input

21/10/2026. **Headless E favorável nos pontos realmente caminhados:794 verificações, zero achados,36fixtures e144gestos.** Foram108acertos(natural/intermediário/limite interior) e36erros esperados fora da faixa. Isso não aprova oito direções, desenho/oclusão, depleção, gerador ou publicação normal.

Perfis reais, sem clones: pedra01 da geometria family02, cobre03b, ferro03b e cristal03b04b. Os quatro foram instalados atomicamente **antes** de Main/World, com `mineral_profile_fixture` explícito. A ação capturada usou a **hipótese03** congelada: a coordenação mudou somente revisão/rotação inicial0→30° depois da compilação e antes de começar a rodada; trajetória, preparo, janela ativa e anchors da hipótese02 ficaram iguais. Não executei versões antigas para substituir suas evidências.

O texto livre `result.json.scope` herdou o nome “hypothesis02” do plano inicial. Esse rótulo está desatualizado; os bytes acompanhados da `candidate_profile.gd` (SHA `b4df141580bc43eb7a3524869574a83ccb3a5b6a7767307a73f975e3f97ff663`) identificam a hipótese03 realmente carregada. Preservei o JSON/log originais, sem reescrever a captura para corrigir uma legenda.

## Caminhada e resultado observado

Cada material/taxa/lane tem um único spawn remoto declarado `(700,25;696+lane)`, minério em `(800,700)`, lane0/−2,5/+2,5. São36calibrações, sem fingir que o spawn já é origem de contato. Hotbar4, caminhada D até a base, recuos A, giro com **um passo D real** e Espaço usam a pipeline normal de teclado. Os2.717updates de deslocamento mantêm continuidade a partir do spawn, com somente A/D e dt nominal1/30,1/60 ou1/144; não há atribuição de posição/facing ou reposição para encaixar um golpe durante a rota.

| Material | Gestos | Acertos / fora sem efeito | Margem real dos pontos de limite interior à fronteira amostrada |
| --- | --- | --- | --- |
| Pedra01 |36|27 /9|0,666..3,933px|
| Cobre03b |36|27 /9|0,694..3,183px|
| Ferro03b |36|27 /9|0,999..1,933px|
| Cristal03b04b |36|27 /9|0,527..0,933px|

Os acertos causaram exatamente1HP/4energia e um callback consumido antes do efeito; os erros não cobraram energia nem chamaram efeito. Atores ficaram imóveis durante os gestos, os estados pendentes terminaram e os toques ocorreram dentro da janela0,084..0,210s. HP4 é **fixture explícita de contato** para manter o mesmo recurso nos quatro gestos sequenciais, não demonstra HP do gerador: três acertos deixam1HP e o gesto fora testa o minério ainda presente. Não houve loot/depleção/XP nesta prova.

O cap de energia foi recuperado por updates normais, sem atribuir energia ou `action_rest`:95,472s simulados de espera distribuídos, maior espera0,931s. Os864eventos e17.065updates incluem caminhada, ações e espera. Save isolado, cena e áudio foram liberados.

## O que significa “limite” nesta rodada

Uma varredura geométrica de0,25pixel por lane nomeia os objetivos de rota; suas origens analíticas **não são copiadas para o ator**. Intermediário é o centro da faixa amostrada; limite planejado é a borda distante amostrada+0,25pixel; fora fica8pixels antes dela. O controlador de caminhada para antes de ultrapassar o objetivo de recuo e dá o passo D de orientação. Por isso a posição real pode ficar até um passo para dentro, conforme a taxa.

Assim, o teste de limite é um **ponto interior próximo à fronteira, realmente alcançado**, com as margens da tabela; não certifica a última origem válida exata ou a transição subpixel hit/miss. `cases.csv` mantém objetivo, origem efetiva, erro de chegada e margem para todos os144casos. A velocidade/collision stepping também produz pequenas diferenças na parada natural entre taxas; elas foram preservadas, não corrigidas por reposição. As três lanes ficaram exatamente em y696/693,5/698,5 durante as rotas.

## Evidência e restrições

`attempt01/result.json`, `console.log` e snapshots28fontes conservam a rodada. `audit.py` conferiu a matriz completa, continuidade do movimento, eventos, efeito único, custo, ausência de atribuição de ator/energia e hashes; `audit.json` é o índice da conclusão, não baseline de todos os arquivos carregados. Os28arquivos acompanhados coincidem antes/depois/snapshots/disco no momento da auditoria. `project.godot` do usuário permaneceu intacto.

A primeira auditoria **auxiliar** usou igualdade binária exata para cap100 e recusou36valores99,9999999999998. Script/nota estão preservados como `audit_attempt01_invalid_exact_float.*`; a comparação de leitura foi corrigida para erro<1e−9. Nenhum dado capturado, expectativa de gameplay, perfil ou tolerância de caminhada foi modificado ou reexecutado para isso. O engine log original está limpo de erros/avisos.

Esta rodada headless não abriu GPU. Depois dela, o recorte gráfico autorizado em `gpu16_attempt01/` cobriu somente4materiais×4pontos na lane0/60Hz:16gestos,12acertos/4erros esperados,733PNGs e1.556verificações. O parecer e os limites visuais estão no README próprio; ele não transforma as lanes/taxas headless em imagens observadas. A mineração normal permanece Q25 anterior e nenhum catálogo, Main, MiningStroke, perfil, teste normal ou runner foi alterado por esta frente. O cenário é calibração seca com um recurso por vez, sem obstáculo externo: não certifica LOS entre vários minerais, oclusão final, campanha ou descoberta humana.
