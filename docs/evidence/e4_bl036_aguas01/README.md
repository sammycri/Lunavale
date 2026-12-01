# BL-036 — Santuário das Águas

O arco no Lago Sereno leva a uma estação de comportas depois que Clóvis desperta. A régua de Nara explica as marcas de nível. No cais oeste, o volante baixa a água e expõe o leito raso. A corrente empurra o jogador para o sul. Na ilha, abrir o retorno desacelera a corrente. Quando o jogador volta ao cais e sobe o nível, o flutuante se ergue no canal leste e liga a ilha ao viveiro. O leito oeste continua transitável com a comporta aberta.

| Momento | Captura |
| --- | --- |
| Arco no lago | [Entrada](01_entrada_no_lago.png) |
| Régua e instruções de Nara | [Leitura](02_regua_de_nara.png) |
| Água baixa e travessia no leito | [Corrente](03_corrente_no_leito.png) |
| Comporta aberta no nível baixo | [Retorno](04_retorno_com_nivel_baixo.png) |
| Nível alto e flutuante levantado | [Acesso ao viveiro](05_flutuante_erguido.png) |
| Inscrição depois da oferta | [Memória](06_memoria_do_viveiro.png) |
| Margem com a vazão restaurada | [Lago](07_retorno_ao_lago.png) |
| Reações distintas à restauração | [Iara](08_reacao_iara.png), [Nara](08_reacao_nara.png) |

Clóvis caminha entre a régua e a margem e comenta o estado dos canais. A régua, o volante e a saída ficam acessíveis no cais. A comporta trava sob pressão, preservando a volta da ilha. O viveiro recebe dois peixes comuns uma única vez. A etapa registra a memória no Diário e muda a margem do lago, com novas falas de Iara e Nara. O arco depende do despertar de Clóvis. O teste entra antes do selo das Folhas.

## Validação

O [percurso gráfico](percurso_grafico.txt) e o [percurso sem janela](percurso_sem_janela.txt) usam `--e3-preview --water-shrine` com progresso isolado. O ensaio prepara o reparo de Clóvis, o capítulo e os peixes. Ele percorre o mapa a pé, mede o deslocamento sem apertar teclas, fecha e restaura a passagem, recarrega no leito e no lado leste, tenta a oferta sem peixes, verifica o recibo único, volta ao lago e conclui o capítulo no Diário. A corrente moveu o personagem 13,43 px em 0,42 s antes do retorno e 5,20 px depois. [Teste integrado](../../../tests/test_e3_exteriors.gd)

O [teste de geometria](../../../tests/test_water_shrine_geometry.gd) confere os quatro estados, as duas direções da travessia, o acesso à saída, a borda do leito, o contato com a corrente, a trava sob pressão e a leitura de um save que já tem o selo. [Resultado](geometria.txt), [regressão do Lago Sereno](regressao_lago.txt), [regressão das Folhas](regressao_folhas.txt) e [regressão da incursão E2](regressao_e2.txt)

O Godot emitiu avisos de exportação sobre atlas existentes de animação de moradores. Esta evidência cobre a prévia local no editor e a execução sem janela. A validação multiplataforma segue na E6.

## Arte

O piso de cantaria úmida, o flutuante e o viveiro foram produzidos com o ImageGen integrado e importados pelo Godot. O flutuante ocupa quatro células por uma. O contorno e a base de colisão compartilham o mesmo retângulo. [Piso e prompt](../../../assets/art/e4_waters/waters_lockstone.provenance.json), [flutuante e prompt](../../../assets/art/e4_waters/waters_pontoon.provenance.json), [viveiro e prompt](../../../assets/art/e4_waters/waters_nursery.provenance.json)
