# Áudio original — primeira composição

`scripts/soundscape.gd` oferece `ValeSoundscape`, um nó independente sem autoload, arquivos de áudio externos, rede ou captura de microfone. Toda a síntese acontece uma vez em GDScript; depois o motor reproduz PCM nativo. Este arranjo é original, sem amostra ou melodia tomada das referências comerciais.

## Composição

Ambiência de 16 segundos em Ré maior pentatônico, quatro frases de oito passos, pulso de meio segundo e pausas deliberadas. Voz principal senoidal com segundo harmônico discreto; baixo lento em notas de dois segundos. Envelopes de ataque e saída evitam transientes abruptos. O clima é sereno, simples e acolhedor. Ao entrar em caverna, o mesmo motivo desacelera para 80% e reduz intensidade, em transição de 1,2 segundo.

Efeitos: `action` é um toque suave; `coin` sobe duas notas; `harvest` usa tríade; `hit` é uma membrana grave descendente; `fish` tem três notas crescentes; `quest` encerra com quatro notas. São sinais discretos e não substituem feedback visual. Não há voz, efeitos de natureza gravados ou trilha longa final nesta versão.

## Uso

Instanciar, adicionar à árvore e chamar `start()` depois que a árvore estiver ativa. `set_cave(bool)` muda o clima; `play_sfx(kind)` aceita as seis categorias acima; `set_volume(float)` recebe 0 a 1 e pode ser chamado antes de iniciar. Zero silencia música e interrompe efeitos ativos. `start()` é idempotente. Tipos desconhecidos de efeito são ignorados. No navegador, iniciar após clique/toque do usuário para atender à política de reprodução do browser.

Exemplo de integração:

```gdscript
var soundscape = preload("res://scripts/soundscape.gd").new()
add_child(soundscape)
soundscape.set_volume(0.65)
soundscape.start()
soundscape.play_sfx("harvest")
```

## Limites e orçamento

PCM mono de 16 bits, 22050 Hz; loop de 705600 bytes e seis efeitos pequenos. No máximo quatro vozes de efeitos simultâneas; novas solicitações reutilizam uma voz livre ou substituem a mais antiga. Ganhos conservadores mantêm a soma das quatro vozes mais a música abaixo de clipping. A composição individual tem pico medido de 7612/32767, aproximadamente -12,7 dBFS antes do ganho do player. Zero de volume usa -100 dB e interrompe efeitos; música continua em loop silencioso para retomada sem nova síntese.

Não usa threads ou funcionalidades exclusivas de desktop. A síntese inicial leva cerca de 250 ms no teste local em Godot 4.7.2 headless; essa medição não garante tempo idêntico em celulares. O material é uma primeira trilha funcional original; variedade musical de estações, festivais e chefes permanece produção futura.

## Validação

Parse isolado do script passou em Godot 4.7.2. Teste em projeto temporário sem autoload validou geração de 705600 bytes, amplitude diferente de zero e abaixo do teto, seis categorias de efeito, quatro vozes máximas, troca de clima, categoria desconhecida e mute. A análise acessa o buffer PCM uma vez antes de percorrer amostras, para evitar cópias repetidas do getter de áudio. Não foi realizada revisão auditiva em navegador ou dispositivos móveis; validação estrutural e matemática não equivale a essa revisão.
