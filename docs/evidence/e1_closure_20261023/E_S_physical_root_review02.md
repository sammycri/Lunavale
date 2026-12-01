# Picareta E02/S03: nova composição focal

23/10/2026. A coordenação revisou a substituição das cabeças retidas em [E01/S02](E_S_physical_root_review01.md). Foram executadas duas operações nativas gratuitas do PixelLab, sem novas gerações AI. Originais, receitas, NPZ e recibos ficaram separados das tentativas anteriores.

## Resultado visual da coordenação

E02 mantém uma face de aço contínua até perto do terminal. Nos quadros2/3, o bico forma uma curva descendente e deixa de parecer uma lâmina simplesmente lateral ou três acentos separados. O encaixe mais escuro e a contraponta subordinada melhoram a leitura no tamanho real. A passagem de1para2 comprime a projeção;2para3 preserva o sólido no assentamento. Corpo, palmas, cauda e relógio não foram deslocados para encaixar a mudança.

S03 refaz as pontas das poses0/1: lâmina principal curva mais comprida e volumosa, contraponta menor e encaixe compacto. O cabeçote fica reconhecível acima das mãos/cabelo; não depende de explicar pixels ocultos. As poses2/3/4 são literais. O gesto seguinte deve ser conferido com minério no Main, inclusive a passagem para a projeção de contato.

Parecer da coordenação: favorável a nova prova focal no Main, sujeito à revisão independente. Não é aceite de efeito, contato, materiais, master conjunto, família ou publicação normal. A [prancha](E_S_physical_preview02/keyposes_2x.png) usa recortes fixos das capturas reais1× ampliados2×, sem retocar sprites; a [derivação](E_S_physical_preview02/derivation01.json) conserva os hashes dos dez originais.

Revisão independente concluída: [E02](E_physical_cycle02_qa/review01.json) e [S03](S_physical_cycle03_qa/review01.json) favoráveis somente ao gesto/perspectiva e ao próximo Main isolado. Os limites acima continuam. As tentativas retidas não foram promovidas por esses pareceres.

## Provas e limites

- [E02](E_physical_cycle02_root/execution01.json):73PNG,19fontes externas estáveis, smoke de controles limpo, fixture`8716a46bb58d4cdd54b3769059d86764fd73064b22b6c3c52d83d217a3e77c5d`.
- [S03](S_physical_cycle03_root/execution01.json):73PNG,21fontes externas estáveis, smoke de controles limpo, fixture`38e891ce44961c89846d28666fceec4b8da4988fe4faa10a45e51f7384e5707b`.

São capturas do harness focal legado: sem aquisição/amostragem de foco e hash pré-codificação, sem Main ou minério. O rótulo4× sobrepõe parte da pose E0 no harness; o painel1× e seus recortes literais permanecem legíveis. A integridade e as poses adjacentes são examinadas separadamente da melhoria artística.

## Teste separado

Na pasta do projeto:

```powershell
./tools/play.ps1 -MiningProjectionReview E
./tools/play.ps1 -MiningProjectionReview S
```

Abrir uma direção por vez. Espaço inicia o golpe;P pausa;setas trocam quadros;R alterna repetição. Os botões permitem mudar velocidade e visibilidade da ferramenta. São as novas bases starter isoladas, sem progresso ou substituição do catálogo normal. A bancada antiga de tiers ainda contém as fontes anteriores e não deve ser usada para avaliar esta correção.

Dependência seguinte: novo Main focal E/S, novo parecer conjunto e só então materiais e família8×4. E1 permanece aberta.

## Execução dos novos Main focais

E02 e S03 foram executados com input real no Main, em campanhas exclusivas. Cada direção completou quatro casos (vazio/pedra × catálogo normal/mineral registrado), dois golpes por caso e352PNG originais. [E02](E_physical_Main01_root/execution01.json):3.498verificações/0falhas,29fontes externas estáveis. [S03](S_physical_Main01_root/execution01.json):3.458/0,32fontes estáveis. Foco inicial/retido, pixels antes/depois de codificar, custos, HP, retorno ao repouso e preservação de fontes foram conferidos pelo capturador. Isso ainda exige parecer visual independente; contagens não aprovam o contato artístico.

Os recibos finais [E](E_physical_Main01_root/isolated_review_session01.json)/[S](S_physical_Main01_root/isolated_review_session01.json) foram copiados sem alteração. Ambos encerraram sem falhas, com a cena e os dois recursos de áudio liberados após a destruição/espera. Não se afirma que esses recursos já estavam ausentes antes da limpeza.

S usa três sucessores isolados de testes, revistos por [QA de fonte](E02_S03_Main_successors01_source_qa/review01.json): sete substituições literais, limitadas a admitir`down` e aos caminhos próprios. O [preflight02](S_physical_Main01_preflight02_root/execution01.json) compilou os três após registrar autoloads e executou cinco recusas reais. A [primeira tentativa](S_physical_Main01_preflight_root/execution01.json), inválida por tratar um adapter Node como entry point de`--check-only`, permanece preservada; não foi corrigida mudando o adapter. Renderer, reader e jogo normal não foram alterados por esses sucessores.

Os pareceres independentes de Main foram concluídos favoravelmente: [E02](E_physical_Main01_qa/review01.json) e [S03](S_physical_Main01_independent_qa02/review01.json), limitados a starter/60Hz e aos quatro casos por direção. A QA E leu os352recortes nativos e críticos ampliados; a QA S leu48estados representativos, duas pranchas ore e dois originais completos. Não se certifica ponto óptico oculto/exato. Os recibos portáteis [E](E_physical_Main01_qa/review_portable01.json)/[S](S_physical_Main01_independent_qa02/review_portable01.json) acrescentam somente os nomes de identidade exigidos pela bancada conjunta, preservando os pareceres originais e seus limites. A próxima prova é o conjunto de oito starters; isso não autoriza tiers nem publicação.

O [novo conjunto](starter_family_review02/README.md) foi depois capturado e aprovado como base visual dos oito starters. Essa prova libera a próxima derivação de tiers, mantendo família8×4, rig global e publicação normal pendentes. O comando`-MiningFamilyReview` já usa o manifesto04; não mostra mais o corte E/S anterior.
