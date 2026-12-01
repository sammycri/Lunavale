# BL-027 — Conversas contextuais do elenco

Na prévia E3, cada morador tem um assunto com resposta própria no trabalho, na pausa e no deslocamento. Ao confirmar o assunto, o jogador ouve a resposta e pode voltar ao mesmo ponto da conversa. Durante a feira, as viagens ou um encontro de história, o diálogo usa o acontecimento correspondente. Pedidos ativos têm texto e ações conforme o aceite, a entrega disponível ou o retorno após a conclusão.

O aniversário tem uma fala própria de cada pessoa. A opção de presente mostra o bônus antes da entrega e volta à conversa depois da reação. As lembranças aparecem quando o jogo confirma a amizade necessária. As escolhas e as reações continuam ligadas ao perfil, com retomada no Diário. O comércio pode voltar à conversa quando foi aberto por ela. As escolhas de assunto mudam junto com o que está acontecendo na vila.

[Aniversário de Nilo na loja](01_aniversario_no_balcao.png) · [Reação ao presente](02_reacao_de_nilo.png) · [Escolha na lembrança](03_escolha_na_lembranca.png) · [Leitura da escolha registrada](04_releitura_da_escolha.png)

## Revisão das 48 lembranças

Os guias de voz dos 24 moradores e o índice das cenas 40/80 estão em [Elenco social](../../18_elenco_social.md). A revisão conferiu a progressão entre as duas cenas de cada pessoa, a adequação das escolhas ao personagem e as referências à história. Ajustamos quatro passagens para funcionar em qualquer local de encontro. Iara recorda a margem sem presumir que o jogador está junto ao lago. Amélia identifica o banco da praça. Otávio fala da lista de trabalhadores sem presumir o estado do elevador. Sol descreve de forma concreta para que serve o mapa de paradas. A ordem, os IDs e os resultados gravados continuam valendo.

## Validação

| Ensaio | Cobertura |
| --- | --- |
| [Auditoria do elenco](auditoria_elenco.txt) | 72 assuntos com respostas em três estados de rotina para cada morador, botões dentro da caixa de diálogo, entrada por teclado e duas lembranças por morador |
| [Aniversário e lembrança de Nilo](nilo_aniversario_grafico.txt) e [reteste](nilo_aniversario_reteste.txt) | Visita real na loja, comércio com retorno, um presente favorito, 36 pontos de amizade, desbloqueio, escolha e releitura |
| [Trabalho e pausa de Nilo](nilo_trabalho_e_pausa.txt) e [Célia e Bento](celia_bento_reteste.txt) | Visitas a pé, assuntos e ações que mudam conforme a estação de trabalho, a pausa, a feira ou a chuva |
| [Catálogo](catalogo_48.txt), [estado e gravação](estado_social.txt) e [fluxo social](controles_e_recarga.txt) | 24 perfis e datas, 48 lembranças, 96 escolhas, limite diário, persistência, navegação e escolha registrada |
| [Flora](regressao_flora.txt), [Lia](regressao_lia.txt), [Mara](regressao_mara.txt) e [oficina de barcos](regressao_barcos.txt) | Pedidos e serviços associados a estações de trabalho, aceite voluntário, entrega e recarga |
| [Amélia](regressao_amelia.txt), [Clóvis](regressao_clovis.txt), [Rony](regressao_rony.txt) e [história da E2](historia_e2.txt) | Pistas, revelações com pré-requisitos, conversa chuvosa e progressão da abertura à volta da Aurora |

As seleções `--resident-context-audit` e `--resident-personal` usam `tests/test_e3_exteriors.gd` com `--e3-preview` e progresso isolado. A primeira prepara estado de rotina e amizade para percorrer as 120 situações pela interface. A segunda usa a rota normal a pé, com calendário e inventário preparados para isolar o aniversário. As 48 lembranças passaram pela interface com uma escolha por cena. O teste de catálogo verificou também as respostas da outra escolha de cada cena.

[Falas da feira e da pensão, primeiro lote](../e3_bl027_conversas01/README.md)
