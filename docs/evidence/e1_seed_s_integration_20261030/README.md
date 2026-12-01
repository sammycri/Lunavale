# Semear S — piloto de integração01, pendente

Código preparado para executar **somente após o gate nativo/independente do cicloS completo**. Não executado nem compilado pelo autor. Nenhuma mudança em Core, sampler, Main normal, Game, manifesto ou lógica de plantio.

`seed_south_body01.gd` é um módulo de apresentação opt-in: valida a fixture body-only11 poses64×64/P32,60/R0,320/160, resolve camadas originais e desenha com a mesma ordem aritmética do corpo normal. Não aceita alvo para ajustar o desenho, equipamento ou item de cultivo. Todas as espécies usam o mesmo corpo; tier de equipamento não altera semear. Grão seguradoK3/K4 e voo160→250ms são somente apresentação original, da palma aoQ25 canônico, independentes de validade e recompensa. A operação nativa aos160ms continua definindo espécie/custo/plantio.

`main_seed_south01.gd` herda Main e sobrescreve apenas desenho do herói usando semente para sul. A opção fica desligada por padrão e só é habilitada no harness antes de entrar na árvore. Configura fontes na inicialização e oferece preparação de apresentação para observação. Todas as outras famílias/direções/atores delegam ao Main normal. Não intercepta ações nem contatos e não injeta catálogo em memória.

`test_seed_south_current01.gd` prepara24 gestos por InputEvent: duas espécies atuais de primavera×30/60/144Hz×solo preparado/vazio/incompatível/sem sementes. A entrada do jogo/prológo, marchaS até a célula e uso por Espaço são reais. Fixtures declaram mundo/inventário/solo antes da aproximação; não há reposicionamento após ela. Rest30s deliberadamente elimina regeneração nesses testes curtos; uma recorrência independente checa energia/rest/custo3 a cada passo. Confere espécie capturada, consumo de uma semente, plantio único, nenhuma recompensa/XP/dano indevido, tempo/chave de corpo por tabela literal.

Sete guardas complementam: troca real de espécie no menu e de slot durante ação, pausa, bordas159999/160000/319999/320000us, falta de energia+repetição em solo já plantado, mudança externa de mapa, save/load nativo privado e cancelamento por pausa→título. A mudança de mapa usa explicitamente a API pública de transição, registrada como fronteira externa; não se disfarça de navegação por input. Nenhum save pessoal é acessado. O comparador de save preserva todas as chaves/tipos e compara números JSON por valor exato.

Captura opcional: cada atualização dos oito casos60Hz salva viewport original960×540, sem crop/escala/rastreamento, foco sticky.30/60/144 são taxas de simulação; não se afirma playback real. O gate ainda não aprova arte, outras sete vistas, família ou publicação.

## Execução pela coordenação após aceite do ciclo

Importar fontes novas, depois:

```
--path . --headless --script res://tests/test_seed_south_current01.gd -- --evidence-root=res://test-results/e1_seed_s_current_20261030/headless01/native
--path . --script res://tests/test_seed_south_current01.gd -- --capture --evidence-root=res://test-results/e1_seed_s_current_20261030/gpu01/native
```

Freeze em `assets/art/action_v6/seed_south_pose01/integration_s01/source_freeze01.json` permanece `pending_source_cycle_gate`. Este status é intencional para impedir confusão com publicação. Baselines normais: Mainc1bf946…, Gamec7d448…, Corecdcefc…, manifesto de enxada8×4a85903… legítimo. Os stills antigos mantêm seus baselines históricos.

Próxima etapa depende do gate de cicloS e revisão/execução deste piloto. Apenas após as oito vistas completas e revisão conjunta a coordenação deverá generalizar `equipment_mode:none` no sampler/Core, preservando gear-required como padrão de ferramentas. Nenhum placeholder de gear foi criado.
