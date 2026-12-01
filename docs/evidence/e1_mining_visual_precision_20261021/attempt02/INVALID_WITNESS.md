# Testemunha de pré-validação inválida

Esta execução terminou1866 verificações, com quatro falhas encadeadas apenas na testemunha adicional de pré-validação;112 combinações de endpoint/offset foram registradas. Não é aceite da suíte completa e não demonstra defeito no runtime.

A constante proposta para o preparo adversarial X=34,97872340425532 decodifica em Vector2 como34,978721618652344. A soma de compensação coloca a coordenada pré-round em2,499998092651367, abaixo de2,5; portanto a pose continua desenhando X=2 e é corretamente aceita. O harness previu erradamente X=3. A aceitação inicial explica as recusas de recaptura e o snapshot não vazio nas três expectativas seguintes.

O diagnóstico escalar de operações float32, sem nova execução Godot, identificou o valor fixo representável seguinte34,97872543334961: sem compensação2,491001605987549; compensado2,5000014305114746. A nova testemunha usa esse valor constante para cruzar o limiar pretendido. Expectativas, origem canônica, perfis, runtime, guardas e tolerâncias permanecem iguais. A fonte anterior, os14 snapshots, o resultado e o log desta tentativa ficam preservados.
