# SE4: sucessor03 dos controles de interface e tier

Headless02 permanece como tentativa incompleta:3333checks, somente9casos starter; falhou ao procurar confirmacao de substituicao em um novo namespace privado vazio. GPU02 nao foi executado. O parecer independente263checks confirmou fonte/geometria e identificou tambem o segundo pressuposto herdado: exigir tier0 durante os controles dos niveis superiores. Nenhuma dessas falhas exige mudar Main, Game, R2, cache, arte ou paletas.

O sucessor03 copia o harness02 e sobrescreve localmente o guarda herdado. No comeco do guarda, compara a selecao obtida por upgrades reais com o tier do intent efetivamente capturado e action_equipment_tier. Durante a acao compara com native.tier. Depois de iniciar uma historia nova pela interface, continua exigindo Game.equipment0 e novo intent0. Os zeros de slot1, gesto terminado, custo negado e controles puros de fronteira R2 foram preservados por seus significados corretos.

O helper de interface prova primeiro que save_override esta sob o diretorio privado exclusivo. So entao consulta Game.has_save (arquivo e backup). Captura esse resultado ANTES de ativar Nova historia: sem save, o Main entra diretamente no prologo e salva nativamente; com save valido, solicita a confirmacao real Iniciar nova jornada. Abrir a porta continua acionado via o mesmo driver Tab/Enter. Nao se fabrica save, nao se chama new_game diretamente e nao se aciona callback de botao. Os namespaces novos desta matriz normalmente usam a rota direta; a rota de confirmacao e condicional a um save real e nao e alegada como nativa antes do novo gate.

setup_abort registra namespace, has_save, existencia de arquivo/backup, tier, intent, modal e botoes reais. Uma falha de preparacao interrompe o fluxo com a falha primaria. O fechamento registra a matriz incompleta em vez de adicionar falhas derivadas de cardinalidade. Em toda execucao completa continuam obrigatorios os mesmos36casos,12registros de lifecycle,57upgrades (ou12casos/21upgrades somente60Hz),384PNGs GPU, HP2/forca/custo/recompensa/4tiles liberados. Os oito metodos criticos de execucao, corpo, custo e progressao permanecem literais02.

Root executa em saidas novas:

```text
--path . --headless --script res://tests/test_r2_se_materials_main03.gd -- --evidence-root=res://test-results/e1_mining_se_materials_20261030/headless03/native
--path . --script res://tests/test_r2_se_materials_main03.gd -- --capture --only-60 --evidence-root=res://test-results/e1_mining_se_materials_20261030/gpu03_60/native
```

Timeout sugerido300segundos. Autor nao executou engine. Main966/cache/Mainreview/arte/R2/01/02 permanecem byte-exatos. Aguardar novos nativos e QA independente; nenhum aceite Main, outras vistas, alcance global, publicacao ou conclusao E1 e inferido desta correcao de testes.
