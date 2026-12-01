# Enxada norte e sul na prévia E2

23/11/2026 · Godot Compatibility em janela Windows isolada. O golpe ao norte agora passa sobre o ombro e desce à frente do herói, com a cintura como apoio para a inclinação. A lâmina fica parcialmente encoberta pelo corpo no contato. O cabo, a lâmina e as mãos seguem a mesma trajetória nos quatro tiers, diferenciados pelos materiais da família de Lunavale. As botas usam o mesmo recorte e alinhamento de pixel do repouso.

No sul, a projeção do cabo entre a segunda mão e a lâmina encurta durante o preparo e parte da recuperação. O contato mantém a extensão original. A projeção visual usa as poses da ação, e o acerto segue vinculado à célula selecionada.

## Matriz em jogo

- 64 casos da referência e 64 da prévia integrada. Oito direções, quatro tiers, clique em solo válido e clique fora do canteiro.
- 1.088 pares de recortes nativos. As seis vistas laterais e diagonais são idênticas nos quadros comparados. A região das solas ao norte conserva os pixels do início ao fim. Os recortes de contato sul correspondem à referência.
- A enxada altera a célula válida aos 210 ms do gesto. A simulação verificou o estado antes e depois do relógio de contato em passos de 60 Hz e capturou um a cada dois passos. Os gestos no vazio chegaram ao repouso sem revolver o solo.
- A abertura da E2 passou com teclado e toque simulado após a integração. O teste de uso livre do jogo normal passou 472 verificações a 30, 60 e 144 Hz.

[Com alvo](01_com_alvo.png) · [Sem alvo](02_sem_alvo.png) · [Oito vistas](03_oito_vistas.png) · [Ciclo norte](04_norte.gif) · [Dados da matriz](matriz.json)

A comparação usa `--hoe-family-reference` e `--hoe-family-projection` no teste, com dados isolados. A prévia E2 usa a projeção revisada nas duas vistas cardinais. [Teste comparativo](../../../tests/test_e2_farm_tool_profiles.gd) · [Renderização da enxada](../../../scripts/vertical_slice_hoe_motion.gd)
