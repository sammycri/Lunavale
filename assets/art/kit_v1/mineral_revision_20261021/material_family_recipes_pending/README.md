# Receitas autorais da família mineral — preparadas, não executadas

21/10/2026. A coordenação aceitou a direção de pedra/ferro/cristal e o custo0, mas condicionou o desenho ao piloto cobre03b com World/input. Esta pasta contém **somente três receitas completas e propostas de registro/contato**, preparadas enquanto QA preservava a fonte03b. Nenhum comando Workbench, modelo, imagem, perfil compilado/instalado ou alteração normal de runtime/manifest foi executado para estes candidatos.

| Material | Receita original | Forma e contato planejados |
| --- | --- | --- |
| Pedra | `stone/recipe_01.json`:6 nós,19 comandos,9 cores | Cunha assimétrica com ombro esquerdo alto e prateleira direita baixa; plano útil na laje oblíqua central, sem veios de minério. |
| Ferro | `iron/recipe_01.json`:6 nós,24 comandos,11 cores | Duas placas conectadas deslocadas, crista estreita alta à direita e contraforte frontal esquerdo; magnetita escura e brilhos frios restritos. Face útil na placa ao lado da crista. |
| Cristal | `crystal/recipe_01.json`:7 nós,28 comandos,13 cores | Base angular baixa e três prismas desiguais: maior à esquerda, traseiro à direita e fragmento menor lateral. Terraço central de rocha permanece exposto entre os prismas e recebe a face útil, nunca a ponta. |

Cada desenho parte de tela transparente40×40, um quadro, coordenadas inteiras, camadas/planos/falhas deliberados. Não há imagem de entrada, recorte, recoloração da massa03b, ruído procedural, dither aleatório ou geração de novo modelo. Paletas, contornos, silhuetas, planos e nós de materiais são próprios; compartilham apenas densidade/câmera/iluminação do jogo.

`registration_and_contact_proposal.json` de cada material contém apoio inferior e face em coordenadas nativas absolutas, pivô visual proposto(20,33), escala47/56, plano12, alcance25 e corpo9×5. Inclui oito estimativas de origem apenas para planejamento, derivadas do centro planejado da face; **não são contatos medidos, spawns autorizados ou resultados de teste**. O harness futuro deve caminhar desde seu spawn e resolver contatos válidos da fonte final e World reais. Não há `schema_version`, caminho/hash de PNG ou perfil pronto para instalação: os pixels ainda não existem.

No cristal, o prisma esquerdo termina emx15, e o traseiro direito começa emx26. O terraço central planejado fica entrex16–25/y15–20; a face útil é subconjunto do nó `exposed_terrace`. As raízes têm pequenos lábios de rocha, que deverão prender os cristais ao host sem ocultar o terraço. Se o raster1× não mostrar esse plano de forma clara, deve-se revisar arte/contrato; não inventar superfície na ponta para satisfazer o solver.

As coordenadas de apoio/face ainda são intenção de projeto, não autorias medidas de alpha. Após execução autorizada, salvar receita/pedido/recibo/ID/export original e medir os pixels reais; revisar1×/8× e comparação dos quatro materiais junto do herói47 no fundo neutro e chão atual. Somente depois do aceite visual autorar metadata final, amostrar opacidade/sombra/projeção e verificar contato físico. Se uma forma não sustentar o plano12 ou acesso real, registrar a falha e retornar à coordenação; nunca ampliar geometria invisível ou alterar alcance/corpo.

`submission_draft.json` descreve a chamada futura, mas o placeholder de receita é deliberado: **não foi submetida nem autorizada para execução ainda**. Custo proposto para três desenhos exatos Workbench:0 incluídas,US$0, sem compra/modelo. Kit permanece14 de25 confirmadas,11 livres e0 pendentes; ledger de consumo não foi alterado nesta preparação. Piso/paredes/composição da mina, dano/quebra/drops e exportação ficam fora desta frente.

Verificação local limitada à estrutura JSON, referências de paleta, comandos e coordenadas dentro do canvas. Isso não renderiza, compila geometria ou aprova qualidade artística. `index.json` registra os hashes dos arquivos de proposta. A primeira execução depende de nova liberação explícita da coordenação após o piloto cobre03b.
