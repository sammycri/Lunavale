# Semear leste: ciclo de fonte 01

Onze poses proprias, corpo sem equipamento, 320 ms com liberacao em 160 ms. Retirar junto a bolsa, pincar, abrir a palma a direita e recolher. Os quatro arrays de K4/K5 sao literais das duas poses E02 aprovadas; K0/K10 recompostos sao o idle E atual literal. Cabeca, gola e pes permanecem fixos. Nenhuma arte de Stardew Valley foi copiada; a referencia de gesto ja discutida e o contrato do piloto S aprovado orientam esta continuidade.

Autoria manual gratuita no PixelLab Workbench: `ba3cdd7c-d3df-4ca6-b5a0-dfa017cddd7b`. `build_cycle01.py` registra a receita; `export_cycle01.py` apenas empacota os arrays nativos em atlas e confere igualdade, alpha, palmas e registro. A limpeza do unico pixel de gola da pose E02 e incorporada como operacao transparente na receita, nao redesenhada por Pillow. `source_literal_nearest3x.png` e somente uma ampliacao de QA.

O helper opt-in `scripts/review/seed_east_body01.gd` reutiliza o modelo puro S02, com caminho/direcao/socket/alvo E. Nao consulta Game e nao injeta catalogo. O argumento de disponibilidade, falso por padrao, filtra somente a camada do grao na mao e o voo separado. A semente original compartilhada voa de [47,41] para Q25 a direita entre160 e250 ms. Estes sao ensaios declarados de apresentacao, nao prova da transacao de estoque. A futura integracao devera manter disponibilidade capturada/ultima semente, evento nativo160 e revelacao da muda apos o grao invisivel, como S04.

Comandos para root, a partir da pasta original, apos importar os quatro PNG novos de rig_cycle01:

```text
--path . --headless --script res://tests/review_seed_east_cycle.gd -- --evidence-root=res://test-results/e1_seed_e_cycle_20261030/headless01/native
--path . --script res://tests/review_seed_east_cycle.gd -- --capture --evidence-root=res://test-results/e1_seed_e_cycle_20261030/gpu01/native
```

A galeria GPU grava dois viewports960x540, sem redimensionar capturas: onze poses1x/2x, e comparacao de voo/ausencia1x/2x. Headless exercita132 preparacoes de corpo (11poses,2alturas,3posicoes fracionarias,2disponibilidades) e fronteiras de voo. Foco perdido invalida a captura. O harness acompanha hashes de fonte/normal antes e depois. O autor nao executou engine nem compilacao.

Proximo gate: root importa, executa headless/GPU e solicita revisao independente de corpo/pegas/recolhimento/voo. Sem Main, familia de oito vistas, tiers, publicacao ou conclusao E1 neste pacote.
