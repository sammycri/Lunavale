# Piloto leste: ponte para a revisão 3

21/10/2026. Proposta de uma retake de cinco corpos, ainda sem gerar ou aprovar pixels. A [revisão 2](skeleton_request_proposal.json) e `assets/art/action_v6/mining_east_pilot01/request01.json` permanecem intactos. O [JSON separado](skeleton_request_proposal_rev3.json), SHA256 `c2ea5d9036d97a8d1190893befab02cf5f0830a908ecc731ec8335044882a94a`, leva os 18 landmarks do mesmo idle e cinco skeletons nativos/normalizados.

A inspeção literal de raw01/00..04 confirmou os problemas: E0/E1 concentram mãos perto da face; E1 sugere cabo junto ao cabelo; E2–E4 já contêm cabo/cabeça cinza. E3 indica alguma alteração da bota, mas não sustenta a atuação desejada de tronco/quadril. E4 não entrega a soltura de mão vazia. As cinco fontes foram somente lidas e seus hashes estão no JSON.

| Chave | Mudança nativa para a retake | Intenção e limite |
| --- | --- | --- |
| E0 | P(43,16), S(40,929;8,273); face −3,+5; ombros(32,26)/(35;22,5); pescoço(30,32) | As duas mãos sobem; a distante chega acima do topo projetado do cabelo, agora perto de y9. Cabeça recolhe/abaixa, ombros encolhem para cima atrás do cabelo, quadril assenta. Ombros/braços ocultos são projeções, não pixels certificados. |
| E1 | P(45,17), S(47,071;9,273); face −1,+3; ombros(34,26)/(39;22,5); pescoço(31,5;31) | Punhos acima e à frente da face. Cabeça começa a retornar para o avanço; a carga não pode ser apenas punhos tocando nariz. Cotovelo distante projetado passa a 2,09 px da palma próxima: verificar oclusão/anatomia nos pixels. |
| E2 | Inalterada da revisão 2 | Preservar o gesto de contato baixo, braços separados e palmas fora da face. A fonte final precisa de mãos vazias. |
| E3 | Face +4,+7; pescoço(34,5;35); ombros(34,5;36)/(36,5;35); quadris(30,48)/(34;45,5); joelho distante(37,42), tornozelo(38;45,5) | Tronco desce mais; quadril contrabalança para trás/baixo e perna próxima sustenta. A coxa distante sobe e a canela dobra; tornozelo fica 5 px acima do idle. Não traduzir um recorte de bota mantendo o resto do corpo congelado. |
| E4 | Inalterada da revisão 2 | Palma próxima(30,44), distante livre(36,5;36), corpo perto do idle. Soltura explícita; sem objeto pintado. |

O pivô(32,60), canvas 64×64, câmera, escala e identidade continuam iguais. As quatro pegas duplas conservam os 8 px da peça rígida separada, e os ângulos continuam −15/15/75/105/105°. Alcance ombro–punho E0: 14,866/15,414 px; E1: 14,213/15,495 px. Os segmentos-guia continuam 7,5/8 px. Esses valores limitam o pedido; não provam que o desenho retornado terá anatomia correta.

Para reduzir a associação que fez raw01 embutir uma ferramenta, a ação da API passa a `empty-handed overhead exercise`. A descrição contém somente aparência e `Bare empty hands`, sem mencionar famílias de equipamento mesmo em negação. Seed 2026102156. A coordenação mantém no máximo as 3 gerações incluídas restantes e US$0 para uma única retake; nenhuma submissão foi feita por este agente.

Cadência preservada: 100/40/40/220/75 ms, efeito lógico aos 140 ms. Primeiro gate: pixels em 1×, sem ferramenta embutida, mãos reais e conectadas, carga alta reconhecível, atuação de corpo/pernas e retorno ao idle. Os landmarks não substituem essa inspeção. O backlog permanece o único controlador de estado; este arquivo registra somente a proposta do piloto.
