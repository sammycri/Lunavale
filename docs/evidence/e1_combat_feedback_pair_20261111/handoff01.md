# BL-011.04 — Bancada privada de dois inimigos

A bancada estende o ensaio de layout 02 e usa seu controlador, suas fontes fixadas, seu progresso isolado e sua limpeza. O arquivo ficou com a extensão `.gd.txt` durante a transação da vara. SHA-256 da fonte `d4a32ac1a549f8de65b2939762d59f761cb5072aa83e3310ae64d04b9270f753`. A execução fica pendente da restauração do Main canônico.

## Rotas

- **Par não letal.** A aproximação real sul da bancada original coloca a ponta da cápsula dentro do corpo do slime. O morcego fica a 31 px a leste ou oeste da posição fixa do slime, próximo o bastante para sobrepor as posições preferidas das duas barras. A separação horizontal prova que a lâmina passa fora do morcego antes de consultar o resolvedor. O teste exige dois registros de contato com identidades distintas, um único acerto, uma cobrança, recuo só no slime e exatamente um número de dano ligado à origem pós-recuo.
- **Par letal opcional.** Entrar pelo botão real da mina, selecionar um corredor gerado e um slime com identidade válida daquele piso. O slime tem 1 HP. O morcego auxiliar fica dentro de 25 px do herói, lateral à cápsula. O teste exige um único recibo, cobre, ouro e XP, remoção somente do alvo abatido, fim da barra dele e persistência da cifra até o repouso. O ID auxiliar só serve ao alvo que fica vivo. A colocação e o HP são de ensaio, enquanto a mina e a identidade do abatido são as geradas pelo jogo.

As rotas gráficas verificam cada caixa nativa, ambos os corpos ainda visíveis, a área segura, o herói, a lâmina, os efeitos e as demais caixas de interface. Cada barra e cifra precisa aparecer com sua cor em pixels do PNG capturado. Se o layout colocar a cifra sobre o segundo inimigo, a bancada registra a falha e continua as capturas das duas aproximações para comparação.

## Ativação após a transação da vara

Copiar `tests/test_combat_feedback_layout02_pair01.gd.txt` para `tests/test_combat_feedback_layout02_pair01.gd` preservando os bytes. Confirmar que Main está no SHA `03559686c64ca0191fedaccbc89e5da47d71b1e6230300579e468422aec2d86e`, exigido pelo manifesto original do layout 02. Rodar o wrapper `tools/run_scoped_candidate.py` com o Godot console, `--script res://tests/test_combat_feedback_layout02_pair01.gd`, uma saída nova, `--mode headless` ou `--mode gpu` e `--timeout 120 -- --only-60`. Para o letal, acrescentar `--lethal` depois de `--` e usar saídas novas. O modo principal espera duas rotas e oito PNG. O letal espera uma rota e quatro PNG. Headless confirma a lógica e a restauração. A GPU confirma a apresentação.

O relatório herdado contém casos detalhados de par, caixas, identidades e contagens de pixels. O texto de escopo do relatório é herdado. Para o letal, consultar os campos `namespace` e `receipt` do caso para reconhecer o ensaio privado de piso gerado.
