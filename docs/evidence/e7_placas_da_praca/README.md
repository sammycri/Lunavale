# BL-090 — Sinalização da praça de Lunavale

O centro da praça do dia 7 mostrava, de uma vez, destinos distantes, nomes das bancas e placas de serviços. Alguns dizeres passavam atrás do HUD, da barra de atalhos e da mensagem de recompensa. A aproximação agora revela o nome na própria placa. Setas esculpidas e pedras com a mesma direção marcam as vias da Fazenda, de Pedra Clara, do Lago Sereno e do Bosque. A placa de Pedra Clara também traz a indicação da Mina da Aurora.

As placas de serviço ganharam pictogramas. A placa de sementes foi montada na fachada, ao lado do batente de Nilo. As etiquetas da Feira do Retorno só aparecem junto da bancada ou cesta e cedem espaço ao HUD e ao personagem. A aproximação ainda informa a ação da cesta e seu nome. O teste confirma a entrega, o recibo e o ganho de quatro sementes.

## Antes e depois

| Situação | Antes | Depois |
| --- | --- | --- |
| Centro durante a feira | [PNG](antes-dia-centro.png) | [PNG](depois-dia-centro.png) |
| Aviso da recompensa | [PNG](antes-dia-feira-recompensa.png) | [PNG](depois-dia-feira-recompensa.png) |
| Leitura da placa da fazenda | [PNG](antes-dia-farm-placa.png) | [PNG](depois-dia-farm-placa.png) |
| Soleira da rota do lago | [PNG](antes-dia-lake-soleira.png) | [PNG](depois-dia-lake-soleira.png) |
| Centro à noite | [PNG](antes-noite-centro.png) | [PNG](depois-noite-centro.png) |
| Pedra Clara e indicação da mina à noite | [PNG](antes-noite-stone-placa.png) | [PNG](depois-noite-stone-placa.png) |
| Soleira do bosque à noite | [PNG](antes-noite-forest-soleira.png) | [PNG](depois-noite-forest-soleira.png) |

[Circuito de dia](circuito-dia.mp4) · [Circuito à noite](circuito-noite.mp4) · [Placa da loja de Nilo](depois-dia-servico-town_seed_plaque.png) · [Placa da cozinha](depois-dia-servico-dora_kitchen_sign.png) · [Placa do arquivo](depois-dia-servico-amelia_archive_sign.png)

Cada clipe reúne o centro e as aproximações, em ordem Fazenda, Pedra Clara, Lago Sereno e Bosque. Cada trecho segue o mesmo personagem e câmera. Os intervalos de caminhada entre as aproximações foram omitidos e os quadros foram gravados a 7,5 Hz de tempo simulado.

## Ensaio

`tests/test_e7_plaza_signs.gd` abre a cena normal do jogo, prepara a feira do dia 7 em um perfil descartável e envia eventos de teclado ao Godot. Percorre os quatro acessos e retorna por cada um às 09h54 e às 20h, com a hora avançando durante o percurso. Verifica as funções do mapa, recompensa e contexto da feira, placas de serviço, proteção da área do HUD e dimensões das inscrições. A projeção para toque usa os retângulos dos controles em jogo.

As capturas são a 960 × 540 no Godot 4.7.2, Xvfb em WSL com display e perfil separados. Para gerar PNGs, defina `LUNAVALE_E7_PLAZA_OUTPUT` e rode a mesma cena em ambiente gráfico. O parâmetro de usuário `--movement` também grava os quadros da travessia. A versão anterior foi registrada com o mesmo circuito e enquadramentos. Uma pequena diferença no horário é esperada pela duração da observação no centro.

```powershell
$perfil = Join-Path $env:TEMP ('Lunavale-Praca-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $perfil | Out-Null
$env:APPDATA = $perfil
$env:LOCALAPPDATA = $perfil
$env:LUNAVALE_E7_PLAZA_PROFILE = $perfil
godot --headless --path . --script tests/test_e7_plaza_signs.gd
```

O circuito final passou em 50 verificações no Windows headless e 72 no Xvfb, incluindo 22 capturas. Os clipes têm 105 quadros de dia e 104 à noite. As regressões de `tests/test_e3_exteriors.gd` com `--e3-preview` validaram as soleiras e a circulação de Nilo, Dora e Amélia em 3.787, 3.709 e 4.920 quadros, respectivamente. O cenário independente da Feira do Retorno também passou em 1.623 quadros.

O ensaio técnico usa um roteiro conhecido. A descoberta por uma pessoa sem conhecer o trajeto continua sendo aceite humano da E7.
