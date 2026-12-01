# Lote 3 — controle de gerações

Saldo inicial observado: 53 gerações inclusas, crédito monetário US$ 0,00.
Nenhuma compra, upgrade de plano ou recarga foi feita.

Consulta final após concluir a prova rígida noroeste de Clóvis: **1 geração
disponível**, crédito monetário US$ 0,00. Foram consumidas **52 das 53 gerações
inclusas iniciais**. Não há jobs ativos nem reservas futuras.

| Entrega | Gerações cobradas observadas / atribuídas |
|---|---:|
| Hero, oito orientações neutras da referência | 1 |
| Rony, oito orientações neutras da referência | 1 |
| Hero, caminhada em oito direções | 8 |
| Rony, caminhada em oito direções | 8 |
| Hero, dash/corrida em oito direções | 8 |
| Hero, ação desarmada inicial em oito direções | 8 |
| Hero, recuperação leste final | 1 |
| Hero, substituição sudeste por conter fragmento de objeto embutido | 1 |
| Clóvis, oito orientações neutras e caminhada inicial | 9 |
| Clóvis, correção de volume frontal/costas/diagonais | 6 |
| Clóvis, prova rígida noroeste final | 1 |
| **Consumo confirmado no saldo** | **52** |
| **Reservas futuras / jobs ativos** | **0** |
| **Saldo final confirmado** | **1** |

O serviço contabiliza ao concluir os jobs. A diferença entre o saldo inicial
e o consultado confirma o consumo; trabalhos ainda em fila são separados como
reservas. Duas falhas de backend foram repetidas sem cobrança: ação leste do
herói (SSL) e correção sudoeste de Clóvis. A falha sudoeste tem job
`d171c910-b4d5-48b8-b62f-f62f798cc616`; sua repetição concluída é
`6cd4e2cc-9ba1-4422-8ffb-102113109ad7`. Pedidos recusados por limite de oito
jobs simultâneos também não criaram arte nem consumo.

Rony não recebeu dash porque a simulação desse NPC não possui esquiva. O
orçamento foi destinado à ação reutilizável do protagonista e ao movimento de
Clóvis. As referências neutras de Rony e Clóvis foram produzidas com ImageGen
integrado, fora desse saldo PixelLab. Arte existente foi preservada como fonte.

A revisão GPU rejeitou a mudança de volume do torso de Clóvis no template
humano. A prova V3 frontal foi aprovada antes de corrigir outras cinco direções.
As duas laterais mantêm o template aprovado. A primeira correção noroeste ainda
girava para perfil e motivou a última prova. Não foi aplicada escala horizontal
para disfarçar mudanças de identidade.

## Identificadores de rastreio

- Hero: `51ec39a9-5a3a-4f37-b30e-6d8c43e55e34`
- Rony: `a252a70b-74bd-4800-a268-7bb7dcaf5143`
- Clóvis: `e2000486-f26e-4acf-b3be-5a776e5b6fee`
- Hero walk: `a2966909-0608-4228-aa88-5b1d4079372b`
- Hero dash: `525ded69-f828-48f9-8e4e-74c6d52aabb9`
- Rony walk: `4163fa4a-2b85-4cb5-850d-a659c1d6341f`
- Clóvis walk, template: `7bbb37da-f5d1-491d-bbb2-655f24acc393`
- Clóvis correção de volume, V3: `432c4194-c269-401e-b6d7-105b6f797518`
- Clóvis correção rígida noroeste: `72b93744-4d99-4774-981e-67a7080d7b21`
- Hero ação modular inicial: `6201649a-07f7-4bda-a663-1a27c748ad4f`
- Hero ação sudeste, mãos vazias: `d8a88d4d-08df-4445-8947-fe1d1be0bc5c`
- Hero ação leste, tentativa SSL sem arte: `3f893acf-07cb-4d85-b7e9-b0f32cee97a9`
- Hero ação leste, nova tentativa final: `d6b056e5-f9cd-4967-89c1-a2844ff956a1`
