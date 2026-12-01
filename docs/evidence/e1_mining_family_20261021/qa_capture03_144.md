# QA independente — seis vistas preservadas, 144 Hz

Parecer visual restrito favorável para **E, W, S, N, NE e NW**, nos quatro tiers e condições efetivamente capturadas. Não aprova SE/SW, nem a publicação da família antes da correção e dos gates04. A leitura complementa `qa_capture03_30_60.md` e mantém seus limites de escopo.

Li todas as 88 pranchas de `capture_review03_144_unchanged/manifest.json`: 56 casos, 2.856 crops únicos, dois ciclos completos e idle antes/entre/depois, com as ocorrências e tempos dos 11.816 originais preservados. E/W incluem `empty`, `ore` e `ore_minus4`; S/N/NE/NW incluem `empty` e `ore`. A inspeção foi quadro a quadro nas pranchas nativas e seu mapeamento, não reprodução de MP4 nem teste humano em tempo real. Captura com ticks simulados e espera de render também não é benchmark de sustentação de 144 FPS.

Não encontrei defeito visual novo nesse lote:

- E/W conservam carga alta, cabeçote legível, pegas visíveis contínuas e chegada à face do minério em K2 nas duas relações de plano examinadas. As fases curtas não exibem uma pose inválida ou ferramenta sobre o rosto.
- S conserva chegada à pedra em K2, compressão de tronco/perna no seguimento e recolhimento atrás da cintura em K4 antes de voltar ao idle. Não ficou preso no seguimento durante a repetição.
- NE/NW chegam à face frontal do minério em K2; a projeção média corrigida de NW não voltou a desaparecer atrás do cabelo. O retorno não introduz cauda abaixo das botas.
- N mantém ferramenta visível em carga e **ocultação autoral em K2/K3/K4**. Julguei essa sequência de costas sem certificar as palmas ocultas ou um cabeçote que não é visível no contato. O contorno de seleção sobre o corpo continua o remanescente conhecido BL-011.04; não foi atribuído à nova partição.
- `starter`, `copper`, `iron` e `lunar` mantêm comprimento, volume e densidade; as rampas distinguem os metais. As variações do texto `tic` e suas sobreposições foram examinadas junto às poses equivalentes vazias e às estáticas, sem confundi-las com novos quadros de animação.

O manifesto tem SHA-256 `ecea17047b0f692e32b31d2a75863f8e31095ad262646ec5d285b1d90368e04b`. A auditoria independente reforçada `qa_manifest_audit_ecea17047b0f.json` passou sem falhas: todos os11.816 PNGs foram decodificados contra o SHA de pixels RGBA8 registrado no Main antes do encoder; cada linha nativa do manifesto foi comparada ao timeline original; cada crop foi recalculado diretamente do PNG original; pranchas/células e os672 pares adjacentes foram conferidos. O utilitário congelado após esse reforço é `qa_audit_manifest.py`, SHA `f6cd50ed0dab48a4ce71dac94ec4a9aa5791e662770eeddb1e4a322807cef487`.

O oráculo independente `qa_boundary_audit_ecea17047b0f.json` passou58.745 verificações usando índices inteiros/taxa e tempos literais, sem ler seletor de produção, `expected_key` ou tempos do perfil. Em144Hz, o primeiro tick após140ms é145,833ms e após190ms é194,444ms; a captura refletiu esses limites esperados, um efeito por gesto, HP/energia corretos e desbloqueio após475ms. O resultado numérico não foi usado para aprovar anatomia.

É aceitável reaproveitar estes56 casos para a composição final04, mais os112 casos das mesmas seis vistas em30/60Hz, somente com a prova explícita de dependências byte idênticas e rotulagem “capturado03, reaproveitado04”. A correção das duas diagonais deverá trazer48 recapturas04 e a matriz funcional216/estática32 completa da configuração final. Nenhuma execução de motor, edição de asset ou publicação foi feita por este QA.
