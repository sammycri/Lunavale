# BL-033 — O Núcleo Azul

No piso 12 da prévia E3, marcas no chão levam à Raiz-Mãe. Os condutos ficam em três posições alcançáveis a pé, e seus encaixes numerados se ligam à raiz por linhas de cobre. O guardião mantém os condutos fechados. Após a vitória, o jogador pode reconectar Escuta, Retorno e Vínculo em qualquer ordem. Cada encaixe ativo acende parte do circuito e registra o progresso no Diário. Ao ligar os três, o jogador volta até a raiz e confirma a estabilização. A luz se assenta e a escadaria norte continua disponível para voltar a Pedra Clara.

[Aproximação com guardião](01_aproximacao_do_nucleo.png) · [Primeiro conduto](02_primeiro_conduto_conectado.png) · [Confirmação](03_pronto_para_escutar.png) · [Raiz estabilizada](04_raiz_estavel.png)

| Ensaio | Cobertura |
| --- | --- |
| [Percurso gráfico](nucleo_em_jogo.txt) | Entrada pelo elevador, trava do guardião e da comunidade, conexão fora da ordem numérica, recarga com um conduto, itens preservados, cancelamento, estabilização, recarga final, pagamento único do capítulo e saída norte |
| [Layout V1](amostra_dos_layouts.txt) | 4.096 amostras do piso 12. A aproximação e os três encaixes ficaram alcançáveis. Cada segmento do circuito ocupa células válidas com conexões ortogonais. |
| [Câmara Azul](regressao_camara_azul.txt) e [descida da Aurora](regressao_descida.txt) | Resgate e circuito de Clóvis, 12 pisos, travas e elevador |
| [Fatia E2](regressao_e2.txt) | Ferramentas conquistadas, abertura da mina e retorno pelo segundo piso |

O [teste de integração](../../../tests/test_e3_exteriors.gd) usa `--e3-preview --aurora-core` com progresso isolado. Ele prepara o piso 12 já alcançado e os sinais de Clóvis e da comunidade. Depois de verificar a contenção, prepara o resultado do combate para testar os condutos. O combate final pertence ao BL-038. A participação física de Rony e Clóvis segue em BL-030 e BL-028.

A [colocação](../../../scripts/aurora_core.gd) usa as células e o elenco original da instância para obter a mesma posição depois de minerar ou recarregar. A amostra usa o gerador V1 com sementes inteiras pela fórmula `amostra × 104729 − 15485863`, de 0 a 4.095. Jornadas anteriormente restauradas usam o estado estabilizado.

A arte da Raiz-Mãe foi criada com o ImageGen integrado a partir da paleta de rocha profunda. O comando de geração, as dimensões nativas e os hashes estão no registro do asset. [Sprite instalado](../../../assets/art/e4_aurora/aurora_mother_root.png) · [Proveniência e instruções completas de geração](../../../assets/art/e4_aurora/aurora_mother_root.provenance.json)

## Linha de base das arenas

O [ensaio de espaço para esquiva](linha_de_base_arenas.txt) mediu uma esquiva de 100,8 px a partir da posição original do guardião em 512 layouts de cada piso de marco. Usou a área de contato dos pés e os minérios originais. Um eixo conta quando pelo menos um de seus dois sentidos permanece livre pelo percurso inteiro. Em 41 de 1.536 casos, nenhum dos dois eixos ofereceu o curso completo a partir dessa posição. A medição é uma referência para posicionar e construir as arenas. O teste de combate precisa medir a esquiva a partir das posições do jogador e durante os ataques.
