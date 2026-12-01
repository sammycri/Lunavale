# QA independente — resultados Pixen take02

**Ambos reprovados antes de máscaras e montagem.** A aprovação anterior em `qa_contact_take02_preflight.md` era exclusivamente dos pedidos para envio; os resultados não realizaram o seguimento solicitado.

Reabri cada `followthrough_raw.png` isoladamente, nativo e em ampliação analítica nearest-neighbor de 6× em memória, comparando com o `raw01/03.png` próprio. Não executei motor, editei PNG, mascarei, movi mãos ou certifiquei sockets.

| Vista | SHA-256 retornado | Falha visual concreta |
| --- | --- | --- |
| SE | `dd6f1cfc95319f4b2af28c60208e75c31af07d362b636615e3b8fe0533010cf3` | Braços abertos lateralmente e mãos afastadas dos dois lados do tronco; cabeça/rosto e volume crescem. A pose parece uma postura lateral aberta, não a pequena compressão de tronco com as duas mãos ainda na mesma empunhadura. |
| SW | `15708c54ec420e014eee18948ad5c52c7b82adc327f9b60666a6d5434eed3296` | Mãos largadas separadamente ao lado dos quadris, volume e postura das botas alterados. Perde a leitura de golpe/seguimento com braços conectados a uma pega compacta. |

Os rasters têm mãos vazias, mas isso sozinho não os torna válidos. Uma ferramenta rígida curta não pode seguir essas duas mãos como se fossem as pegas próximas da animação existente. Inativar uma mão só para aceitar a pose ou inventar uma pega dentro de roupa não repararia a atuação corporal. Os resultados e recibos devem permanecer como tentativas históricas rejeitadas; nenhum deles deve substituir K3, gerar máscaras de produção ou alterar a conclusão negativa de SE/SW na captura03.

Não houve nova aprovação de geração ou retry automático por este QA. Qualquer próxima alternativa deve primeiro mostrar uma proposta concreta dentro do teto coordenado e, depois, passar pelo gate cru e pela sequência real sem mover ator/alvo ou mudar contato190ms.
