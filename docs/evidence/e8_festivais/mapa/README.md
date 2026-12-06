# A festa do dia no mapa

Abra o mapa pela tecla configurada, por padrão M. Ao acordar no dia de uma festa, o cabeçalho indica a região e o encontro. Um selo ilustra o nome do destino na carta. Selecione a região para ler o horário, a etapa de preparação ou a abertura, e o ponto de referência onde a atividade acontece. A região continua acessível pelos caminhos habituais. O comando de viagem rápida preserva a regra de visita prévia e as restrições dos interiores. No minuto do encerramento, a indicação desaparece. Os dias seguintes mantêm suas datas disponíveis no calendário social.

![O selo da vela acompanha Lago Sereno durante os Barquinhos](boats-960-small.png)

O nome e a descrição acessíveis do próprio destino contêm a festa, o local e as horas. A área do botão continua abrangendo o selo e o texto. O leitor pode chegar ali por teclado, controle ou toque sem passar por um novo botão no caminho de foco. As ilustrações vêm dos próprios estandartes, cestas e objetos das festas. A arte é carregada pelo mesmo catálogo do cenário somente na abertura do mapa. Em tela compacta com letra ampliada, a ficha permite rolar para ler todo o local e as rotas.

![Texto grande na tela compacta e nome da festa no cabeçalho](post-640-large.png)

## Evidências

A [jornada de 112 dias](../calendario/README.md) abriu o mapa antes da abertura e durante as 18 visitas, verificou os selos e voltou a abri-lo após os nove encerramentos do ano 2. A [imagem do dia 4](../calendario/04-post-mapa-aberto.png) mostra o que a pessoa vê ao chegar. As consultas à agenda cobriram as 18 datas também.

O teste de composição em `tests/test_festival_map.gd` usa datas preparadas num perfil privado. Verificou 36 apresentações em 960 × 540 e 640 × 360 com texto padrão e ampliado, as nove festas e as horas de ativação e remoção. Conferiu o acesso pelo teclado e as áreas de toque sem sobreposição, o texto acessível, a ficha do lugar escolhido e a ausência de viagem para locais ainda por descobrir. Foram 1.298 verificações gráficas da versão publicada e 1.300 na repetição sem janela com o caso adicional do aviso de venda no calendário social, todas sem falhas. A regressão original `tests/test_e7_vale_atlas.gd` passou em 16 composições com teclado, controle e toque simulados.

```powershell
$base = "docs/evidence/e8_festivais"
$godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
$saida = Join-Path $env:TEMP "lunavale-mapa-festas"
python -X utf8 "$base/base/capturar_windows.py" $godot res://tests/test_festival_map.gd $saida --photos
```
