# Integração dos apoios adicionais nordeste

O ensaio copiou os leitores atuais e as texturas já importadas para um projeto isolado. A preparação usou a instalação conjunta com os ajustes direcionais ligados. O jogo instalado manteve o ponteiro v3, verificado antes da montagem da candidata. O comparador reusou os pontos do piloto privado e trocou somente a instalação do teste e os resolvedores de leitura das mãos. Os hashes dos leitores e artes acompanhados coincidiram entre a origem e a cópia e permaneceram iguais ao final. [Pinos e recibo](native_integrated_ne01.json) · [Relatórios e fontes exatas](native_integrated_ne01.zip)

As oito sessões, duas rotas por picareta, reproduziram o piloto privado. A primeira rota preservou os 18 bloqueios por colisão e fechou todos os 88 apoios admitidos na célula (17, 3). Foram 72 recortes de pega e 16 casos de 30°. Cada posição conferiu as duas mãos no K2 e 20 poses de recolhimento a 30, 60 e 144 Hz. A rota de 135 posições preservou os 77 contatos anteriores, seis alcances anteriores e 52 gestos livres em cada nível. As diferenças registradas pelo comparador ficaram restritas aos contadores de cache do observador.

Em cada transação, Espaço congelou a mesma célula e reserva, debitou 4 de energia uma vez e marcou o mesmo ponto. A inicial manteve 1 HP e o aço a +10. Cobre, ferro e lunar quebraram a reserva e mantiveram a lâmina de seu próprio nível no K2 pós-depleção a −10. A prova resolveu as texturas vivas e exigiu um único comando de aço com fonte, região e profundidade assinadas. Os três níveis concederam um cobre e 8 XP. [Piloto de referência](../README.md)

A primeira preparação da cópia privada deixou de incluir laudos JSON exigidos na inicialização do v3. O executor passou a copiar essas dependências a partir das referências já declaradas. Uma asserção adicional também precisou de ajuste de sintaxe no próprio ensaio. As tentativas iniciais ficaram nos diretórios separados e a rodada final passou sem alterar os leitores compartilhados.

## Reprodução

Use o Godot console, as importações já existentes e uma saída nova. O executor opera sem janela.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/northeast01/continuous02/reach01/attainability01/pilot01/integration01'
python -B "$work/run_integrated_ne01.py" --godot $godot --output test-results/e1_ne_integrated_attain_review01
python -B "$work/archive_integrated_ne01.py" test-results/e1_ne_integrated_attain_review01
~~~
