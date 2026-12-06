# Passeio pelas festas

Escolha uma parada do roteiro ilustrado para chegar a pé diante da atividade, no horário de abertura. A festa usa os mesmos moradores, horários, atividades e preços da campanha. O passeio começa com seus próprios 140 ouros. Ele deixa que se visite a mesma festa em mais de um ano, sem avançar o relógio da sua história pessoal.

![Escolha do Correio de Volta na primeira parada do roteiro](seletor.png)

## Abrir e voltar

Use a pasta principal do jogo e a Godot 4.7.2. No Windows, abra o PowerShell.

```powershell
./tools/play.ps1 -FestivalTour todos
```

No Linux, use o terminal. Em uma cópia recém-baixada, faça a importação inicial do projeto com `godot --headless --editor --path . --import`. Caso o programa tenha outro nome, defina `GODOT_BIN` com o caminho do executável.

```bash
bash tools/festival.sh todos
```

**Anterior** e **Próxima** percorrem o calendário. **Escolher** abre a parada e **Visitar** prepara a chegada. A tecla de interação da sua configuração abre a atividade diante do personagem. O percurso também permite conversar, comprar na banca quando houver, voltar para casa, dormir ou explorar normalmente. Na Noite das Luzes, Iara já separou uma vara para a visita. Nos outros passeios, os moradores oferecem as ferramentas pelo percurso habitual.

Para escolher outra festa durante a visita, abra a pausa e volte ao menu principal. O jogo guarda o passeio antes de mostrar o roteiro. Para voltar à campanha pessoal, feche a janela do passeio e abra o jogo como de costume com `./tools/play.ps1` no Windows ou `godot --path . res://scenes/release.tscn` no Linux. O título da janela do passeio identifica o modo e a festa escolhida.

## Paradas

Troque `todos` pelo identificador para abrir direto na ficha de uma parada, por exemplo `./tools/play.ps1 -FestivalTour post` ou `bash tools/festival.sh post`. O roteiro só apresenta as datas já liberadas na versão instalada.

| Data | Horário | Identificador | Festa e primeira interação |
| --- | --- | --- | --- |
| Primavera, dia 4 | 10h–16h | `post` | **Correio de Volta**. Separe as cartas na praça e assine seu postal. A escrivaninha fica do outro lado da rua. |
| Primavera, dia 7 | 9h30–13h | `return_fair` | **Feira do Retorno**. Leve cada cesta da mesa de distribuição à banca que traz o nome da colheita. |
| Primavera, dia 13 | 9h–15h | `linen` | **Varal das Estampas**. Escolha as folhas para imprimir no linho do viveiro de Verdelume. |
| Verão, dia 5 | 13h–18h | `boats` | **Barquinhos do Remanso**. Solte o barco na margem e ajuste a vela com o vento. |
| Verão, dia 9 | 17h–22h | `light_night` | **Noite das Luzes**. Acenda a primeira lanterna e pesque no reflexo ao fim do píer. |
| Outono, dia 5 | 15h–20h | `stones` | **Cantoria da Pedreira**. Escute as lajes, responda à cantoria e componha uma frase com uma pausa. |
| Outono, dia 11 | 16h–21h | `marsh_vigil` | **Vigília do Brejo**. Abra o caderno e observe os insetos em três pontos da passarela. |
| Inverno, dia 4 | 16h–21h | `broth` | **Noite dos Caldos**. Escolha a louça, a porção e a cobertura de cada vizinho do brejo. |
| Inverno, dia 13 | 9h–13h30 | `root_celebration` | **Celebração das Raízes**. Pegue as mudas na praça e plante nos três viveiros ao redor do poço. |

Correio, Varal, Barquinhos, Cantoria e Caldos têm uma banca separada da mesa de atividades. A peça para a estante custa 48 ouros uma vez por festa. O alimento custa 24 ouros, com três unidades por edição. A obra que você cria é gratuita. Confira-a no expositor público ou na estante de casa. A compra da peça fica visível na coleção de casa. Os quatro encontros tradicionais entregam seus prêmios ao concluir a tarefa.

## Voltar no ano seguinte

1. Volte ao menu principal pelo menu de pausa para guardar o passeio.
2. Na ficha da mesma festa, entre em **Visitas**. Se houver vários arquivos, **Outra visita** percorre a lista e **Escolher** abre as opções daquele arquivo.
3. **Retomar** abre exatamente onde parou. **Próxima edição** cria um arquivo novo a partir da visita escolhida, avança até a próxima ocorrência daquela data e preserva a carteira, as obras e as compras permanentes. O arquivo anterior continua disponível. **Novo passeio** começa outra visita do ano 1.

Os dias avançam com o mesmo calendário de sono da campanha, inclusive as entregas semanais. O passeio não introduz personagens antes dos seus encontros na história. A cópia de uma visita conserva os passos de história que a pessoa realmente fez. Cada festa tem sua própria lista de visitas.

## Arquivos e verificação

O lançador reserva uma pasta em `%LOCALAPPDATA%\Lunavale\Passeios` no Windows e em `${XDG_DATA_HOME:-$HOME/.local/share}/Lunavale/Passeios` no Linux. Dentro dela a Godot cria sua estrutura habitual de dados. A subpasta `passeios` contém as opções do roteiro e os arquivos numerados por festa. A mudança de pasta vale apenas para o processo do passeio. O jogo recusa iniciar essa cena fora do perfil separado. Uma visita nova aparece na lista depois da gravação completa. A preparação de uma edição futura copia o arquivo e a reserva da visita anterior antes de avançar o calendário.

A prova `tests/test_festival_tour.gd` percorreu as nove paradas com o teclado em Windows com janela gráfica privada e Linux com a Godot nativa em WSL, sem janela. Cada execução fez 266 verificações. Conferiu aproximação em chão livre, atividade correta, hora e data, interação, compra da peça nas cinco bancas, chegada no ano 2, retomada do primeiro arquivo e preservação de ambas as cópias. Conferiu as assinaturas SHA-256 do progresso e das opções de uma campanha criada para o teste. A prova da seleção e da viagem inclui entradas de teclado. A prova de cópia solicita a compra pela função de transação, enquanto as [jornadas nas bancas](../integracao/temporadas/README.md) compram pelo próprio menu do jogo. A execução foi repetida em ambos os sistemas com as nove datas publicadas no calendário normal. Os comandos de lançamento de Windows e Linux foram verificados com a Godot real em modo sem janela e pastas temporárias.

A prova só começa em uma pasta de dados de ensaio vazia. Exemplo para reprodução no Linux, na pasta principal do projeto.

```bash
d=$(mktemp -d)
XDG_DATA_HOME="$d" LUNAVALE_E8_PROFILE="$d" godot --headless --fixed-fps 60 --path . --script res://tests/test_festival_tour.gd
```

Para atualizar as fotos do roteiro depois de editar as praças, use `--photos` nos argumentos da prova com renderização gráfica e `LUNAVALE_E8_OUTPUT` apontando para uma pasta separada. Revise as imagens antes de substituir as de `tools/festival_tour/postcards/`.
