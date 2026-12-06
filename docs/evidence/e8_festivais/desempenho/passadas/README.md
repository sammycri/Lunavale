# Passadas dos moradores na chegada a uma região

**Estudo histórico anterior a BL-107.02.** A [solução integrada ao Correio](correio/README.md) preserva as dimensões originais da folha e lê cada registro de movimento sob demanda. Os dados abaixo referem-se ao primeiro experimento por direção.

O experimento e os arquivos compilados rodaram apenas em projetos temporários. A campanha integrada em BL-107.01 mantém o carregamento de arte anterior. Este estudo mede o que acontece quando um dos 19 moradores com passadas opcionais aparece no mesmo mapa da pessoa que joga.

## Motivo da pausa

O processo síncrono lê o JSON de poses inteiro, carrega a textura inteira e recupera seus pixels da placa gráfica para compor os pés do morador. Em 57 leituras na RTX 3060 Ti, a mediana de cada etapa foi 1,17 ms lendo JSON, 18,21 ms interpretando JSON, 19,36 ms carregando a textura, 4,12 ms recuperando a imagem e 5,48 ms liberando os dados. A mediana de um ciclo completo foi 49,91 ms. A entrada do personagem pela porta é o momento visível da pausa.

## Protótipo

O [gerador](build_bands.gd) converte as folhas originais em 19 recursos de leitura, com 8 direções por morador. Cada direção conserva seus dados de movimento e todos os pixels necessários para desenhá-la. O cálculo dos pés continua usando a mesma imagem em memória que alimenta a textura. O [protótipo](proposta.diff) guarda até duas direções recentes por morador ativo, libera os arquivos quando sai da região e usa a folha original quando falta um pacote. O arquivo de cada ator contém as assinaturas SHA-256 dos originais. A geração dos 19 arquivos totalizou 9.881.021 bytes. O diretório de distribuição e as regras de exportação ainda precisam ser definidos.

## Comparação

O gerador relê os recursos do disco e compara todos os dados de pose e pixels com os originais após desfazer o deslocamento de origem. Na sequência o [teste durante o movimento](band_equality.gd) faz paradas, curvas, trocas de direção, reabertura de direções descartadas e remoção de moradores. Rodou tanto [sem janela](resultados/experimental/headless/gaits.json) quanto [com renderização real](resultados/experimental/comparacao-grafica/gaits.json). Em cada execução foram 15.276 passos, 15.732 consultas de pose, 7.385 composições dos pés e 19 liberações completas, sem divergências nos pixels e deslocamentos verificados.

Na [medição isolada](resultados/experimental/art.json), a mediana para abrir o arquivo, descomprimir uma direção, criar uma textura e liberar essa página foi 3,04 ms, com p95 de 3,44 ms. O ensaio usa 456 combinações em três rodadas. O valor atribui a cada direção o custo de abertura do arquivo do morador, medido uma vez por morador e rodada. Uma mudança de direção que já esteja em memória reaproveita a página.

A [comparação da campanha](resultados/resumo.json) já inclui a melhoria de rotas em ambos os lados. Apenas a forma de carregar passadas varia. Repetimos dois pares em ordem invertida, 14 cenas, 120 passos de aquecimento e 600 quadros medidos em cada cena. A maior duração individual em 16.800 quadros por versão caiu de **61,58 para 12,14 ms**. No lago de dia a mediana dos dois máximos caiu de 59,25 para 8,03 ms. Na praça de dia caiu de 52,11 para 7,52 ms. Na pedreira de dia caiu de 60,05 para 8,34 ms. A verificação foi feita em Windows, i5-13400F, RTX 3060 Ti, 960 × 540, Godot 4.7.2. Outras configurações de aparelho e a chegada simultânea de um grupo ainda precisam ser avaliadas.

## Antes de integrar

1. Escolher o destino dos recursos gerados, criar uma rotina de reconstrução e conferir assinaturas, todas as 152 direções, a integridade dos recursos e a autorização de arte. Conservar os originais editáveis.
2. Rever o inventário de distribuição Godot para incluir os recursos novos e evitar duplicação das folhas sem consumidores. Conferir o pacote real e o acesso em plataformas que substituem os caminhos dos recursos na importação.
3. Confirmar os movimentos na campanha com vários residentes chegando e mudando de direção. Medir os picos de memória e tempo de carga nas transições para o evento, ao sair e ao voltar. Revisar falhas de recurso corrompido, ausência de direção e limpeza da área.
4. Medir o carregamento em Web e aparelhos móveis antes de generalizar os números do desktop. Preservar as funções de outras animações, moradores e NPCs essenciais.

## Reprodução

O [roteiro](estudo.py) cria duas cópias isoladas pelo [laboratório de rotas](../laboratorio.py), aplica o patch de passadas a uma delas, monta os recursos em disco temporário e executa as verificações. A opção `--gpu 2` requer Windows e pywin32 para desenhar em área de trabalho privada. O projeto precisa ter os recursos originais já importados. O teste sem essa opção fica restrito à validação sem janela e à medição de leitura em memória.

```powershell
$d = 'docs/evidence/e8_festivais/desempenho/passadas'
$exe = 'C:\caminho\Godot_console.exe'
python -X utf8 "$d/estudo.py" "$exe" --gpu 2
```
