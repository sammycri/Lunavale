# Ordem dos eventos de toque emulados

No controle de dois dedos, o Godot envia MouseDown emulado antes do ScreenTouch que registra a propriedade do joystick. O clique passava para o mundo e disparava a espada para oeste antes de o segundo dedo chegar ao botão Usar. O relatório 04 registrou essa ordem e a redução de energia de 100 para 95 apenas com o primeiro dedo.

A bancada 05 troca o adaptador de toque na cena privada. Quando o clique emulado chega sem uma guarda de origem, a geometria dos controles decide se ele pertence a um botão ou ao joystick. A guarda por dedo continua tratando o restante do gesto. A proposta usa o mesmo teste de posição que o toque físico e considera os retângulos bloqueados pelo HUD.

O [reteste](native_review01.json) passou sem janela e na janela. O joystick mantém 100 de energia. O botão Usar cobra 5 uma vez e inicia a animação sul. A pausa solta os dedos e o movimento, e a interface reserva espaço para barras e número de dano. O ensaio gráfico produziu nove originais. A alteração segue como [proposta](touch_controls_proposal01.patch) até testar a integração do adaptador com os seletores de produção.
