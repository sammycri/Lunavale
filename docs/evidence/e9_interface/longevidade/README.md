# Conviver com a interface por dois anos de Lunavale

[Resultados das duas partidas](RESULTADOS.md) · [Registros e contadores](registro/resumo.json)

Voltar do mapa e encontrar a mesma moeda na bolsa é tão importante quanto conseguir ler o nome de um caminho. Este ensaio abre a campanha inteira em uma área de trabalho privada, com imagem renderizada e progresso temporário. Percorre oito estações de 14 dias. A cada manhã depois da primeira, a pessoa simulada abre a pausa, visita mochila, diário, carta e opções, entra nos comandos e na acessibilidade, refaz o caminho e volta ao mundo. Verifica se o relógio e o dinheiro se mantiveram durante a consulta. O restante da partida segue o [roteiro sazonal da E8](../../e8_festivais/longevidade/README.md), com 111 noites e 18 visitas a eventos.

| Partida | Aplicação | O que muda |
| --- | --- | --- |
| Referência | Interface da E8 com correção do congelamento | Consulta diária por teclado. A correção permite comparar a UI com o mesmo preparo de paisagem. |
| Atual | Cópia fiel da campanha normal da E9 | A cada manhã alterna toque e direcional nas telas. O direcional percorre os vizinhos que o próprio Godot escolhe. Quatro formatos horizontais, recortes e leitura ampliada variam durante a sessão. Movimento e eventos no mundo seguem o roteiro de teclado. |

O [circuito](circuito.gd) usa a pausa e as ações públicas. A [variante](dispositivos.gd) envia sinais de controle e toque à janela. Estes são comandos simulados. As [provas de distribuição](../portatil/) cobrem separadamente sistemas e dispositivos disponíveis. Uma série rápida em cópia provisória verifica o roteiro. Para a prova de equivalência de estados usamos a simulação acelerada nas duas versões. O modo opcional `--cadence` desenha um quadro para cada passo da simulação, com alvo de 30 Hz. Uma [sessão anterior nessa cadência](registro/referencia-parcial.jsonl.gz) foi encerrada no dia 69, após 163.403 quadros, quando o responsável esclareceu o critério de conclusão. O registro é parcial e fica fora da comparação final. O teste do congelamento e os percursos locais de interação avaliam o movimento na cadência de jogo. Há esperas, transições e diferenças de ritmo do computador. A duração real vem do relógio monotônico. O custo de uma ação completa inclui os quadros aguardados pelo piloto. Os tempos específicos de montagem das páginas vêm das provas de cada componente.

[Apurar as viagens](apurar.py) confere os registros da aplicação, todos os passes matinais e os erros da engine. Compara o resultado de cada visita, gastos, ganhos, dinheiro final, obras e eventos tradicionais. A quantidade de entradas pode variar por dispositivo. Preserve as sequências de quadros e menus para investigar extremos. O [roteiro de reprodução](sequencia.py) recebe dois projetos preparados, verifica a cópia pública, executa as duas variantes e compara as consequências. A prova de [manipulação de itens](../mochila/RESULTADOS.md) mede as transferências separadamente. A [prova de trocas](trocas.gd) substitui páginas em intervalos curtos, inclusive no mesmo quadro, para detectar seleções adiadas, controles liberados e crescimento de recursos.

## Repetir a prova de uma versão

Na raiz de um projeto importado, prepare uma pasta vazia fora do projeto. Defina `$saida` como a pasta externa e `$godot` como o executável 4.7.2. O lançador privado exige Windows, Python 3.11+ e pywin32. Cada execução recebe um perfil novo. Reserve espaço para uma cópia da aplicação e tempo para percorrer os 112 dias. A referência histórica requer os arquivos da versão anterior. A série pública isolada pode ser repetida diretamente.

```powershell
$projeto = (Get-Location).Path
$rotas = 'docs/evidence/e9_interface/longevidade'
$antigo = 'docs/evidence/e8_festivais'
python -X utf8 "$antigo/longevidade/preparar.py" "$saida/integrada"
New-Item -ItemType Directory "$saida/integrada/$rotas" -Force
Copy-Item "$rotas/circuito.gd","$rotas/dispositivos.gd" "$saida/integrada/$rotas/"
Push-Location "$saida/integrada"
try {
    python -X utf8 "$projeto/$antigo/base/capturar_windows.py" --timeout 18000 "$godot" "res://$rotas/circuito.gd" "$saida/publica" --photos
} finally {
    Pop-Location
}
python -X utf8 "$rotas/apurar.py" "$saida/resultado" "publica=$saida/publica"
```

Para o segundo percurso, use `dispositivos.gd` e uma nova pasta de saída. Os indicadores de tempo da máquina local descrevem esta configuração. Janelas de teste concorrentes podem afetar os extremos. Os dados de memória estática e de texturas vêm dos contadores da engine e têm escopos diferentes. A avaliação em aparelhos de menor capacidade continua separada.
