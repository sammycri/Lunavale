# Semear E: integração Main candidata01

Derivação isolada de S04, após o ciclo de fonte E aceito em `289b414b3db9cb29bbe5fa2ec5efbedbcfb8355edeb0c22847c0986c984b6cf9`. O novo Main de revisão troca somente o helper para E e as duas seleções de direção para `right`. Não altera Main normal, Game, Renderer, manifesto, projeto ou S04.

O snapshot lê estoque/espécie/célula/estado anterior antes da transação nativa e só é armazenado depois de `super.begin_tool_action` retornar sucesso. Uma tentativa rejeitada conserva o snapshot vigente. A disponibilidade capturada filtra apenas grão na mão/voo: a última semente continua visível após o HUD chegar a zero, enquanto o gesto seguinte com estoque vazio remove os grãos. Cancelamento limpa a presença. O hook de desenho omite exclusivamente a muda nova da própria sequência, região, célula e espécie enquanto seu voo real permanece visível; estado persistido, custo e evento160ms continuam nativos. Plantas anteriores/vizinhas e ações encerradas seguem o desenho normal.

O resolver usa `art.motion_texture`, cujo cache de texturas permanece vivo no ArtLibrary do Main. Não repete o problema da galeria E01 que devolvia recursos temporários sem referência forte.

O harness preserva literalmente os oito guardas e os métodos de oráculo/transação `begin`, `step`, `record`, `finish`, `same`. Muda caminhos, rótulos e somente a geometria da arena para aproximar pela esquerda e mirar à direita por entrada real. Mantém24 casos: duas espécies × três taxas30/60/144 × quatro condições, com as oito guardas de espécie/slot, pausa, limites de tempo, energia/repetição, última semente/tentativas rejeitadas, mapa, Save5 e título. GPU captura os oito casos60Hz e a guarda de última semente. A criação da arena e a fronteira externa de mapa são fixtures declaradas, não playtest livre.

O carregamento do Main derivado continua adiado até o autoload Game existir. Variáveis ligadas a métodos dinâmicos mantêm os tipos explícitos já validados em S04. Não houve execução de engine pelo autor deste pacote. A revisão Main precisa ser feita por outro agente.

O freeze possui90 pins:68 scripts da dependência literal/classe global fechada, catálogos normais declarados, rasters exatos de E/grão/idle e provas imediatas E/S04. Não inclui histórico de falhas sem relação, outras campanhas ou todas as texturas do mundo. O próprio freeze é pinado pelo harness em tempo de execução e pelo handoff; não há autorreferência de hash.

Root deve importar caso necessário, executar headless e somente depois GPU, sempre em diretórios novos:

```text
--path . --headless --script res://tests/test_seed_east_current01.gd -- --evidence-root=res://test-results/e1_seed_e_current_20261030/headless01/native
--path . --script res://tests/test_seed_east_current01.gd -- --capture --evidence-root=res://test-results/e1_seed_e_current_20261030/gpu01/native
```

O ensaio usa progresso privado `user://seed_E_current_*`, conserva save pessoal e não escreve relatório fixo. Falha de inicialização encerra antes dos casos e produz `setup_abort01.json`. Ganhos/custos/estoque são medidos pelo oráculo original, sem instalação de perfil no normal ou equipe fictícia. Critério posterior: native estrito mais parecer óptico independente das emendas corporais e do grão/muda nas capturas reais. Não libera publicação parcial de semear, outras vistas ou conclusão E1.
