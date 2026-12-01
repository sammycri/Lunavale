# Retakes de rastros — S/N/W/SE/SW

**Parecer final favorável nas cinco vistas.** Junto com E/retake02 e os NE/NW revisados no dossiê inicial, não resta bloqueio artístico ou de controlador observado para encaminhar os oito dashs à integração normal pela coordenação. Este arquivo é um parecer; não publica catálogo nem declara a parada completa.

As cinco capturas usam Main `1ff81d971c0f3b906b86af701772d4d13a8be6e8bbeccc04bb9404982162a062`, com o relógio corrigido dos rastros. Foram usados os argumentos já existentes de `tests/render_dash_controller.gd`; o teste não foi editado. Todos os arquivos originais das tomadas anteriores continuam preservados.

Cada vista: **2.150 verificações, 336 quadros, zero falhas**, taxas 30/60/144, filme 960×540/30 fps/11,2 s. Total novo: **10.750 verificações / 1.680 quadros**. Os snapshots conferem byte a byte com os hashes antes/depois do harness. Além deles, `baseline.json` e `snapshot_report.json` preservam Main, WorkIntent, ActionDefinitions e `project.godot` antes/depois, sem divergências. O usuário modificou localmente `project.godot`; o arquivo permaneceu com SHA-256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`.

## Revisão visual em 1×

Lidos quadros consecutivos de primeira arrancada e emenda nas cinco vistas, em **8–20 / 121–133 / 232–244** nas três taxas. Conferidas também retomada 144–165 em 60 Hz e colisão 311–323 em 144 Hz. As folhas `*_1x.png` recortam sempre a mesma região do viewport, sem seguir/recentrar o ator; os filmes e PNGs completos preservam HUD e contexto. `review_index.json` lista os quadros exatos por folha.

| Vista | Resultado dos rastros atuais |
| --- | --- |
| S | A silhueta frontal baixa aparece já no impulso. Rastros novos acompanham agachamento e recolhimento, sem adicionar idle ereto incompatível. |
| N | Rastros conservam costas, bolsa e fase da flexão; a projeção recua no sentido oposto ao deslocamento. Não aparece salto de registro na recuperação. |
| W | Rastros mantêm a passada baixa para a esquerda e as proporções do corpo, em vez de repetir a pose ereta inicial durante a arrancada. |
| SE | Inclinação e passada diagonal permanecem coerentes no corpo e nas imagens deixadas para trás. Rosto e bolsa não se invertem. |
| SW | Vista própria preservada; rastros seguem a direção oposta à SE e a fase da passada, sem espelhar ou mudar a identidade. |

Imagens mais antigas do rastro naturalmente mostram poses anteriores. O critério é que a imagem recém-criada corresponda ao gesto em curso; não se exige que todos os rastros históricos imitem o quadro mais recente. A sequência completa confirma esta leitura.

Após pausa, as cinco vistas retomam a fase preservada e terminam no idle. Os traces confirmam posição/fase/pose/relógio congelados durante o menu em todas as taxas; não se atribui visibilidade a um ator coberto pelo painel. A colisão continua limitada à base do poço, com deslizamento pelo contorno nas diagonais, sem alteração de física nesta rodada. Identidade, volume e apoio continuam favoráveis, conforme o parecer inicial.

## Filmes e integridade

| Pasta | SHA-256 de `review.mp4` |
| --- | --- |
| `south02` | `e5ad20fed33ab0e0da6fc25e61fa4f805d834919358660f8fb2dbd9f91e46bc5` |
| `north01` | `28e594ce9b8bea6bbfe96f444fc37fcbbf521550245c582ada673c6ae8a93232` |
| `west` | `998d36504af18608eadde19a66bbf8e30152b18e8c29a7baf2f0b98b5175f09f` |
| `south-east` | `514e57ba79b65776dac8af7b33cff213a5c5ba6faba05c129c59c0d3fa0c14d8` |
| `south-west` | `b87d501e56b383e28f91f0ff59ffb83cedb8c69b203da9699a61dccd8d4565a2` |

O novo Main contém alterações de ferramentas BL-007.03; **nenhum comportamento delas é validado por esta rodada de dash**. O cenário é a superfície de calibração com spawn explícito por taxa e poço aprovado. Não há alegação de performance em dispositivos, experiência humana nos mapas finais ou cobertura de todas as colisões do jogo.
