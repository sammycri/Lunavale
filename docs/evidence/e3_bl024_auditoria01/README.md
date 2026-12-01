# Revisão conjunta de exteriores, acessos e serviços

Os 28 percursos passaram na prévia E3 com Godot 4.7.2 e um progresso vazio por percurso. Os testes partem de Nova história e usam as entradas do jogo para cruzar soleiras, abrir serviços, confirmar ações e recarregar quando a rota prevê. Os capítulos avançados que servem de pré-requisito são preparados nos cenários que precisam deles.

A primeira execução da loja de Nilo procurava a grafia antiga na descrição do mapa. A asserção agora confere o estado de localização exibido na interface, «Você está aqui · Loja de sementes de Nilo». O percurso inteiro passou no reteste.

| Percurso | Quadros simulados | Entradas |
| --- | ---: | ---: |
| Verdelume | 4241 | 5270 |
| Fazenda do Recomeço | 2135 | 2697 |
| Praça de Lunavale | 5514 | 6636 |
| Bosque dos Sussurros | 4542 | 3578 |
| Lago Sereno | 4210 | 5183 |
| Brejo Manso | 6207 | 6339 |
| Pedra Clara | 7836 | 6026 |
| Banca de Iara | 4308 | 4932 |
| Loja de sementes de Nilo | 2965 | 3264 |
| Viveiro de Verdelume | 8098 | 8236 |
| Posto dos Mineiros | 8632 | 7700 |
| Abrigo de Rony | 5393 | 4012 |
| Casa das Marés | 6920 | 6605 |
| Cozinha de Dora | 2910 | 3076 |
| Ateliê de Mara | 3424 | 2776 |
| Arquivo de Amélia | 4964 | 4130 |
| Sala de Lia | 5680 | 4077 |
| Oficina de barcos e redes | 6767 | 5520 |
| Observatório de Sora | 5432 | 3478 |
| Oficina de Davi | 4790 | 3130 |
| Posto comunitário de Joana | 5606 | 4976 |
| Depósito de Rui | 6026 | 5024 |
| Pensão dos Trabalhadores | 7221 | 2230 |
| Apiário de Verdelume | 11296 | 7889 |
| Escola Comunitária | 5920 | 4284 |
| Abrigo cartográfico de Sol | 4496 | 3346 |
| Correio de Lunavale | 6132 | 5456 |
| Oficina de Reparos | 2086 | 2160 |
| **Total** | **153751** | **132030** |

O conjunto cobre os sete exteriores, os 21 lotes de interiores e serviços e as dependências de acesso. O próximo lote do BL-024 é o espaço residencial de Dora e Téo, já que o salão atual cobre o trabalho de Dora e a escola cobre parte do dia de Téo. [Teste dos percursos](../../../tests/test_e3_exteriors.gd) · [Moradia e descanso](../../16_interiores.md#moradia-e-descanso) · [Oficina](../e3_bl024_clovis01/README.md)
