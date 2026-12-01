# BL-026 — Simulação e primeiro ajuste de agenda

## Deslocamento entre cenas

Na prévia E3, o morador na região ativa caminha a cada quadro, acompanhando a animação. Fora da região, o controlador acumula tempo e atualiza o movimento quando passa de 125 ms. O movimento usa a mesma velocidade de 44 px/s, segue as curvas da rota e atravessa a soleira do interior. O tempo que ficou pendente é recuperado ao voltar à região. A troca de mapa do herói conserva o trajeto do morador.

Na amostra reta de dois segundos a 60 Hz, houve 15 atualizações fora da região em 120 quadros. Foi medida diferença de 0,000 px em relação ao movimento por quadro depois de aplicar o tempo pendente. O ensaio também manteve o jogador à frente de Davi, confirmou a breve pausa e observou a retomada. Davi saiu da oficina depois de Continuar e chegou ao Remanso por caminhada. O diretório mantém o local atual e indica o distrito de destino quando o morador está a caminho.

[Antes de salvar em movimento](01_trajeto_antes_da_recarga.png) · [Retomada no interior](02_trajeto_retomado.png) · [Chegada ao Remanso](03_davi_no_remanso.png)

## Agenda da feira

O dia da feira reutiliza o ciclo de sete dias do calendário. Em dia seco, das 09:30 até antes das 11:00, Célia organiza os pães junto à mesa comunitária e Bento confere as ferragens do outro lado da praça. Com chuva, a rotina segue nas estações cobertas. O teste fez avançar o calendário até o sétimo dia, acompanhou a saída da ferraria, abriu o diretório e recarregou na praça. O ensaio também testou o horário final e o dia de feira chuvoso.

[Estações na praça](01_moradores_na_feira.png) · [Diretório durante a feira](02_diretorio_no_dia_da_feira.png)

## Verificação

| Ensaio | Cobertura |
| --- | --- |
| [Simulação gráfica](simulacao_grafica.txt) e [sem janela](simulacao_sem_janela.txt) | Passos em baixa frequência, retorno à região, passagem perto do jogador, recarga em trânsito e chegada |
| [Agenda de feira](feira_grafica.txt) | Horário, chuva, diretório e recarga |
| [Interiores](interiores.txt) | 29 interiores, 24 moradores e 384 destinos |
| [Oficina de barcos](barcos_e_redes.txt), [depósito](deposito.txt) e [correio](correio.txt) | Soleiras, clima e continuidade das atividades e dos pedidos |
| [Oficina de Clóvis](clovis.txt) | Imobilidade antes do reparo e movimento após despertar |
| [Fatia E2](historia_e2.txt) | Nova história até retornar da Aurora via segundo piso |

Os ensaios da E3 usam `tests/test_e3_exteriors.gd` com `-- --e3-preview --resident-simulation` ou `--resident-market`, em progresso separado. A rota da E2 usa `tests/test_e2_opening_story.gd` com `-- --return-via-level-two`.

O lote seguinte verifica [viagens pelas estradas, agendas semanais e alternativas de atendimento](../e3_bl026_estradas01/README.md).

