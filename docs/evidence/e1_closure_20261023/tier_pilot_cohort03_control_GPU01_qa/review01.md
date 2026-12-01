# Controle03 — diagnóstico independente de pixels e rodapé

**Os painéis e controles são idênticos em todos os73pares. A diferença está no texto do rodapé; a falha original y<768 continua válida e preservada.** Isso não é aceite artístico: E/S/master permanecem reabertos no parecer humano separado.

`audit01.py` passou **937 verificações, zero falhas**. Conferi os resultados reais da root: quatro execuções parse/CPU/validate exit0, CPU224/0 com os224registros verdadeiros, validate12painéis/60equipamentos/60pins e consoles limpos. Na GPU:73PNG/readbacks nativos,30snapshots,65fontes externas e60pins do leitor estáveis, cinco amostras iniciais de foco e todos73quadros focados. O segundo ciclo tem36pares de PNGs inteiros idênticos. Nada disso executado por mim.

## Medição, sem fitting

Em **cada um dos73pares**, comparei RGBA de toda a largura960:

- painéis, y0..734: zero pixels diferentes;
- controles, y735..766: zero pixels diferentes;
- região original y<768: exatamente dois pixels diferentes, em(180,767)/(181,767);
- quadro completo:6.750pixels diferentes, bbox inclusiva x10..546/y767..799; a máscara de diferenças é a mesma nos73quadros.

Não declarei o teste960×768 aprovado nem apenas alarguei sua exclusão. Os dois pixels de y767 correspondem nas mesmas colunas180/181 aos únicos pixels do primeiro glifo alto no rodapé antigo emy771. Os seis pixels de y768 correspondem aos glifos antigos emy772. O código da bancada mudou **somente** as baselines784/798→780/794. Nessas primeiras duas linhas o texto novo incide sobre a sombra já existente dos botões, por isso a cor RGBA não é uma translação simples do fundo plano antigo. Nos27outros pares de linhas disponíveis, novo769..795 é exatamente igual a antigo773..799. Essa combinação de cobertura de glifo, deslocamento literal e identidade dos controles localiza a diferença no rodapé, sem isentar atores ou alterar a comparação original.

## Margem nativa e limites

Li o quadro001 completo em960×800: os descendentes agora cabem. O último pixel de texto é y796, seguido por três linhas de fundo vazio797/798/799 emtodos73quadros. Aceito somente essa correção focal do rodapé da bancada; não é aceite de menus do jogo, mobile ou qualquer viewport.

O controle usa os nove PNGs01 existentes e preserva os mesmos atores — inclusive os problemas de projeção E/S recentemente apontados. Identidade de pixels não transforma arte retida em arte boa. O resultado técnico do leitor/controle é útil; a aparência E/S, master, derivação, ferro/lunar, família, Main e publicação continuam retidos. A via positiva do gate de bytes02 não foi exercitada. Sem motor, desktop, serviço, novas imagens ou edição de fonte nesta QA.

Os hashes dos originais, relatórios e da falha original `baseline_equivalence01.json` estão pinados em `audit01.json`/`review01.json`; nenhum desses registros foi reescrito.
