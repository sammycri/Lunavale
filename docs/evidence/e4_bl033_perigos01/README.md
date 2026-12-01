# BL-033 — Perigos da Mina da Aurora

Os perigos dão um ritmo próprio a cada faixa da Aurora na prévia E3. Entrar na marca inicia o aviso visual e sonoro. Sair antes do impacto evita a consequência. Depois do impacto há recuperação, e o jogador precisa sair da área antes de disparar o próximo aviso.

| Faixa | Perigo | Aviso e consequência | Prova em jogo |
| --- | --- | --- | --- |
| 1–4 | Queda de ardósia | Círculo com poeira em queda durante 1,05 s. As pedras causam 7 de dano no ponto da queda. | [Aviso](piso_01_aviso.png), [impacto](piso_01_impacto.png) |
| 5–8 | Descarga na galeria | A corrente se propaga por uma faixa estreita por 0,90 s. A descarga causa 10 de dano. | [Aviso](piso_05_aviso.png), [impacto](piso_05_impacto.png) |
| 9–12 | Pulso das raízes | Um losango acende a partir do centro por 1,25 s. O contato drena até 18 de energia. | [Aviso](piso_09_aviso.png), [impacto](piso_09_impacto.png) |

Os efeitos são desenhados sobre o chão e abaixo dos personagens. A forma, a cor e a animação indicam a área de efeito. A proteção das esquivas também vale aqui. [Formas, temporização, aplicação e desenho](../../../scripts/aurora_hazard.gd)

A colocação exige uma área livre de 3 × 3 células e um caminho desde a chegada com as escadas de retorno e descida tratadas como fechadas. As reservas usam o elenco original, os portais, as estações de história e o chão dos guardiões. Isso faz o local permanecer estável ao minerar, recarregar e revisitar uma expedição. Salvar e Continuar conserva o local e exige um novo aviso. [Integração no mapa](../../../scripts/world_expansion.gd)

## Verificação

O [percurso gráfico com controles](percurso_grafico.txt) usa `--e3-preview --aurora-hazards`. Prepara os marcos necessários para conseguir entrar nas três faixas e retira os inimigos comuns. O teste confirma aviso antes do impacto, retirada a pé, consequência única ao permanecer na marca, espera, recarga e uso normal da escadaria.

O [ensaio de colocação](../../../tests/test_aurora_hazard_placement.gd) monta os doze pisos em 128 sementes cada, com escadarias, arenas e estações da prévia. Verifica acesso desde a chegada, área livre para sair da marca e separação dos veios, arenas, estações e portais. A primeira execução encontrou seis posições atrás de veios ainda sólidos. A seleção passou a exigir acesso sem atravessar esses veios. [Resultado da amostra](amostra_colocacao.txt)

[Descida e elevador nos 12 pisos](regressao_descida.txt), [retorno pela escadaria](regressao_retornos.txt), [mineração e reparo](regressao_mineracao.txt), [arenas](regressao_arenas.txt), [Câmara Azul](regressao_camara.txt), [Núcleo Azul](regressao_nucleo.txt), [incursão E2](regressao_incursao_e2.txt)

