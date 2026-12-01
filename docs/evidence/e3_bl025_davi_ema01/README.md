# BL-025 — Davi e Ema

Davi ajusta um encaixe com um malhete na bancada. O retrato acompanha a explicação do vão que deixa a corrente passar por baixo das tábuas. A conversa abre o teste da maquete e reconhece o desenho salvo após a recarga. O ponto de interação da própria maquete também passou no reteste.

Ema dobra uma manta na Casa das Marés depois da adoção de Lume. O retrato mostra a dobra. **Um canto seco** aparece como oferta, exige aceitar e entrega 130 ouros ao levar as dez madeiras a Ema. A adoção conserva seus próprios materiais e guarda a permissão da porta. Ema volta à própria casa para descansar.

## Capturas da prévia E3

| Morador | Movimento | Trabalho | Conversa |
| --- | --- | --- | --- |
| Davi | [Oito direções](davi_oito_vistas.png) | [Encaixe](davi_encaixe.gif) | [Vão da passarela](davi_conversa.gif) |
| Ema | [Oito direções](ema_oito_vistas.png) | [Dobra da manta](ema_manta.gif) | [Oferta de um canto seco](ema_conversa.gif) |

[Esboço após recarga](davi_06_esboco_apos_retomar.png) · [Oficina na chuva](davi_05_bancada_na_chuva.png) · [Moradia de Ema](ema_01_fachada.png) · [Entrega das madeiras](ema_10_entrega.png) · [Casa das Marés na chuva](ema_12_panos_na_chuva.png)

As pranchas e os GIFs recortam capturas da prévia em Godot Compatibility a 960 × 540, ampliadas com vizinho mais próximo. Os GIFs conservam a cadência dos clipes e pausam no quadro final do retrato.

## Verificação

| Percurso | Resultado |
| --- | --- |
| [Oficina de Davi](oficina_grafico.txt) | Bancada, diálogo, maquete, esboço salvo, inspeção no Remanso e retorno na chuva |
| [Quarto de Davi](quarto_davi.txt) | Soleira, descanso, recarga e volta à oficina |
| [Moradia de Ema](moradia_ema_grafico.txt) | Casa própria, repouso e recarga, adoção, manta e retorno à moradia |
| [Casa das Marés em janela](mares_grafico.txt) e [sem janela](mares_sem_janela.txt) | Porta bloqueada antes do guardião, adoção, aviso depois da entrega, recompensa e retorno na chuva |

Os percursos de marcha cobriram 48 trechos retos e 42 curvas a 30, 60 e 144 Hz, além de retomadas depois de uma parada curta. A projeção do apoio mantido nas curvas variou até 1 px. Em alguns quadros, a roupa ou a outra perna encobre a sola. A auditoria registra esses quadros e confirma a ausência de grupos de mais de dois pixels desconectados da silhueta. [Auditoria dos recortes](recortes.txt)

Para rever em jogo, abra `./tools/play.ps1 -E3Preview`. Os testes de `tests/test_e3_exteriors.gd` usam `-- --e3-preview --davi`, `--davi-home`, `--ema-home` ou `--ema` em progresso temporário.

[Fontes, prompts e hashes](../../../assets/art/e3_davi_ema/provenance.json) · [Composição de marcha e trabalho](../../../tools/compose_davi_ema_preview.py) · [Composição de retratos](../../../tools/compose_resident_dialogues.py)

