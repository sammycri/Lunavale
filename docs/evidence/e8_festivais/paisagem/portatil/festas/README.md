# Da banca à estante em três plataformas

A feira de primavera revelou uma falha de interação no limite oeste da praça. Em uma tela horizontal de 1040×450, o centro da mesa de triagem ficava atrás de Correr. Tocar o malote ativava a corrida. O botão passou para a margem segura à esquerda, acima do direcional, mantendo seu raio. A [posição anterior](cenas/antes.webp) e a [posição atual](cenas/depois.webp) mostram a mudança. A busca da bancada agora funciona por toque direto no objeto e por interação com o controle. A prova do adaptador inclui o ponto afetado e a separação dos controles após redimensionar.

## As cinco visitas em imagens

As pranchas usam os painéis completos, no seu tamanho lógico. A coluna esquerda foi filmada no Android emulado, com toque em 640×360. A direita vem do Chrome com controle em 1040×450. Abra uma prancha para ler as etiquetas, a descrição da peça, o alimento, a decisão do visitante, o trabalho pronto e o recibo.

| Data | Evento e prancha | Peça da banca | Comida | Lembrança da atividade |
| --- | --- | --- | --- | --- |
| 4 da primavera | [Correio de Volta](cenas/post.webp) | Papel das andorinhas | Biscoito de selo | Postal do coreto ao contrário |
| 13 da primavera | [Varal das Estampas](cenas/linen.webp) | Pregador de madeira de poda | Broinha de erva-doce | Faixa de linho estampada |
| 5 do verão | [Barquinhos do Remanso](cenas/boats.webp) | Flâmula de duas pontas | Bolinho da margem | Casco de bolso |
| 5 do outono | [Cantoria da Pedreira](cenas/stones.webp) | Sino da oficina | Pão da laje | Lasca de canto |
| 4 do inverno | [Noite dos Caldos](cenas/broth.webp) | Descanso trançado | Caldo da passarela | Caneca com alça de vime |

## O que o jogo fez

Cada visita partiu de uma nova campanha isolada. O roteiro avançou dias com o procedimento do calendário, preparou o horário de abertura e posicionou o personagem num local caminhável junto à banca e à atividade. A partir desses pontos, todas as escolhas passaram pelo caminho de entrada normal do jogo. Os toques foram enviados ao próprio objeto no cenário e às áreas interativas da mesa. Para o controle, o roteiro moveu o foco com o direcional e confirmou com A. Nenhum resultado de minijogo foi predefinido. As compras debitaram 48 e 24 ouros. A peça saiu da oferta, o estoque de comida caiu em uma unidade e a mochila recebeu o alimento. O roteiro voltou a conferir o trabalho, a peça da casa e a comida depois de salvar e carregar.

O carteiro separou seis cartas e escolheu uma marca. No varal, o visitante escolheu duas folhas e as posições na matriz, fez a impressão e abriu a dobra. No lago, ajustou a vela acompanhando vento e corrente e alcançou todas as boias sem encalhar. Na pedreira, ouviu e respondeu aos quatro tempos, escolheu a pausa e compôs a resposta. No brejo, conferiu o pedido dos três vizinhos, mediu o caldo e serviu a última porção a Joana. A verificação de texto examina se cada linha cabe na área de cada painel filmado.

| Execução | Visitas | Verificações | Imagens | Ambiente |
| --- | ---: | ---: | ---: | --- |
| [Windows](windows.json) | 20 | 3.301 | 61 | Godot 4.7.2, RTX 3060 Ti |
| [Chrome](web.json) | 20 | 3.301 | 61 | Pacote Web, ANGLE sobre D3D11 |
| [Android](android.json) | 20 | 3.301 | 61 | APK de diagnóstico, AOSP API 35, KVM e SwiftShader |
| [Windows, acessibilidade](acessibilidade.json) | 20 | 3.561 | 61 | Fonte ampliada, alto contraste e movimento reduzido |
| [Windows, 480×270](mini.json) | 10 | 1.780 | 30 | Mesmas opções de acessibilidade em janela menor |

As 20 visitas de cada grade completa cobrem duas larguras × duas formas de entrada × cinco festas. O roteiro produziu 624 pares de pressão e liberação, além de 6.528 passos de jogo de 1/30 s por grade. Nos conjuntos extras de acessibilidade também mediu a largura das legendas dos botões. O [recibo em 480×270](cenas/mini.webp) conserva as duas linhas de Joana. Nenhuma verificação falhou. A campanha legada de toque passou com 86 verificações e 192 eventos, incluindo o pedido de pular o filme e a confirmação por toque. O teste específico dos controles passou em 230 verificações com 200 eventos simulados de toque ou mouse, incluindo a distribuição em 1040 × 450.

Os registros de resultado das 20 visitas coincidiram entre as três plataformas. A [comparação dos desenhos](comparacao.json) mede os 15.206.400 pixels dos 60 painéis de cada grade em relação ao Windows. No Chrome, 97,42% foram idênticos e 99,97% ficaram a seis unidades ou menos em cada canal RGB. No Android, foram 91,74% idênticos e 95,55% até seis unidades. As dimensões e os controles se mantiveram. Há variação de rasterização, transparência e instantes de animação nas imagens. A verificação de conteúdo, saldo, estoque e progresso não depende dessa tolerância.

As entradas foram eventos gerados na janela do motor. O ensaio não mede ergonomia de dedos, latência de controles físicos, taxa de quadros de um celular ou descoberta espontânea. O tamanho lógico do quadro foi imposto pela prova para manter as comparações consistentes. Um primeiro lote Android com duas CPUs virtuais expirou durante a captura. O lote arquivado usou quatro CPUs virtuais, uma instância privada sem janela nem áudio e prazo maior. Todas as instâncias de teste foram encerradas.

## Como repetir

Siga a [preparação portátil](../README.md), fornecendo `--probe festivals` a `montar.py`. O [roteiro](visita.gd) fica apenas na cópia. No desktop também é possível executar [abrir.gd](abrir.gd) pelo [capturador privado](../../../base/capturar_windows.py) e usar `--accessible` ou `--accessible --small`. Os adaptadores do Chrome e do Android guardam as imagens e o JSON. Para as pranchas e a conferência de resultados, execute `python auditar.py SAIDA WINDOWS CHROME ANDROID` na pasta deste caderno, com as três pastas de capturas. O arquivo de comparação inclui a assinatura de cada PNG original.
