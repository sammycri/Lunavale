# Arquivo de Amélia na prévia da E3

Nono lote do BL-024. Em `./tools/play.ps1 -E3Preview`, siga da praça de Lunavale para sudoeste pela alameda junto à placa do arquivo. A soleira leva à sala de consulta. A fachada tem um selo de latão. A mesa de leitura, a estante de inventários e o piso sob a mesa dão ao arquivo o aspecto de um lugar em uso.

O livro de registros abre pela mesa. A ata da praça está disponível desde a chegada. Depois de ouvir Clóvis sobre o pacto dos zeladores, o jogador pode consultar a página preservada por Amélia. O encontro com Clóvis continua sendo a origem da revelação. Amélia alterna mesa e estante, sai para ler na praça e fica no arquivo quando chove. [Planta e rotina](../../../scripts/e3_amelia_archive.gd) · [Fachada](../../../assets/art/e3_lunavale/amelia_archive_front.geometry.json) · [Mesa](../../../assets/art/e3_lunavale/amelia_reading_desk.source.json) · [Estante](../../../assets/art/e3_lunavale/amelia_record_shelf.source.json)

| Captura | Verificação |
| --- | --- |
| [Fachada](01_fachada.png) | Alameda, placa e entrada do arquivo. |
| [Contorno da mesa](02_contorno_da_mesa.png) | O corredor atrás da mesa fica livre. |
| [Ata da praça](03_ata_da_praca.png) | O livro apresenta o registro público na primeira visita. |
| [Arquivo na chuva](04_arquivo_na_chuva.png) | Amélia retorna à mesa no horário em que lia na praça. |
| [Pacto](05_pacto.png) | A página complementar fica disponível depois da conversa com Clóvis e da recarga. |

O teste partiu da tela de título, atravessou o batente pelo movimento do jogador e conversou com Amélia. A primeira consulta não revelou a linhagem. O ensaio observou a saída de Amélia, a chegada dela à praça e o retorno físico na chuva do quarto dia. Preparou no progresso isolado o reparo de Clóvis e os três santuários, seguiu a pé para Pedra Clara e abriu a conversa que revela o pacto. A leitura complementar ocorreu após salvar e voltar ao mesmo interior. As duas consultas deixaram o capítulo corrente no diário no mesmo estado. [Teste com `--amelia`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)

No jogo normal, o controlador histórico foi derrotado após o quinto capítulo. O ensaio de campanha da validação E2 foi repetido em uma cópia temporária com o hash do Main local e log separado. Esse ensaio usa entradas de teclado no combate e passou os 18 capítulos, os 12 pisos da Aurora, o primeiro piso do Abismo e a recarga pela tela de título. [Log da campanha com os controles atuais](campanha_controles_atuais.txt)
