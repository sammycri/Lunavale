# E/source1 — apoio adjacente ainda retido na bancada30Hz

21/10/2026. **A proposta estática1→2 é plausível, mas retenho o aceite temporal novo: a captura atual pula justamente a pose original2 que precisa demonstrar essa ligação.** Não recomendo outra geração por esse achado; falta amostrar o desenho existente na sequência correta, em nova saída, antes de transferir esta entrada ao controlador.

A strip1× mostra a perna em voo de original1 avançando ao apoio de original2, com identidade e volume preservados; a continuação E2 tem recolhimento coerente. Isso não basta para herdar o aceite de E2 ou concluir que a combinação é suave no tempo. `candidate.json` mantém original1 por35ms e original2 entre35 e63,8ms. No primeiro loop a captura mostra27/28=candidata0(original1) e29=candidata2(E2/fonte1); não há uma única amostra da candidata1(original2). O segundo loop repete essa omissão. O salto visual mostrado no filme é, portanto,1→E2/fonte1; não permite aprovar ou rejeitar a ligação temporal1→2 planejada. Uma bancada60Hz com esta ordem, ou outro registro fiel contendo a curta pose, pode resolver sem modificar pixels ou duração.

A terceira repetição não supre essa prova: por arredondamento do `fposmod`,135 ainda é corrida/source2 e136 volta à candidata0/original1;137 já mostra E2/fonte1. Ela apresenta2→1→E2, uma ordem diferente da proposta. Não aceitar esse2 como se estivesse entre1 eE2 no assentamento.

As entradas26→27 e80→81 têm diferença zero no crop fixo `(202,270,96,100)`, ocupado por640pixels além do fundo/linhas.134→135 difere530pixels. Os16arquivos acompanhados coincidem antes/depois/snapshot/disco;180PNGs, filme180quadros/30fps/6s. Imobilidade nesta bancada é fornecida pelo harness: não prova sola no mundo, soltura real, pausa/interrupções ou controlador. Nenhum catálogo, imagem, registro ou fonte normal foi alterado.

Auditoria própria em `independent_temporal_review/audit.json` e `ffprobe.json`; leitura dos quadros25–35 e133–143 nas pranchas nativas e crops fixos `consecutive25_35_1x.png`/`selected_4x.png`. A cobertura aceita não aumenta com este parecer.
