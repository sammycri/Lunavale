# Regressões de campanha da E9

A referência é a [seleção final da E8](../../e8_festivais/entrega/regressoes/final.json). A pergunta é se os percursos anteriores continuam funcionando com a interface nova habilitada na campanha normal. Os 54 roteiros são os mesmos da E8, conferidos pelo resumo SHA-256 de cada arquivo. Um deles abre e retoma seis perfis, o que leva o total a 65 execuções. O [resultado final](final.json) identifica a tentativa aceita em cada caso. O [primeiro resultado completo](inicial.json) e as [mensagens de todas as tentativas](mensagens.json.gz) preservam o histórico.

## O que entrou no lote

| Conjunto | Execuções | O que pode deixar de funcionar se a interface mudar |
|---|---:|---|
| Continuidade da E7 | 30 | Abertura, carta, conversas, comércio, lavoura, exploração, ferramentas, pesca, recompensas e navegação entre a superfície e as minas. |
| Perfis da E7 | 12 | Seis sessões abertas pela tela de título, com progresso e preferências separados. Depois de criar os perfis, a sequência de retorno usa **Continuar** na ordem inversa. |
| Festas | 16 | Carta do circuito, agendas, atividade, áudio, banca, custos, inventário, recordações e retorno à rotina. |
| Paisagem | 6 | Terreno, vegetação, mobília das casas, luz, materiais da mina e santuários. |
| Navegação da E5 | 1 | A malha usada para procurar caminhos é comparada com a avaliação direta das posições. |

## Ordem de execução

O primeiro processo começou em 06/12/2026 às 03h02 UTC, na versão normal. Recebeu os 53 nomes simples da seleção anterior. As doze linhas de perfis do relatório da E8 contêm o nome da sessão e o índice da execução. O executor recebe o arquivo original `test_e7_playtest_slots.gd` e monta essa sequência. A lista inicial omitiu esse arquivo. Às 03h23 UTC, um segundo processo executou o roteiro em uma pasta própria. Criou campanha A, B, C, vida livre, descoberta e fatia. As seis retomadas confirmaram o marcador gravado e a preferência de música de cada sessão. O [roteiro de repetição](repetir.py) já converte os nomes do relatório para o nome do arquivo de teste.

O primeiro conjunto aprovou 64 dos 65 percursos. A exceção foi a medição de CPU da clareira da figueira na primavera. O mesmo executável e o mesmo teste fizeram uma segunda passagem às 03h29 UTC, depois de encerrar as provas dos perfis e com menos processos de jogo concorrentes. **Ao fim das 66 tentativas, os 65 percursos têm uma execução aprovada, sem avisos nem recursos retidos.** Nenhum comportamento, teste ou limite foi alterado para a repetição.

| Clareira da figueira | Primeiro lote | Repetição | Critério |
|---|---:|---:|---|
| Primavera, dia 1 | 17,100 ms | 3,995 ms | Percentil 95 abaixo de 16,667 ms |
| Neve, dia 55 | 12,334 ms | 4,422 ms | Percentil 95 abaixo de 16,667 ms |

Cada passagem mede o tempo de CPU em 1.086 passos da simulação por estação. O percentil 95 descreve o tempo dentro do qual ficaram aproximadamente 95% desses passos. O desempenho foi sensível às condições da medição. A diferença entre as duas tentativas, por si só, não permite atribuir a primeira falha a um processo específico. As linhas completas de ambas acompanham o registro.

O [registro](registrar.py) exige coincidência entre a lista da E8, as assinaturas dos testes e as 65 linhas reunidas. As mensagens de cada execução são lidas por inteiro para detectar erros, avisos e recursos retidos. O arquivo comprimido agrupa as saídas por tentativa. O resumo guarda duração, versão do Godot, lote, código de saída e mensagem final. Os perfis usados na execução são temporários. Nenhum progresso, preferência ou arquivo pessoal é arquivado aqui.

## Alcance e limites

Esta bateria roda no Windows com Godot 4.7.2 oficial, sem janela e com saída de áudio simulada. O tempo de CPU da clareira mede passos do jogo, separados da apresentação gráfica. Cada percurso tem limite de 260 segundos. As medições variam com a carga do computador. Esta seleção cobre o contrato de regressão da E8. As provas visuais, de dispositivos, das campanhas longas e da investigação de congelamento ficam nas [respectivas frentes da E9](../README.md). As observações de pessoas jogando e os dispositivos físicos seguem o [backlog](../../../21_backlog_producao.md).

## Repetir na versão atual

Na raiz do projeto, defina `$godot` com o caminho do executável de console. Escolha uma pasta nova fora do projeto. O lote usa o [executor da E8](../../e8_festivais/entrega/campanha.py), cria um perfil temporário por roteiro e conserva uma mesma pasta temporária para as doze etapas do teste de perfis. Se um caso falhar, preserve o primeiro resultado e examine a saída correspondente. É possível repetir os casos reprovados em outra pasta. Para medir desempenho, prefira um período com pouca carga concorrente.

```powershell
$provas = "docs/evidence/e9_interface/regressoes"
$local = Join-Path $env:TEMP ([Guid]::NewGuid().ToString())
python "$provas/repetir.py" $godot "$local/primeiro"
python "$provas/repetir.py" $godot "$local/segunda" --rever "$local/primeiro/campanha.json"
```

Se os 65 casos passarem de primeira, a segunda chamada informa que não há casos pendentes. Para arquivar, o comando abaixo aceita um ou mais lotes iniciais complementares e uma ou mais repetições. Omita `--repeticao` quando não houve repetição.

```powershell
python "$provas/registrar.py" "$local/registro" --lote "$local/primeiro" --repeticao "$local/segunda"
```
