# BL-025 — Joana e Amélia

Na prévia E3, Joana amarra um feixe de ervas no posto do Brejo Manso. A conversa sobre **Aromas do caminho** muda com o estado do pedido. O jogador aceita por escolha própria e precisa voltar com as cinco ervas para receber 150 ouros. A entrega e o caderno conservam o resultado após a recarga.

No arquivo de Lunavale, Amélia vira a página do livro de registros. O primeiro diálogo dá acesso à ata pública. O pacto fica disponível na leitura após a conversa com Clóvis. Os dois moradores têm repouso, partida, caminhada e parada nas oito direções.

## Capturas no Godot

| Morador | Caminhada | Trabalho | Conversa |
| --- | --- | --- | --- |
| Joana | [Oito direções](joana_oito_vistas.png) | [Feixe de ervas](joana_ervas.gif) | [Oferta](joana_conversa.gif) |
| Amélia | [Oito direções](amelia_oito_vistas.png) | [Virada de página](amelia_leitura.gif) | [Livro](amelia_conversa.gif) |

[Entrega às mãos de Joana](joana_03_entrega.png) · [Turno na chuva](joana_06_chuva_no_posto.png) · [Ata pública](amelia_03_ata_da_praca.png) · [Leitura após a revelação](amelia_05_pacto.png)

As pranchas e os GIFs usam recortes da prévia renderizada no Godot Compatibility a 960 × 540, ampliados com filtro de vizinho mais próximo. Os GIFs usam a cadência do atlas com pausa final no retrato para leitura.

## Verificações

| Percurso | Resultado |
| --- | --- |
| [Posto comunitário](posto_grafico.txt) | Gesto no posto, oferta, coleta, entrega, recarga, visita e retorno na chuva |
| [Arquivo](arquivo_grafico.txt) | Gesto, ata pública, percurso por Clóvis, volta na chuva e leitura do pacto depois da recarga |
| [Quarto de Joana](joana_moradia.txt) e [casa de Amélia](amelia_moradia.txt) | Travessia da rotina e persistência no interior |
| [Cozinha de Dora](cozinha.txt), [Escola Comunitária](escola.txt) e [apiário](apiario.txt) | Regressões de marcha, ocupação e conversa |

Os dois testes gráficos passaram 48 trechos retos e 42 curvas a 30, 60 e 144 Hz, com retomada após parada curta. Após corrigir o tratamento da oclusão do sapato pelo vestido, o pé de apoio que permaneceu visível variou até 1 px nas curvas de Amélia. Em alguns quadros, a roupa encobre a sola. A auditoria de transparência registrou esses casos sem encontrar fragmentos soltos maiores que dois pixels na marcha. [Auditoria dos recortes](recortes.txt)

Para reproduzir, execute `./tools/play.ps1 -E3Preview`. Os percursos automatizados usam `tests/test_e3_exteriors.gd` com `-- --e3-preview --joana` ou `-- --e3-preview --amelia`, em diretório de progresso temporário. Os modos `--joana-home`, `--amelia-home`, `--dora`, `--school` e `--apiary` cobrem as regressões.

[Fontes e hashes](../../../assets/art/e3_joana_amelia/provenance.json) · [Composição dos ciclos](../../../tools/compose_joana_amelia_preview.py) · [Composição dos retratos](../../../tools/compose_resident_dialogues.py)

