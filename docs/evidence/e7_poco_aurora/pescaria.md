# Pesca na Aurora, no Lago Sereno e no Brejo

A cena de distribuição abriu uma cópia da manhã 19 da campanha de 20 dias. Essa manhã é anterior à expansão. Continha cinco unidades de peixe na mochila e registros de bagre-de-barro, carpa-espelho e lambari-de-cobre. A campanha manteve as quantidades anteriores e acrescentou as novas descobertas.

| Verificação | Resultado |
| --- | --- |
| Percurso subterrâneo | O personagem saiu a pé da fazenda, passou por Pedra Clara, entrou pela boca da mina e desceu pelas escadas dos pisos 1 e 2. No piso 3, alcançou a margem e derrotou dois inimigos com a espada antes de guardar a arma e equipar a vara. |
| Área de pesca | O chão da margem sustentou o personagem. A água bloqueou a passagem e recebeu a boia. Virar para o lado oposto invalidou o alvo. Os outros onze pisos da Aurora e os 24 do Abismo conservaram sua própria geometria sem oferecer pescaria. |
| Fisgada | O primeiro recolhimento foi intencionalmente precoce e deixou mochila, recibos e caderno intactos. O primeiro recolhimento com a boia submersa deu um cascudo-de-mica com o sorteio normal da campanha. |
| Indicação junto à escada | Equipar a vara voltada para a água exibiu **Espaço • Lançar a linha no poço**. Trocar para a espada restaurou a pista de subida. Ao voltar à vara, a indicação de pesca reapareceu. Na mordida, a mensagem passou a **Recolha agora!** e voltou ao lançamento após o recolhimento. |
| Distribuição | Foram 17 fisgadas bem-sucedidas, cobrindo os seis peixes do lago, seis do brejo e quatro do poço. O cascudo-de-mica aparece duas vezes no registro. No poço, de dia, os pesos são 3 para bagre, 2 para cascudo e 1 para tetra. À noite, o mussum substitui o cascudo com o mesmo peso. |
| Recompensas e ilustrações | Cada fisgada entregou duas unidades à mochila, um encontro no caderno e o retrato da espécie na retirada. Repetir o sinal de conclusão e reapresentar o recibo da mesma fisgada deixou as quantidades intactas. O saldo final foi de 39 unidades. |
| Continuação | Foram feitos dois retornos pelo menu principal e pelo botão **Continuar**, um no piso 3, outro no brejo. A região, os recibos, a mochila e os contadores individuais coincidiram com os valores anteriores ao retorno. |
| Caderno | Pela mochila, a aba **Coleções** exibiu as 16 espécies com retratos distintos, as condições de descoberta e as indicações de Iara e do piso 3. |

### Cobertura por espécie

| Água | Situações verificadas por captura |
| --- | --- |
| Lago Sereno | Lambari-de-cobre e acará-de-vidro durante o dia, carpa-espelho durante o dia, peixe-lanterna lunar e traíra-do-sereno à noite, pirapitinga-do-ipê de dia na primavera. |
| Brejo | Bagre-de-barro, cascudo-dos-juncos e peixe-folha durante o dia, enguia-fita azul à noite, douradinho-da-chuva durante uma chuva e piaba-de-âmbar numa noite de outono. |
| Poço da Aurora | Bagre-de-calcita e tetra-de-opala ao meio-dia, cascudo-de-mica de manhã e ao meio-dia, mussum-de-obsidiana às 20h. |

A caminhada até o poço, o combate na margem, os arremessos, a fisgada e o acesso aos menus passaram pela entrada normal do jogo. Para cobrir as 16 espécies de maneira reproduzível, após o primeiro sorteio natural a bancada definiu uma semente que seleciona cada peixe entre os realmente elegíveis para aquele momento. Nos dois mapas de superfície, a bancada iniciou os casos na beira do píer e ajustou o calendário. Cada peixe entrou no caderno pela vara. O teste independente dos exteriores percorreu as margens e conferiu presença e ausência em 20 combinações de mapa, turno e calendário.

O Godot 4.7.2 executou a distribuição em duas sessões isoladas, uma sem renderização e outra em tela virtual de 960 × 540. A matriz inclui 192 verificações, 9.409 quadros de simulação e 2.532 eventos de entrada. [Registro dos 17 recolhimentos](pesca.txt).

A sequência visual mostra a [chegada à margem](01-margem.png), o [momento da fisgada](02-boia.png), a [retirada do tetra-de-opala](03-retirada-tetra.png) e a [consulta às ilustrações no caderno](04-caderno.png).

### Reprodução

A [bancada de distribuição](../../../tests/test_e7_aurora_pool.gd) exige um perfil temporário sem campanha. Em PowerShell, a partir da raiz do projeto:

```powershell
$perfilPesca = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ("lunavale-pesca-" + [guid]::NewGuid()))
$env:APPDATA = $perfilPesca.FullName
$env:LUNAVALE_AURORA_POOL_PROFILE = $perfilPesca.FullName
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/test_e7_aurora_pool.gd
```

Foram executadas também as [11.051 verificações do minigame](../../../tests/test_fishing.gd), as [253 verificações de recursos e persistência](../../../tests/test_resource_transactions.gd), incluindo entrega com mochila cheia, e a [matriz de pesca dos exteriores](../../../tests/test_e3_exteriors.gd) com 2.714 quadros e 2.968 eventos de entrada. O percurso de coleções no Arquivo de Amélia passou em 978 quadros e 1.482 eventos de entrada.

