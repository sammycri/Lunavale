# Comparação jogada entre Stardew Valley e Lunavale

A rodada ampliada alcançou a manhã do décimo dia no WSL, com save nativo e gravação de combate. [Diário dos dez dias](rodada-10-dias.md) · [Análise detalhada por sistema](analise-por-sistema.md) · [Guia de implementação para a E7](guia-melhorias-lunavale.md) · [Índice dos recibos](indice-recibos-stardew.csv)

Rodada de 25/11/2026 no Windows. Um agente começou uma partida nova na instalação local de Stardew Valley 1.6.15 e passou depois para Lunavale. Outro percorreu a cena de distribuição de Lunavale com teclado e mouse pela bancada da Godot 4.7.2, em um perfil descartável. Um terceiro revisou os achados e os critérios de conclusão. O trabalho técnico de QA usa uma rota conhecida e fica separado da observação humana prevista para a E7.

## Stardew Valley

- A partida passou pela história do avô, pelo escritório, pela carta clicável na gaveta e pela recepção de Robin. O clique na carta transformou uma parte da exposição em uma pequena ação.
- Na primeira manhã, a casa apresentou sugestões imediatas de mover, correr e interagir. O ícone de exclamação abriu o Diário de missões, com o objetivo de apresentações em 2 de 28. A enxada foi selecionada na barra e mostrou seu nome ao apontar.
- O tapete entrou no inventário ao clicar. A prévia de posicionamento diferenciou lugares permitidos e bloqueados por verde e vermelho. Essa observação é sobre arranjo de móveis.

A sessão da referência cobriu abertura, interface e objetos da casa. A entrada de teclado da bancada nesta sessão não deslocou o personagem. Cultivo, exploração fora da casa, pesca, mina, combate e economia ficaram fora da comparação direta. O autosave da fazenda fictícia foi arquivado à parte. A verificação confirmou os mesmos SHA-256 para os 35 arquivos dos saves pessoais.

## Lunavale

Na janela do jogo, o agente abriu Nova história e viu o prólogo com oito linhas de comandos e abas de teclado, controle e toque. Na fazenda, a porta da casa ficava alinhada ao personagem e o clique direito entrou na casa. Pelo menu de pausa, o agente abriu Diário e mapa. Dentro de casa, o objetivo já dizia «Ligue o computador antigo», mas a dica ainda mandava entrar pela porta da fazenda. O clique direito no computador fora do alcance não indicou como se aproximar.

No mapa do vale em 960 × 540, a ficha de Fazenda encostou o rodapé na moldura durante a sessão em janela. Selecionar Lunavale cortou parte da rota sul e dos destinos Verdelume, Bosque e Brejo. Uma segunda reprodução, dirigida, mediu o rodapé chegando a Y=614 para uma área visível de 540; os destinos inferiores chegaram a Y=548. A moldura acabava em Y=505.

O agente também abriu a Mochila pela pausa, arrastou cinco ervas ao primeiro atalho e conferiu o ícone na barra após voltar ao jogo. O segundo slot, vazio, ficou silencioso ao clique. A referência ofereceu a função da enxada sob demanda por tooltip. Vale avaliar uma dica equivalente em ferramentas já obtidas, preservando o silêncio dos slots vazios. A sessão em janela verificou interação pelo mouse. Teclas instantâneas não produziram movimento sustentado nos dois jogos.

Na rota dirigida, a partida saiu do título, conquistou a enxada e o kit de Célia, plantou e regou três nabos ao longo de duas noites e recebeu os 40 ouros ao relatar a colheita. O percurso passou por Bento, Lia e Rony, combate e mineração, atingiu o segundo piso da Aurora, cancelou a primeira confirmação de saída, retomou o save naquele piso e voltou por sua escadaria. Terminou em Pedra Clara no dia 3, às 09h32 no relógio do jogo, após 13.366 quadros simulados e 13.053 eventos de entrada. Os tempos simulados acompanham o roteiro e servem para reprodução. [Medições das interações](medicoes-lunavale.json)

## Melhorias priorizadas

| Prioridade | Observação reproduzida | Mudança proposta |
| --- | --- | --- |
| P1 · Cultivo | Na grama crua cultivável, com oito sementes, a interface exibiu «Espaço plantar». O clique foi recusado com «Prepare a terra com a enxada» e as oito sementes foram preservadas. O mesmo nabo seco e regado exibiu a mesma dica após o gesto. A enxada recusou o pátio protegido com uma mensagem que sugere um canteiro fixo. Ao clicar longe, ela preparou a célula vizinha prevista no contrato direcional. | Mostrar a operação possível, a condição do solo e a célula que o gesto vai usar. Distinguir terra crua e arada, seco e regado, solo protegido e ponteiro fora do alcance. A dica deve acompanhar o comando atual e ser compreensível pelo texto ou pela forma. [Contrato da grade](../../25_grade_e_interacao.md#intenção-capturada-e-efeito) |
| P1 · Descida da Aurora | No piso 4, com o guardião vivo e cerca de 29 unidades antes da descida, o HUD dizia «Caminhe até a escada para descer ao próximo piso». A planta dizia «Descida fechada». Ao andar até o gatilho, o jogo mostrou o motivo correto e manteve o piso 4. | Usar na dica de aproximação a mesma condição que decide a passagem e aparece na planta. Conferir antes e depois do guardião e repetir a confirmação de retorno à superfície. |
| P1 · Mapa do vale | Selecionar Lunavale em 960 × 540 cortou os destinos inferiores, parte da rota sul e o rodapé. | Reservar espaço fixo para o rodapé e permitir rolagem da descrição. Testar as regiões com textos longos, toque, margens de segurança e texto ampliado. |
| P2 · Chegada | Dentro da casa, o Diário ainda orientou entrar. Apontar o computador fora do alcance não ajudou a distinguir se era preciso andar ou interagir. Em Stardew, a carta clicável e a recepção ligaram a história a ações na cena. | Dar uma pista diferente para a fazenda e para o interior. Tornar o computador reconhecível e indicar o próximo passo quando estiver fora de alcance. Experimentar uma orientação inicial mais curta, com Ajuda completa disponível, e testar foco, luz ou som de inicialização para marcar a lembrança. |

O comparativo serve para priorizar os ajustes. Os playtests de descoberta, campanha e variedade do Abismo continuam com seus próprios critérios. [Backlog](../../21_backlog_producao.md#e7-revisão-final-e-escopo-condicionado)
