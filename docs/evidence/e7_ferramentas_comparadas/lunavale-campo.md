# Trabalho de campo em Lunavale

A comparação usou a Fazenda do Recomeço da cena de distribuição e perfis descartáveis. Os botões da tela inicial, as teclas, o controle e os cliques passaram pelo sistema de entrada da Godot. A bancada posicionou o personagem diante dos mesmos alvos para repetir cada medida. O agente de referência havia arado, regado, desfeito terra com a picareta e testado o machado mantendo o comando pressionado. [Picareta na terra de Stardew Valley](stardew/05-picareta-canteiro.json) · [Machado mantido](stardew/19-machado-segurado.json)

| Situação na fazenda | Primeira execução | Depois da correção |
| --- | --- | --- |
| Preparar, semear e regar | A enxada preparou uma célula, a semente exigiu solo arado e o regador umedeceu o nabo. Mover o cursor durante a preparação preservou a célula escolhida. A chuva contou como umidade. | A regressão conservou a célula, o comando remapeado, a quantidade de sementes e o custo de cada ação válida. As recusas preservaram os recursos. |
| Desfazer terra arada com a picareta | Após colher o nabo, o golpe no canteiro vazio em (13,19) deixava a terra arada e a energia em 100. | O canteiro volta a solo cru no contato por 4 de energia e continua livre após salvar e carregar. A borda verde acompanha a dica **desfazer canteiro**. O teste cobriu canteiro maduro, aspersor, energia insuficiente, pátio protegido, clique repetido em terra crua e mudança da mira durante a preparação. |
| Escolher o tronco com o machado | Voltado para leste e apontando para oeste além da árvore, o herói via o quadrado (11,27). O clique atingia o tronco em (9,27). Mover o cursor de volta para leste durante o golpe deslocava o destaque. | Nesta mesma posição, a prévia e o clique escolhem (9,27). O destaque permanece ali durante o golpe e muda para (11,27) ao recuperar a postura. A árvore passou de três para dois pontos, e a energia de 100 para 96. |
| Repetir o corte | A versão anterior exigia novas pressões para fazer cada golpe. | Uma pressão de Espaço completou os dois golpes restantes. A energia passou de 96 para 88. A queda produziu uma pilha na posição de saque. Soltar Espaço durante a recuperação interrompeu a sequência. A pilha teve uma única coleta após salvar e carregar. |
| Aparência e ocupação | A base do tronco bloqueava o personagem. O quadro lógico podia ficar em diagonal enquanto o gesto usava uma das quatro vistas. | A mira física conserva os oito vizinhos. No teste de árvore também foram exercitados golpes no vazio e seleção por clique com o tronco vivo. O toco após a queda fica transitável em Lunavale. A referência exigiu machadar o toco antes de atravessar sua célula. [Toco na referência](stardew/21-machado-toco.json) |

A picareta sobre terra adubada vazia desfaz o canteiro com o adubo aplicado. A dica identifica o estado do solo antes do clique. Na imagem seguinte, **K** é o comando de uso remapeado durante a prova. [Canteiro pronto para desfazer](lunavale/canteiro-antes.png) · [Mesmo local após o golpe](lunavale/canteiro-depois.png)

Em Windows, passaram 47 verificações de cultivo, 5.679 de regras puras das ferramentas, 768 de agricultura e 253 de transações e persistência. A suíte da mata verificou o corte, a queda, a passagem e a coleta, seguidos de plantio de bolota e crescimento. A prova gráfica repetiu o trajeto na distribuição em uma tela virtual privada de 960 × 540. O cultivo passou em 49 verificações, incluindo a gravação das duas imagens. [Machado e árvore no encerramento do corte](lunavale/machado-contato.png)

Para reproduzir, aponte `APPDATA` no Windows, ou `XDG_DATA_HOME` no Linux, para uma pasta temporária. Aponte também `LUNAVALE_E7_FARM_APPDATA` e `LUNAVALE_WOODLAND_QA` para essa mesma pasta. Na raiz do projeto, rode as duas bancadas.

```sh
godot --headless --path . --script res://tests/test_e7_farm_feedback.gd
godot --headless --path . --script res://tests/test_e7_woodland.gd
```
