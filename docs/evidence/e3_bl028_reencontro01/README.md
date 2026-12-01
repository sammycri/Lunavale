# BL-028 — Do mutirão ao reencontro com Célia

Os quatro capítulos finais agora têm um percurso conectado na prévia E3. A contribuição da vila passa pela cozinha e pela mesa. A descida usa as escadas já existentes e termina no Núcleo Azul. Depois da estabilização, a escolha de ficar acontece com Célia e é registrada no Diário.

| Capítulo | Percurso | Capturas |
| --- | --- | --- |
| q15 · A vila responde | Dora orienta a receita e repõe só o que falta para o mutirão. Cada porção servida fica na mesa. A terceira abre a passagem após o piso 8. | [Receita](01_receita_da_dora.png), [primeira porção](02_primeiro_ensopado.png), [mesa posta](03_mesa_posta.png) |
| q16 · Descida ao coração | O elevador leva ao piso 8. As escadas seguintes chegam ao piso 12. Uma bancada com luz perto da escada de retorno resguarda o preparo e dá acesso à mochila. | [Estação](04a_estacao_no_piso.png), [recado](04_bancada_de_preparo.png) |
| q17 · Cuidar é escolher | O Guardião Descompassado precisa repousar para o jogador ligar os três condutos. A estabilização ocorre ao escutar a Raiz-Mãe, e a saída é pela escadaria. | [Guardião derrotado](12_derrota.png), [escuta da Raiz-Mãe](05_raiz_mae_escuta.png) |
| q18 · O lugar de ficar | Célia oferece a escolha de ficar. O jogador pode adiar e recarregar. Fechar a última página abre a carta, os créditos e a entrada física do Abismo. | [Escolha](06_pergunta_de_celia.png), [carta](07_epilogo.png), [Abismo](08_abismo_aberto.png) |

Os créditos reaproveitam as poses de trabalho integradas no mundo. Dora abaixa o fogo, Rony abre o caderno da patrulha e Clóvis mede o sinal. A carta e as cenas continuam acessíveis pelo histórico de missões. Rever o epílogo preserva o dinheiro, o recibo e a posição. [Dora](credito_dora.png), [Rony](credito_rony.png), [Clóvis](credito_clóvis.png)

## Validação

O ensaio `--e3-preview --final-campaign` prepara o pacto aceito, os três selos, Clóvis reparado, o piso 8 alcançado e ingredientes de teste. Cozinha pelo fogão, recebe a erva que falta, serve pela mesa, continua com uma porção já registrada e verifica o bloqueio da escada antes da terceira. Desce fisicamente pelos pisos 8 a 12 e verifica a bancada com inimigos vivos. Para isolar o objetivo narrativo, o controlador retira inimigos comuns durante as travessias intermediárias e o duelo final. O guardião do piso 12 entra com vida cheia e é vencido com a espada inicial.

O teste liga os condutos, estabiliza a Raiz-Mãe, volta a pé, adia e recarrega o reencontro, confere os recibos, revê o epílogo e entra no Abismo pelo arco. Passaram os retestes da praça, da Cozinha de Dora, do pacto, do Núcleo, dos guardiões e das escadarias. [Percurso gráfico](percurso_grafico.txt), [sem janela](percurso_sem_janela.txt), [praça](regressao_praca.txt), [Cozinha de Dora](regressao_dora.txt), [pacto](regressao_pacto.txt), [Núcleo](regressao_nucleo.txt), [guardiões](regressao_guardioes.txt), [escadarias](regressao_escadarias.txt) e [teste integrado](../../../tests/test_e3_exteriors.gd)

A amostra de 36 plantas do piso 12 encontrou a bancada, a saída, a Raiz-Mãe e os três encaixes acessíveis em todos os casos. [Amostra de geometria](geometria_bancada.txt)

A validação foi local no Godot. Os capítulos intermediários ainda precisam ser encadeados a partir da abertura para validar toda a campanha da prévia.
