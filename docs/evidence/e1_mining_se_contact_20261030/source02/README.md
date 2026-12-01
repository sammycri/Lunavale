# SE contato estático02 — correção facial localizada

A fonte01 permanece retida por `MINING-SE-GROUND01-FACE01`, conforme o parecer a5a56d4b… em `independent_still_review01`. A aprovação técnica anterior não aprovava sua anatomia. Nenhum arquivo dessa fonte, de sua QA, dos helpers, de S4 ou do jogo normal foi alterado nesta revisão.

A alteração02 substitui somente os comandos dos nós `head` e `near_arm`, nas vistas de corpo e equipado: quatro operações `set_node` do Workbench gratuito, derivadas do desenho01. O contorno humano compacto do rosto SE próprio substitui a massa de pele saliente. A grade deriva do idleSE original e recebe sete decisões explícitas de pixels para pupila baixa, franja e sobrancelha conectadas. Nariz/maçã/mandíbula conservam as proporções estreitas do protagonista, sem repetir o ponto isolado da01. A cabeça avança localmente1px emY, mantendo o pivô lógico do corpo. A manga/cotovelo próximo passam a delimitar um antebraço exposto menor. Pernas, pelve, tronco, bolsa, braço distante e pegas permanecem intactos.

O resultado de fonte mostra melhora de identidade humana no antes/depois nativo. Isso é observação do autor, **não aceite de47 ou resolução definitiva do blocker**. A revisão ainda precisa das três composições fracionárias e do novo parecer independente.

## Preservações verificadas

- `ground_contact02/native02/hands_front.png` permanece byte a byte SHA d7d7f8da…, igual à01; palmas reais `(51,65)/(57,70)`, RGBAea894fff.
- Camadas `gear_back`, `gear_front` e `hands` dos NPZ nativos são exatamente iguais. A ferramenta continua sendo o PNG SE próprio SHAe4b3568c… com seus recortes, escala, pegas, segmentos, origem e rotação literais.
- As483diferenças RGBA do corpo estão restritas às regiões de cabeça e cotovelo próximo. Nada muda fora dessas regiões. O conjunto continua80×96/pivot40,60/registro0/densidade56, com a mesma pontaQ25 e origem `(51.07587855,64.93010831)`.
- O helper SE82fc… permanece idêntico. A fixture02 muda somente a identidade de revisão, os caminhos/hashes corporais e a proveniência. A geometria, as duas palmas e o contrato SE de chão são os mesmos da01.
- O harness02 sucede o01 sem enfraquecer testes: caminhos/hash da fixture, identidade do próprio arquivo, prefixo de saída, schema do relatório e comentário de revisão são atualizados. A checagem do renderer normal continua exigindo recusa `noncanonical_contact` desta família `pickaxe`.

## Entrega e próximo gate

Fonte e comandos: `assets/art/action_v6/mining_reach_pilot01/body/down_right/ground_contact02/`. Desenho derivado gratuito89bffd9e-864c-4704-b106-e63655964b21, zeroAI/US$0. `native02/body_before_after4x.png` e `equipped_before_after4x.png` são comparações nativas do próprio serviço; `body_base.png`, `hands_front.png`, `equipped.png`, arquivosNPZ e receita foram baixados sem pintura local. O autor local usa Pillow somente para ler sprites e conferir exports; os novos pixels foram desenhados pelo Workbench a partir dos comandos manuais.

A coordenação executa da pasta ORIGINAL, com saídas novas:

1. `--headless --path ORIGINAL --script res://tests/review_mining_se_ground_contact02.gd -- --evidence-root=res://test-results/e1_mining_se_contact_20261030/source_headless02/native`
2. Após funcional: `--path ORIGINAL --script res://tests/review_mining_se_ground_contact02.gd -- --capture --evidence-root=res://test-results/e1_mining_se_contact_20261030/source_gpu02/native`

Continuam sendo uma única pose estática, três frações de pés em galeria a47, dois viewports originais e recusas adversárias. Não há Main, pedra/alvo, HP, alcance, ciclo, tiers, FX, mudança da posição do herói ou publicação. Só um novo aceite facial/anatômico em47 permitirá outra etapa. Nenhum motor foi executado pelo autor desta revisão.
