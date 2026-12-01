# SW7 â€” revisÃ£o temporal independente

**FavorÃ¡vel somente Ã  candidata executada** `assets/art/motion_v5/stop_southwest/run7_controller_pack01/candidate.json`, SHA256 `9383c885b64a3e4c52e7de176f748516394b23c1f38daab314dd243d97be7766`. R7â†’AI1â†’AI4â†’idle,40/45/45/75ms,205ms. O parecer nÃ£o se transfere a outros prefixos ou Ã  sequÃªncia integralAI2/3 retida.

A entrada prÃ³priaR7 conserva registro[0,4] e opaco57. A sequÃªncia recolhe a perna livre, fecha a base emAI1 e termina com contato ao piso59 emAI4/idle, sem novo impulso. A elevaÃ§Ã£o da cabeÃ§a acompanha o desenrolar do tronco para repouso; nÃ£o leio alongamento de perna ou inflaÃ§Ã£o do corpo. Rosto e bolsa seguem sudoeste. AI4â†’idle Ã© estÃ¡vel. O risco de mascarar a descida foi resolvido favoravelmente nas trÃªs sequÃªncias, sem alinhamento por bbox.

Abri as trÃªs sequÃªncias finitas3Ã—, as trÃªs pranchas de todas as capturas1Ã— e as14emendas60Hz em3Ã—. A leitura usa PNGs reais em ordem com timestamps, sem alegar reproduÃ§Ã£o de vÃ­deo. Os recortes fixos[432,220,560,332] e nearest estÃ£o descritos no manifesto; nenhuma imagem original foi alterada. Os demais28PNGs de emenda estÃ£o pinados, mas nÃ£o foram abertos separadamente.

Pausa oculta parte do ator; o freeze Ã© prova funcional e a retomada visÃ­vel conclui a parada. Movimento e dash interrompem sem pose antiga persistente nos trechos observados. O fim do dash sai parcialmente do crop; nÃ£o Ã© certificado pelo recorte. Mapa foi acionado viaAPI e nÃ£o prova navegaÃ§Ã£o. Arena e spawn de calibraÃ§Ã£o nÃ£o aprovam colisÃ£o em cenÃ¡rios reais.

Os recibosheadless/GPU fechados passaram; foco verdadeiro em todos osPNG deGPU, zero falhas e fontesbefore/after/current exatas. Ver `supports_receipt_pins01.json` e `SE7_SW3_SW7_temporal_input_pins01.json`. NÃºmeros e hashes validam o contrato; o aceite visual vem da recepÃ§Ã£o descrita acima.

Escopo: uma entrada de revisÃ£o, sem publicaÃ§Ã£o normal, aceite das outras entradas, famÃ­lia completa ou encerramentoE1. Nenhum motor, janela, sprite ou candidata foi operado/alterado pelo revisor.
