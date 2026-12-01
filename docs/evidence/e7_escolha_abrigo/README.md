# Acolher Lume na Casa das Marés

Ao chegar ao Brejo Manso com madeira e peixe, o jogador encontrava uma instrução para investigar o guardião do piso 4 mesmo já tendo vencido o combate. Depois do reparo, o cabeçalho ainda apresentava Lume como um animal à espera e o anúncio da recompensa cobria o rodapé. A porta agora acompanha a investigação, mostra os materiais que o jogador carrega e apresenta o selo da casa na própria conversa de acolhimento. [Oferta anterior](antes/01-oferta-apos-soltar-A.png) · [Recompensa anterior](antes/03-acolhido.png)

| Quando a personagem chegou | O que encontrou no batente |
| --- | --- |
| Dia 2, antes da investigação | A porta está trancada e Ema guarda a chave. A pista sobre o quarto piso aparece mais tarde, quando a investigação chega à Aurora. [Captura](dia-02-porta.png) · [Registro](visita-dia-02.json) |
| Dia 6, investigação em andamento | A personagem recebe a pista do quarto piso. Ainda pode sair e continuar explorando. [Captura](dia-06-porta.png) · [Registro](visita-dia-06.json) |
| Dia 8, guardião vencido | A primeira visita mostra os dois materiais em falta e o reparo indisponível. Na volta, a mochila contém seis madeiras e dois peixes. Os dois botões cabem na tela. [Primeira visita](dia-08-porta.png) · [Volta com materiais](01-oferta-apos-soltar-A.png) |
| Após acolher | O texto identifica o selo encontrado. A opção de entrar na casa substitui o reparo. [Captura](03-acolhido.png) |

Na visita com materiais, manter E pressionado, soltar A do controle e sustentar o botão do mouse conservaram a oferta e o inventário. Arrastar o ponteiro para fora antes de soltar também preservou a escolha. Esc, B e **Continuar explorando** permitiram sair e voltar. Um novo acionamento de **Reparar o abrigo e acolher Lume** gastou seis madeiras e um peixe e concedeu um selo. Ao reler o save, havia um peixe, um selo e o vínculo com Lume no mesmo capítulo. [Arraste cancelado](02-escolha-cancelada.png) · [Quantidades por gesto](teclado-controle-ponteiro.json)

As três visitas partiram do título em perfis independentes, cada um com uma manhã da [partida de vinte dias](../e7_comparativo_20_dias/lunavale/partida-validada.zip). O [roteiro](rodada.gd) confere o SHA-256 antes de carregar. Na rodada do dia 8, a personagem chegou ao abrigo sem recursos, buscou madeira, pescou no cais e voltou a pé. O roteiro envia entradas à Godot em uma tela privada e consulta a geometria para caminhar. A descoberta espontânea da casa permanece no escopo dos playtests com pessoas.

O mesmo percurso do dia 8 passou em 640 × 360 com a interface de toque. O teste conferiu as dimensões da imagem e os limites dos dois botões dentro do painel. A captura mostra a orientação de toque no rodapé. [Escolher em tela compacta](oferta-640.png) · [Receber o selo](selo-640.png)

Para reproduzir no Linux, execute a partir da pasta do projeto. Cada chamada usa um perfil temporário próprio. Troque `--dia-08` por `--dia-02` ou `--dia-06` para visitar a porta nos capítulos anteriores. Uma sessão gráfica pode registrar os quadros com `LUNAVALE_LUME_PHOTOS` apontando para uma pasta de saída. O argumento adicional `--compacto` seleciona a tela de 640 × 360.

```sh
perfil=$(mktemp -d)
XDG_DATA_HOME="$perfil" XDG_CONFIG_HOME="$perfil/config" XDG_CACHE_HOME="$perfil/cache" \
  LUNAVALE_LUME_PROFILE="$perfil" godot --headless --path . \
  --script res://docs/evidence/e7_escolha_abrigo/rodada.gd -- --dia-08
```
