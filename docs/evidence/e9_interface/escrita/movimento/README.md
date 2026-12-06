# Quem está falando

[Voltar ao caderno](../README.md) · [Quadros medidos](registro/resumo.json) · [Conferência de cada interlocutor](registro/gestos.json)

As cinco folhas reproduzem o componente de retrato da conversa, com as poses na ordem e na duração definidas pelo jogo. Na partida, o gesto acontece uma vez e termina com o rosto em repouso. Estas amostras reiniciam para facilitar a revisão.

| Moradores | Gestos |
| --- | --- |
| Célia, Bento e Iara | [Fruto, muda, saudação, escuta e empréstimo](registro/folha-1.webp) |
| Nilo, Dora, Amélia, Lia e Téo | [Sementes, cozinha, registros, rede, caderno e observação](registro/folha-2.webp) |
| Otávio, Mara, Rui, Nara e Gaspar | [Pedras, frete, fios e nós](registro/folha-3.webp) |
| Sora, Ema, Davi, Rony, Joana e Flora | [Água, tecido, madeira, patrulha, ervas e flores](registro/folha-4.webp) |
| Caio, Sol, Inês, Clóvis e Baltazar | [Favo, carta, sementes, despertar e selo](registro/folha-5.webp) |

## O que o ensaio mudou

O primeiro [levantamento](levantamento.json) consultou todas as chaves de retrato que cada pessoa podia resolver. As folhas de arte da E3 agruparam vários interlocutores por local. Dora e Téo dividiam um arquivo, por exemplo. As falas escritas já selecionavam a concha de Dora e a observação de Téo. A consulta direta também aceitava a observação para Dora, fazendo aparecer [o rosto errado](antes.webp). Isso era um risco ao escrever novas falas.

A [tabela de gestos](../../../../../scripts/e3_resident_campaign.gd) agora atribui a cada residente o trecho próprio quando divide o arquivo com outra pessoa. Para um gesto ausente, o encontro mostra o retrato da pessoa em repouso. As duas expressões de Célia na festa também entram na prova. A lista passou de 47 combinações possíveis para 29 pertencentes aos 24 moradores. Nenhum gesto usado nas falas foi removido. A comparação dos pixels capturou 91 quadros, com mudança visível em todas as 62 transições consecutivas. A pose de escuta de Iara é fixa. Cada uma das outras 28 sequências tem movimento. O exercício por pessoa passou com 4.213 verificações em 298 encontros depois da correção.

A outra correção veio do teste de redução de movimento. O retrato recebia uma pose estável, mas a entrada na árvore da Godot voltava a ativar seu processamento. A [moldura](../../../../../scripts/interface/escrita/photograph.gd) agora inicia o gesto depois de montar o retrato. A versão reduzida abre diretamente na última pose e permanece sem processamento. O exercício cobre essa preferência e a sequência comum, o foco e a escolha da borda do balão em relação ao personagem.

## Como revisar uma alteração

[gravar.gd](gravar.gd) abre a cena no ambiente privado, reúne os retratos do próprio jogo em pequenos grupos e acompanha o componente ativo. A captura ocorre depois do desenho do quadro, na primeira aparição de cada pose. A velocidade de simulação durante a coleta é de um quarto do normal para dar tempo à leitura dos pixels. [montar.py](montar.py) distribui os recortes pelas folhas, restaura o tempo definido no jogo, acrescenta uma pausa de 450 ms antes de repetir e confere os pixels alterados. A verificação de identidade usa a sequência completa de pixels do interior da moldura. Continue conferindo visualmente o rosto e o ofício, pois o fundo por si só já pode distinguir duas imagens.

```powershell
$m = 'docs/evidence/e9_interface/escrita/movimento'
$privado = 'docs/evidence/e8_festivais/base/capturar_windows.py'
$saida = Join-Path $env:TEMP ('lunavale-rostos-' + [guid]::NewGuid().ToString())
python $privado $Godot "res://$m/gravar.gd" $saida
python "$m/montar.py" $saida "$saida/registro"
```

O primeiro comando usa a campanha após a ativação. Para o estudo, acrescente `--study` ao final dele. O conjunto acima foi registrado na candidata. A montagem serve para revisar silhueta, identidade e legibilidade em movimento. Os percursos do [caderno](../README.md) exercitam os mesmos componentes dentro das conversas no mundo.
