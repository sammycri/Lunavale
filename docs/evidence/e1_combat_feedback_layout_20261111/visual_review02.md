# BL-011.04 — Leitura privada da barra e do número de dano

O protótipo 02 manteve a barra centrada em relação ao inimigo. Quando o inimigo está próximo à frente do herói, a barra fica abaixo do inimigo e o número sobe ao lado dele. Nas outras posições, a barra fica acima e o número sobe acima dela. A reserva mantém o corpo, a arma, os efeitos do golpe e os controles visíveis livres. A apresentação usa a elevação da partícula original. Dano, tempo de impacto, recuo, partículas comuns e Main normal conservaram as fontes de referência.

| Medida em captura real | Original | Protótipo 01 | Protótipo 02 |
| --- | ---: | ---: | ---: |
| Acertos com barra sobre corpo do herói | 10/32 | 0/32 | 0/32 |
| Acertos com barra sobre aço visível | 4/32 | 0/32 | 0/32 |
| Acertos com número sobre corpo do herói | 3/32 | 0/32 | 0/32 |
| Acertos com número sobre aço visível | 1/32 | 0/32 | 0/32 |
| Maior mudança da barra em relação aos pés do inimigo entre amostras | — | 68,69 px | 13,88 px |
| Maior mudança do número em relação aos pés do inimigo entre amostras | — | 62,79 px | 10,13 px |
| Distância mediana da barra à silhueta inimiga | — | 13,63 px | 9,24 px |

O salto de lado observado no sul desapareceu na sequência K3–K8. O deslocamento de barra remanescente de 13,88 px é vertical no leste, entre o braço elevado em K3 e o contato em K4. As capturas mostram a barra centrada e o número legível nesse trecho. Os 10,13 px do número ocorrem em uma comparação entre o contato e a volta ao repouso em sul/cobre. No trecho com quadros consecutivos, a maior mudança de offset do número em relação à origem preferida foi 0,37 px. O teste verificou a cor desenhada no retângulo previsto em 320 barras e 160 números. A contagem de sobreposição por RGB exato é um limite inferior para a cobertura de pixels antisserrilhados.

- [Comparação visual do sul K3–K8](native_stability02/native_south_stability01.png)
- [Comparação com a renderização original](native_compare03/native_overlap_affected01.png)
- [Dados de proximidade e estabilidade](native_stability02/native_stability01.json)
- [Dados de sobreposição e equivalência das rotas](native_compare03/native_comparison01.json)
- [Instruções da bancada e fontes fixadas](handoff02.json)
- [Proposta para futura integração normal](normal_integration_review01.md)

A CPU passou 11.845 verificações em 64 percursos. A GPU passou 15.753 em 64 percursos e 324 originais, dos quais quatro exercitam área segura simulada e texto comum. As 64 transações GPU e os dados de movimento, pose e desenho fora do layout dos 320 quadros comparáveis permaneceram idênticos ao replay de referência. O Main normal permaneceu com SHA-256 `03559686c64ca0191fedaccbc89e5da47d71b1e6230300579e468422aec2d86e`.

O resultado libera o layout 02 para a revisão conjunta privada. A borda é exercitada pelo helper e os insets foram simulados no viewport. Antes da integração normal, ainda cabe um percurso integrado com múltiplos inimigos, morte/recompensa, oclusão por cenário, inimigo na borda, toque e ciclo de pausa/saída. O resultado cobre esta correção visual a 60 Hz. A revisão consolidada do BL-011.04 segue com seu próprio escopo.
