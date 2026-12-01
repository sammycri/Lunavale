# Validação histórica da entrega 0.1

Este documento registra a entrega anterior. A revisão 0.2 é descrita em `10_revisao_jogabilidade.md`; os binários listados abaixo não incluem suas mudanças.

Data: 27/09/2026. Motor: Godot 4.7.2 stable, GDScript, renderer Compatibility. Os resultados abaixo se referem à campanha compacta descrita em `07_conteudo_implementado.md`, não ao conteúdo ampliado ainda em produção.

## Testes executados

| Verificação | Resultado observado | Limite da evidência |
|---|---|---|
| Importação e inicialização | Sem erros de compilação/runtime na execução final | Não demonstra que todas as combinações de ações são corretas |
| Estado e persistência | 148 verificações aprovadas: agricultura, economia, condições de 18 capítulos, save/load, RNG, backup, entradas malformadas e falha de escrita | Usa ações de domínio e eventos controlados de mundo |
| Masmorras | 2.424 pisos aprovados; 2.400 repetições determinísticas; 200 layouts distintos; conectividade e dados inválidos verificados | Cobertura amostral de seeds, não de todas as sementes possíveis |
| Integração da cena real | 147 verificações aprovadas: sete mapas externos, NPCs/interações/saídas alcançáveis com colisão, 12 pisos, combate, minigames e retomada | Parte dos cenários é montada como fixture para reproduzir defeitos específicos |
| Travessia completa da campanha | 18/18 capítulos, 1.025 comandos; cultivo, coleta, pesca, minério, crafting, compra, três puzzles, chefes e final | Controlador automático, não uma sessão humana de avaliação de diversão |
| Continuidade pós-final | Pedido de Rony entregue, Abismo aberto, combate e descida ao piso 2, retorno, salvar e continuar pelo menu | Não percorre milhares de pisos de endgame pela interface |
| Renderização Godot | Fazenda, vila, mina e diário capturados e inspecionados | A avaliação visual foi feita nesta tela, não em todos os monitores |
| Executável Windows | Release independente iniciou em modo headless e no renderer OpenGL; saída 0; seis frames capturados pelo próprio motor e tela inicial inspecionada | Campanha automatizada roda no projeto, não dentro do binário exportado |
| Web | Exportação abriu no navegador do aplicativo; iniciar, prólogo, diário por tecla J e persistência após reload verificados | Não testa todos os navegadores, modo privado ou dispositivos móveis |
| Linux e macOS | Exportações geradas | Nenhuma execução em sistema Linux/Mac; aplicativo macOS sem assinatura/notarização |

O controlador de campanha calcula caminhos sobre as colisões reais, move à velocidade do personagem, chama interações e pressiona os botões da interface. Não injeta recursos, XP, atributos ou flags para fabricar progresso. O tempo de 18,4 minutos é **tempo simulado pelo controlador**, não estimativa da duração para uma pessoa. Todos os testes usam slots separados do jogador.

## Defeitos encontrados e corrigidos

- Transações com preço/custo negativo e aplicação parcial de save malformado.
- Sobrescrita de backup válido por save principal corrompido.
- Espada e ataque do guardião atingindo através de paredes.
- Retomada da mina ignorando a posição salva.
- Pistas narrativas apontando NPC/serviço errado e fala de Clóvis antes do despertar.
- Compra e revenda com arbitragem imediata.
- Barras do HUD com tamanho mínimo excessivo e símbolos sem glifo na versão Web.
- Templates Web sem threads ausentes e configuração ASTC exigida pela exportação macOS universal.

## Desempenho medido

O benchmark isolado do gerador criou 2.000 pisos em aproximadamente 1,08 segundo, média de 0,54 ms por piso. Duas séries consecutivas não retiveram memória estática entre séries segundo a API do motor. Isso **não é** medição de FPS, uso total de RAM ou desempenho em um aparelho de entrada. A renderização local foi verificada com NVIDIA GeForce RTX 3060 Ti / OpenGL 3.3.

## Reprodução

Execute `tools/test.ps1`. Ele importa os recursos, detecta erros de script nos logs e roda as quatro suítes. Logs ficam em `test-results/`, que não integra os builds.

Scripts individuais: `tests/test_state.gd`, `tests/test_dungeon.gd`, `tests/test_integration.gd`, `tests/test_campaign.gd`. O benchmark fica em `tests/benchmark_dungeon.gd`.

`tools/export.ps1 -Preset All` produz Windows, Linux, Web e macOS usando templates instalados da mesma versão do motor. O preset Web usa Compatibility e não usa threads, conforme as [restrições oficiais de exportação Web da Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html).

## Próximos critérios de produção

1. Playtest humano da campanha, legibilidade de ferramentas, ritmo e economia.
2. Revisão de identidade visual por vila; sprites e animações próprios para todo o elenco.
3. Interiores, culturas/receitas e equipamentos variados, rotinas sociais e cenas de vínculo.
4. Dungeons adicionais autorais, encontros mais distintos e integração espacial dos puzzles.
5. Festivais completos, romance e cooperativo após estabilizar persistência e regras compartilhadas.
6. Testes em Linux/macOS, controles físicos, touch e dispositivos móveis; assinatura e distribuição.

Não há garantia de ausência total de defeitos nem declaração de jogo comercial final. Existe uma rota de campanha completa reproduzida automaticamente e uma base local que pode ser jogada e ampliada.
