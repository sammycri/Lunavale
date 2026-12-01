# Evidência E0: entrada normal e acesso à mina

Data: 20/10/2026. Motor: Godot 4.7.2 stable official, `ed1daf0bf`.
Cartões relacionados: BL-001, BL-002, BL-004, BL-007, BL-009 e BL-019.

## O que foi observado

O esclarecimento de Sammy identifica uma falha de descoberta: ele não encontrou
as dungeons e espera entradas características e legíveis. Isso não estabelece um
softlock de código. O caminho/versão/save da sessão original continuam desconhecidos.

O [baseline](2026-10-20_e0_baseline.json) registra hashes do fonte, versão do
motor e metadados/hashes dos artefatos antigos existentes. Nenhum save pessoal
foi aberto ou modificado; nenhuma exportação foi gerada. A coexistência de
artefatos não identifica qual deles Sammy executou.

Na [execução anterior ao portal](2026-10-20_dungeon_input_before_portal.json),
o piloto entrou pelo título, percorreu os mapas por teclado e conversou com Rony.
Caminhar na entrada não mostrava a condição de acesso; depois da conversa,
caminhar nela também não entrava na mina. Eram dois resultados negativos contra
o contrato solicitado de travessia automática. A base ainda exigia E e um botão;
o teste não demonstrou que essa interação antiga fosse impossível.

Na [execução após o portal](2026-10-20_dungeon_input_after_portal.json), passaram
34 verificações, com 6.938 eventos de entrada e 6.889 atualizações do controlador
a 1/60 s, totalizando 114,82 s simulados. A execução levou 5,45 s, excluindo o
encerramento. O processo terminou sem erros nem avisos nessa execução final.
Os hashes dos arquivos registrados foram iguais no início e no fim.
O registro final foi capturado em 20/10/2026 às 18:27:57 UTC, com
`main.gd` em `f0c25c927083e9dc2c7feec5c8ee387d1b4aee8e90a4a29c6bbe71f2d983803e`
e `world.gd` em `9f41185bceb3a96381c791196bcf3d5531b40a7106d3cde9db3806904b9f6ac9`.

O percurso verificado foi:

1. Título → Nova história → prólogo, com Tab/Enter, usando o spawn real.
2. Fazenda → Lunavale → Pedra Clara; caminhada na entrada fechada produz
   orientação sobre Rony, sem entrar nem prender o jogador em um menu.
3. Lunavale → Bosque → Brejo; aproximação de Rony, conversa por E e encerramento
   por Tab/Enter, sem injetar flags ou itens.
4. Retorno a Pedra Clara; caminhada na entrada liberada chega ao piso 1.
5. Sair do volume de chegada e voltar antes do fim do intervalo de 0,35 s
   limpa a proteção de chegada: restam 0,083 s ao reentrar, e a ascensão ocorre
   ao terminar o intervalo, sem exigir outra saída. O jogador então entra novamente
   na mina; permanecer nessa chegada não causa retorno.
6. Caminhada pela escada chega ao piso 2; permanecer na chegada não causa retorno.
7. Esc → Menu principal → Continuar restaura piso, posição, permissão e inventário.
8. Sair do volume de chegada e atravessar a ascensão retorna à superfície.
   Permanecer na chegada externa não faz o jogador reentrar.

## Método e arquivos

- [real_input_driver.gd](../../tests/real_input_driver.gd) envia `InputEventKey`
  e `InputEventMouse` através de `Input.parse_input_event`. Navega pelos menus
  com Tab/Enter e avança `main._process(delta)`.
- [test_dungeon_access_flow.gd](../../tests/test_dungeon_access_flow.gd) executa
  o percurso. Não escreve a posição do herói, concede progresso, chama ações
  como `use_tool`/`interact`/`set_region`, nem emite sinais de botões.
- As únicas fixtures do percurso são viewport 960×540, diretório exclusivo de
  save/preferências e processamento manual com delta fixo. Inimigos e progressão
  permanecem no comportamento real.
- O inventário é comparado por conjunto completo de IDs e quantidades: o JSON
  restaura números inteiros como `float`, sem alterar suas quantidades. A
  diferença de representação está registrada no trace.
- O encerramento usa [scene_shutdown.gd](../../tests/scene_shutdown.gd): para
  os players de áudio, remove suas referências de stream e aguarda 100 ms antes
  de destruir a cena. Depois da exclusão, aguarda pelo menos 350 ms reais para
  a limpeza do AudioServer, inclusive de playbacks já substituídos. Monitora
  os recursos atuais e a cena por `WeakRef`, com limite de 2 s após a exclusão;
  referências retidas fazem o teste falhar. Não suprime avisos do motor.
  Nesta execução, os cinco recursos de áudio monitorados foram liberados,
  `teardown.released` foi `true` e a espera posterior foi de 360 ms. Isso ocorre
  depois das ações testadas; o JSON só é gravado após verificar o encerramento.

Execução a partir da raiz do projeto:

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script tests/test_dungeon_access_flow.gd
```

O resultado corrente é gerado em `test-results/dungeon_access_input_flow.json`.
O baseline e a cópia anterior ao patch foram preservados. A cópia posterior foi
atualizada deliberadamente para a execução final acima, incluindo a regressão do
intervalo de transição. Novas execuções não sobrescrevem automaticamente essas
cópias selecionadas.

## Limites da conclusão

O piloto conhece a geometria, os destinos e a localização dos NPCs. Portanto,
esta evidência comprova a cadeia de entrada e o comportamento do portal no
fonte identificado; **não comprova descoberta por uma pessoa sem ajuda**.
Também não valida foco do sistema operacional, dispositivo físico, renderização,
framerate, dificuldade humana nem a aprovação artística da entrada.

A interface recebe frames reais para processar layout/foco, enquanto o
controlador do jogo avança deterministicamente. O tempo de execução acelerado
não é medição de desempenho ou duração de uma sessão humana.

A revisão visual da entrada e o percurso humano de BL-019/022 continuam
necessários. Este resultado não encerra automaticamente o relato original,
BL-001 completo, E1, a fatia vertical ou a produção do jogo.
