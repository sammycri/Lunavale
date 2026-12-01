# BL-025 — Gaspar e Sora

Gaspar trabalha nos nós na oficina de barcos e redes. O retrato mostra o remendo, e a conversa abre o quadro de travessias. O quadro apresenta o reparo de Nara e a oferta continua aguardando a escolha do jogador.

Sora compara duas folhas junto à mesa e examina uma ocular de latão ao lado da luneta. Na mesa, a conversa acompanha a condição do lago e dá acesso ao caderno. As anotações de corrente diurna, luzes ao anoitecer e chuva continuam exigindo uma ação do jogador.

## Capturas na prévia E3

| Morador | Movimento | Trabalho | Conversa |
| --- | --- | --- | --- |
| Gaspar | [Oito direções](gaspar_oito_vistas.png) | [Remendo da rede](gaspar_rede.gif) | [O nó](gaspar_conversa.gif) |
| Sora | [Oito direções](sora_oito_vistas.png) | [Comparar páginas](sora_paginas.gif), [examinar a ocular](sora_ocular.gif) | [Caderno](sora_conversa.gif) |

[Estações da oficina](gaspar_02_estacoes.png) · [Quadro após o reparo](gaspar_04_quadro.png) · [Oficina na chuva](gaspar_06_oficina_na_chuva.png) · [Registro diurno](sora_03_registro_diurno.png) · [Luzes ao anoitecer](sora_04_luzes.png) · [Caderno após recarregar](sora_05_caderno_na_chuva.png)

As pranchas e os GIFs recortam imagens do Godot Compatibility a 960 × 540, com ampliação por vizinho mais próximo. Os GIFs usam a cadência do clipe e incluem pausa final no diálogo.

## Verificação

| Percurso | Resultado |
| --- | --- |
| [Oficina de barcos e redes](oficina_grafico.txt) | Nós, quadro de travessias, oferta de Nara, recarga, rota de margem e regresso na chuva |
| [Taverna do Lago](taverna.txt) | Rota de Gaspar entre oficina, salão e quarto, descanso e recarga |
| [Observatório de Sora](observatorio_grafico.txt) | Mesa e ocular, conversa de dia e na chuva, três registros, passagem pela margem e recarga |
| [Quarto de Sora](quarto_sora.txt) | Acesso pelo observatório, passagem interna, recarga e volta à atividade |
| [Carta para Gaspar](carta_de_gaspar.txt) | Aceite no correio, depósito, recarga e baixa no diário |

As duas famílias passaram por 48 trechos retos e 42 curvas a 30, 60 e 144 Hz, com retomadas após paradas curtas. O apoio mantido nas curvas variou até 1 px. A auditoria registra a oclusão da sola em alguns quadros e confirma a ausência de grupos soltos de mais de dois pixels na marcha. [Auditoria dos recortes](recortes.txt)

Para rever em jogo, abra `./tools/play.ps1 -E3Preview`. Os percursos usam `tests/test_e3_exteriors.gd` com `-- --e3-preview --boats`, `--gaspar-home`, `--sora`, `--sora-home` ou `--post` em progresso temporário.

[Fontes, prompts e hashes](../../../assets/art/e3_gaspar_sora/provenance.json) · [Composição da marcha e do trabalho](../../../tools/compose_gaspar_sora_preview.py) · [Composição dos retratos](../../../tools/compose_resident_dialogues.py)

