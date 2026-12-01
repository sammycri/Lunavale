# Quatro perfis candidatos — aproximações N por input

21/10/2026. **Favorável no recorte headless N: 794 verificações, zero achados, 36 fixtures e 144 gestos.** As 36 aproximações naturais acertaram; meio/limite interior somam outros 72 acertos, e as 36 tentativas fora não causam efeito. A hipótese de falha natural por alcance próximo insuficiente não se reproduziu nestes pontos. Não aprova corpo, mãos, oclusão/legibilidade, oito direções, gerador ou publicação normal. Nenhuma GPU foi aberta.

Usou os mesmos quatro perfis reais da matriz E: pedra01/family02, cobre03b, ferro03b e cristal03b04b, instalados atomicamente antes de Main/World, com fixture explícita. A trajetória é **N rig_guide02**, duração0,42s, ativo0,20..0,50, ponta r25→16,5→8; preparo e retorno inertes. Main, Stroke com fronteiras exatas, Nprofile/trajectory e geometria não foram alterados. A matriz E histórica permanece intacta.

## Caminhada realmente executada

Um spawn remoto declarado por material/taxa/lane em `(800+lane,800,25)`, minério em `(800,700)`; as três lanes são X800/797,5/802,5. Hotbar4 seleciona a picareta; **KEY_UP** caminha até a base barrar por16updates, sem reposicionar. **KEY_DOWN** recua e um passo **KEY_UP real** fornece a direção N antes dos demais golpes. Foram3.294updates de deslocamento,864eventos e17.076updates totais em30/60/144. A auditoria verifica continuidade desde o spawn, X fixo na lane, somente Up/Down e dt nominal; não há atribuição de ator/facing/energia durante a rota.

Os IDs sintéticos conservam o prefixo `family_e_` da fixture-base; isso não é indicação de direção nem ID do gerador. Heading `(0,-1)`, vista6 do Nprofile, caminho N e eventos Up/Down determinam a experiência registrada. As fontes e os campos efetivos foram auditados, sem reescrever os IDs da captura.

| Material | Acertos / fora sem efeito | Y das paradas naturais observadas | Margem dos pontos de limite interior à fronteira amostrada |
| --- | --- | --- | --- |
| Pedra01 |27 /9|704,5842 /705,0515 /706,9166|0,694..3,650px|
| Cobre03b |27 /9|705,0515 /705,3619 /706,9166|0,694..3,650px|
| Ferro03b |27 /9|705,0515 /705,3619 /706,9166|0,944..3,900px|
| Cristal03b04b |27 /9|705,0515 /705,3619 /706,9166|0,944..3,900px|

As pequenas diferenças de parada entre taxas são o resultado real dos passos/colisão; foram preservadas. HP4 é fixture de contato para manter o recurso nos três acertos e no erro final:4→3→2→1→1. Cada acerto tem um callback consumido antes do efeito,1HP e4energia; o erro não tem callback/custo. Gesto termina, ator fica parado durante a ação. Não há depleção, loot ou gate de economia/progressão nesta rodada. O cap de energia volta por updates normais,88,311s simulados distribuídos; sem restaurar energia ou alterar `action_rest`.

## O contato natural medido não chegou ao nó r8

Os 36 primeiros toques naturais estão em **0,1664920718..0,1872071511s**, fases **0,3964096949..0,4457313120**, todos no segundo segmento ativo. O raio da ponta projetada no chão nesse instante é **11,07522565..13,87011729**, ou3,075..5,870px acima de r8. O toque precede o último nó ativo por22,793..43,508ms. Esses números vêm do callback e de interpolação independente do caminho; não são um preset de impacto da galeria N.

O caso observado mais próximo do nó r8 é **pedra /144Hz /laneX+2,5**: ator real `(802,5;704,5842)`, contato0,1872071511s, fase0,4457313120, raio11,07522565. É uma referência concreta para a próxima prova corporal próxima; não garante que mãos/ombros fechem ou que o metal seja legível nessa pose.

Portanto r8 não foi necessário a nenhum **primeiro impacto natural desta matriz**. Isso não elimina o trecho até r8 do gesto vazio nem aprova seu rig: o vazio precisa continuar completando a trajetória. Também não certifica todas as posições contínuas junto à base ou as outras cinco vistas. Não apareceu fundamento nestes dados para aumentar cabeça, encolher base, recuar automaticamente ou mudar o caminho N02.

## Faixa analítica, fontes e limites

Uma varredura geométrica0,25px em Y nomeia apenas os objetivos de rota. Meio é o centro da faixa amostrada, limite é sua borda distante−0,25px e fora fica8px além dela. As origens analíticas não são copiadas para o ator. O recuo nominal e o passo real de orientação deixam a chegada até um passo para dentro; “limite” significa o ponto interior alcançado, com as margens da tabela, não a última origem válida exata. `cases.csv` conserva os144objetivos, posições, erros de chegada, margens e tempos.

`attempt01/result.json`, `engine.log`, console e29snapshots preservam a execução. `audit.py` conferiu os29arquivos antes/depois/snapshot/disco no momento da leitura; `audit.json` é evidência de conclusão, não baseline de todo o repositório. Inclui Nprofile **e** seu `trajectory.json` dinâmico, PNG da ferramenta N, perfis/fontes minerais, runtime, input e `project.godot` local intacto. Compilação e execução Godot estão limpas. Save isolado, cena e áudio liberados; não houve exportação ou acesso ao progresso pessoal.

O cenário é seco, um minério por vez, sem obstáculos externos: não demonstra LOS multiobjeto, dungeons, oclusão, usabilidade humana ou arte final. Aproximação automatizada favorável libera apenas a escolha de uma pose real para revisão anatômica mínima pela coordenação. A guia N anterior também não recebe novo aceite visual por estas contagens. Perfil normal de mineração continua vazio/legado Q25; nada foi publicado.
