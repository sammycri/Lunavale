# Moradia de Davi no Brejo

Na prévia E3, entre pela porta da Oficina de Davi junto à passarela de Brejo Manso. O quarto fica à esquerda da bancada. Davi recolhe-se ao quarto à noite e volta a trabalhar quando amanhece. A passagem interna usa a planta da oficina e conserva o mesmo endereço no progresso salvo. [Planta e horários](../../../scripts/e3_davi_workshop.gd)

O baú baixo guarda mantas e um pássaro esculpido. O sprite original foi produzido com ImageGen no ângulo e na escala da oficina. O tapete de junco e a cama completam o quarto. [Arte, origem e prompt](../../../assets/art/e3_brejo_manso/davi_blanket_chest.source.json)

| Captura | Verificação |
| --- | --- |
| [Passagem](01_passagem.png) | Abertura entre o salão de trabalho e a ala residencial. |
| [Quarto](02_quarto.png) | Cama, tapete, baú e posição de descanso de Davi. |
| [Recarga](03_quarto_apos_recarga.png) | Continuação na moradia com o morador presente. |
| [Maquete pela manhã](04_maquete_de_manha.png) | O serviço da oficina segue acessível ao amanhecer. |

O teste começou em Nova história e ajustou o horário para observar o recolhimento. Conferiu cada passo entre a bancada e o quarto, salvou e recarregou no quarto, virou o dia pelo calendário e verificou a caminhada de volta. Passaram a maquete e a saída pela passarela, além dos retestes da oficina, do Brejo, da Casa das Marés e do posto de Joana. A animação de descanso pertence ao BL-025. [Teste com `--davi-home`](../../../tests/test_e3_exteriors.gd) · [Resultado gráfico](validacao_grafica.txt) · [Regressões](regressoes.txt)
