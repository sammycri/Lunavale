# BL-037 — Santuário dos Ecos

O arco a sudoeste de Pedra Clara abre depois que Clóvis desperta. Três galerias devolvem quantidades diferentes de ecos. Cada leitura traz anéis visíveis, um símbolo e uma legenda. A inscrição do salão registra as três leituras e explica a ordem. No salão, os ressonadores acendem os condutos e os indicadores da porta conforme o jogador responde.

| Momento | Captura |
| --- | --- |
| Arco junto às pedras da pedreira | [Entrada](01_arco_pedra_clara.png) |
| Regra antes de visitar as galerias | [Inscrição inicial](02_inscricao_sem_leituras.png) |
| Pulso e legenda na pedra do losango | [Galeria oeste](03_dois_ecos_do_losango.png) |
| Todas as pistas recuperáveis na inscrição | [Leituras](04_leituras_registradas.png) |
| Recomeço da sequência depois de um erro | [Resposta reiniciada](05_sequencia_reiniciada.png) |
| Passagem transitável ao arquivo | [Porta aberta](06_porta_aberta.png) |
| Registro do colapso | [Memória](07_memoria_do_colapso.png) |
| Regresso a Pedra Clara | [Superfície](08_ecos_na_superficie.png) |
| Consequência na conversa de Mara | [Ateliê](09_reacao_da_mara.png) |

A ordem é triângulo, losango e círculo. Os pulsos sonoros seguem a mesma contagem das ondas desenhadas. O jogador pode usar apenas o texto da inscrição, sem ouvir ou contar uma animação. Uma resposta errada reinicia só a sequência. A porta permanece aberta após a resposta completa, inclusive após recarregar. Clóvis espera no salão e comenta o mecanismo. Uma engrenagem e dois cristais recuperam a gravação e as pedras na superfície mudam de cor. Mara reconhece o restauro durante a conversa normal do ateliê.

## Validação

Os [percursos gráfico](percurso_grafico.txt) e [sem janela](percurso_sem_janela.txt) usam `--e3-preview --echo-shrine` em progresso separado, com o barramento de áudio mudo. O teste prepara o reparo de Clóvis, o capítulo e os materiais. Percorre a entrada sem os outros dois selos, confere as pistas pelas legendas, provoca erro, recarrega no primeiro passo e dentro do arquivo, volta a Pedra Clara, lê a reação de Mara no diálogo e passa ao capítulo dos zeladores. A oferta consome as peças uma vez. [Teste integrado](../../../tests/test_e3_exteriors.gd)

A [auditoria de geometria](../../../tests/test_echo_shrine_geometry.gd) confere as 32 combinações de leituras e respostas, as seis ordens de ressonância e a saída em cada estado. Ela detectou uma sobreposição entre a galeria do círculo e o arquivo no primeiro traçado. A galeria foi deslocada e a auditoria confirmou que só a porta aberta permite acesso e volta. O selo antigo continua abrindo o arquivo restaurado. [Resultado](geometria.txt), [Pedra Clara](regressao_pedra_clara.txt), [ateliê de Mara](regressao_mara.txt), [Folhas](regressao_folhas.txt) e [Águas](regressao_aguas.txt)

## Arte e som

O piso de ardósia, os ressonadores e o arquivo foram feitos com o ImageGen integrado e importados no Godot. As formas e a iluminação dos ressonadores são dinâmicas. O Godot sintetiza os sinais breves de um, dois e três pulsos. [Piso e prompt](../../../assets/art/e4_echoes/echo_slate.provenance.json), [ressonador e prompt](../../../assets/art/e4_echoes/echo_resonator.provenance.json), [arquivo e prompt](../../../assets/art/e4_echoes/echo_archive.provenance.json), [sinais sonoros](../../../scripts/vertical_slice_sound.gd)
