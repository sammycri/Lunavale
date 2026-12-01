# Moradia de Nilo

Na prévia E3, entre pela porta da **Loja de sementes de Nilo**, a leste da praça. O quarto fica atrás do balcão, pela passagem na parede norte. À noite, Nilo guarda o estoque antes de se recolher. O percurso usa o mesmo endereço da loja no progresso salvo. [Planta e horários](../../../scripts/e3_nilo_shop.gd)

A escrivaninha tem o livro de contas, pacotes separados e uma balança de grãos. A peça original foi produzida com ImageGen a partir da paleta da loja. A janela do salão e o quadro das sementes ficam na parede ao lado da passagem. [Arte e prompt](../../../assets/art/e3_lunavale/nilo_home_ledger.source.json)

| Captura | Verificação |
| --- | --- |
| [Passagem](01_passagem_atras_da_loja.png) | Corredor livre até a ala residencial. |
| [Quarto](02_nilo_no_quarto.png) | Escrivaninha, cama e ponto em que Nilo se recolhe. |
| [Recarga](03_quarto_apos_recarga.png) | Continuar restaura o jogador e Nilo no quarto. |
| [Recebimento](04_recebimento_apos_dormir.png) | Triagem de encomendas continua disponível pela manhã. |

O ensaio isolou o progresso, ajustou o horário de fechamento e conferiu cada passo de Nilo pelo batente interno. Recarregou no quarto, avançou pelo calendário, repetiu o trajeto ao balcão, comprou quatro sementes, abriu o recebimento e acompanhou a saída para a praça. Passaram os retestes da loja, do frete de Rui, da praça e da moradia de Davi. A animação de descanso segue no BL-025. [Teste com `--nilo-home`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
