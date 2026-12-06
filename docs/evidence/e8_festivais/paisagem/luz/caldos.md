# Uma mesa acesa no Brejo Manso

![A mesma mesa depois de Joana receber a caneca, antes e depois da iluminação das seis fontes](caldos.webp)

Os dois recortes mostram o mesmo instante às 20h12 de 4 de inverno. À esquerda, a mesa recebe só a iluminação da rua. À direita, há brasas no fogão e vidro aceso nas quatro lanternas do cordão e na que pende do gancho. A luz alcança a caneca de quem acabou de se sentar. Dali em diante, o brejo conserva o azul da noite.

A descoberta veio durante as tomadas do [filme de apresentação](../../entrega/filme/README.md). Quando a festa passava do crepúsculo, a pintura do tacho escurecia junto com o fundo. As luzes da rua acabavam chamando mais atenção do que a mesa.

## Onde a luz nasce

O [cordão](../../../../../scripts/festivals/canopy.gd) já saía de dois apoios com alturas diferentes e guardava a posição das quatro peças de vidro. O [fogão e o gancho](../../../../../scripts/festivals/broth_street.gd) já tinham suas próprias posições para a brasa, o tacho e o pendente. A [iluminação da mesa](../../../../../scripts/landscape/light/winter_table.gd) lê essas posições. A incidência na neve segue a linha entre os pés dos dois apoios. As lentes recebem um acento curto, e o banco recebe a luz do pendente. A superfície do metal, a fibra do vime e as feições dos personagens continuam visíveis.

As seis fontes compartilham a mesma superfície de iluminação do vale. Há dezessete contribuições de alcance diferente, posicionadas quando a cena é montada. Os raios que tocam o chão consultam os obstáculos nesse momento. As fontes seguem os horários do calendário. Acendem durante os primeiros 0,9 minuto do relógio do jogo e se apagam no último 0,9 minuto. Mudanças na data atualizam a instalação, mesmo que a pessoa continue no brejo. A distribuição permanece estável com os efeitos reduzidos. A animação pequena das lanternas presas ao cordão continua no objeto, sem redesenhar a superfície inteira a cada oscilação. A prova de imagem não mede isoladamente o custo de cada fonte.

## Resultado no jogo

A [prova completa](caldos.json) reuniu 196 verificações e 14 pares de quadros no Godot 4.7.2, em uma sessão privada no Windows. A captura incluiu a véspera, a preparação, a abertura, a tarde, a noite, a entrega de três pedidos, o estado sentado de Joana, a preferência de movimento reduzido, o fechamento, a virada de dia sem sair do mapa, o retorno ao brejo, uma visita ao cais e a festa do segundo ano. O mesmo programa guardou a cena com a contribuição da mesa e, em seguida, desativou apenas essa contribuição para a comparação. Em cada par fora da data ou do horário, o número de pixels diferentes foi zero.

As medidas abaixo são médias de luma em uma escala de 0 a 255 no quadro após servir. O desvio padrão descreve o contraste local dentro do mesmo recorte. A posição e o tamanho de cada recorte estão no JSON. Para os moradores, o retângulo inclui parte do rosto e da roupa.

| Recorte | Luma anterior | Luma atual | Contraste anterior | Contraste atual |
| --- | ---: | ---: | ---: | ---: |
| Joana no banco | 71,31 | 119,44 | 30,87 | 52,97 |
| Dora junto ao fogão | 80,28 | 146,10 | 33,96 | 59,81 |
| Tacho | 58,67 | 78,37 | 26,40 | 33,83 |
| Brasa | 46,59 | 87,91 | 21,08 | 40,72 |

## Repetir a comparação

Na raiz do projeto, use o executável do Godot 4.7.2 na variável `$godot`. Os dois programas precisam de Python, pywin32, Pillow e NumPy. A janela, o áudio e o arquivo de progresso do teste são privados. A pasta de destino pode ficar fora do projeto.

```powershell
$d = 'docs/evidence/e8_festivais/paisagem/luz'
$out = Join-Path $env:TEMP ('caldos-' + [guid]::NewGuid())
python docs/evidence/e8_festivais/base/capturar_windows.py $godot "res://$d/luz_caldos.gd" $out
python "$d/medir_caldos.py" $out "$out/resultado"
```

