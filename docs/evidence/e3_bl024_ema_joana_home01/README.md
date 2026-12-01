# Moradias de Ema e Joana no Brejo Manso

## Ema

A casa fica a leste da Casa das Marés. Uma extensão da passarela liga as duas fachadas. A casa de Ema tem porta própria, baú de costura e cama. Ema percorre esse caminho a pé à noite. Antes da adoção, ela atende do lado de fora da Casa das Marés durante o dia. Depois, trabalha no armário de panos e verifica a cesta de Lume, retornando à sua própria casa à noite. [Planta e horários](../../../scripts/e3_ema_home.gd) · [Fachada e soleira](../../../assets/art/e3_brejo_manso/ema_cottage_front.geometry.json) · [Baú de costura](../../../assets/art/e3_brejo_manso/ema_sewing_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](ema/01_fachada.png) | A passarela e a placa distinguem as duas entradas. |
| [Costura e descanso](ema/02_costura_e_descanso.png) | Ema chega à cama e o baú tem espaço livre atrás. |
| [Recarga](ema/03_recarga_no_quarto.png) | Continuar restaura o jogador e Ema dentro do quarto antes da adoção. |
| [Casa das Marés](ema/04_ema_na_casa_das_mares.png) | Após a adoção, Ema trabalha no armário e Lume acompanha o jogador. |
| [Volta para casa](ema/05_volta_para_casa.png) | A rotina noturna de Ema usa as duas soleiras. |

O ensaio ajustou o relógio e preparou seis madeiras e um peixe no progresso isolado. A primeira tentativa de adoção preservou os materiais e a Casa das Marés fechada. Depois que o cenário de teste registrou a vitória no quarto piso, a ação consumiu os materiais uma vez, entregou a peça de Lume e abriu a soleira no cenário ativo e na rota de Ema. O ensaio separado da Casa das Marés cobriu a pesca real, a cesta e o serviço de Ema. [Ensaio gráfico](ema/validacao_grafica.txt)

## Joana

O quarto fica a oeste da sala de ervas. O aparador de chá e a cama deixam livre o batente para o posto. Ao terminar a pausa junto à janela, Joana caminha até o quarto. Ao amanhecer, volta à triagem. A visita à passarela, o pedido de ervas e o caderno continuam no fluxo do posto. [Planta e horários](../../../scripts/e3_joana_post.gd) · [Aparador de chá](../../../assets/art/e3_brejo_manso/joana_tea_sideboard.source.json)

| Captura | Verificação |
| --- | --- |
| [Pausa](joana/01_pausa_no_posto.png) | Joana no banco no fim do dia. |
| [Quarto](joana/02_quarto.png) | Aparador, cama e passagem para a sala de trabalho. |
| [Recarga](joana/03_quarto_apos_recarga.png) | Continuar restaura as posições no quarto. |
| [Caderno pela manhã](joana/04_caderno_de_manha.png) | O posto retoma a triagem e a consulta. |

As duas rotas partiram de Nova história em pastas de progresso temporárias. As capturas usam janela de 1280 × 720 e viewport de 960 × 540. Os retestes cobriram a Casa das Marés, o pedido do posto de Joana, o Remanso, a oficina de Davi e a patrulha de Rony. A animação de descanso e a agenda completa seguem no BL-025 e no BL-026. [Ensaio gráfico](joana/validacao_grafica.txt) · [Regressões](regressoes.txt) · [Ensaios `--ema-home` e `--joana-home`](../../../tests/test_e3_exteriors.gd)

