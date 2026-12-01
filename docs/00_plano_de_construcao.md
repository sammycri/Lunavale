# Lunavale — plano de construção

**Planejamento vigente em 20/10/2026:** o [backlog único de produção](21_backlog_producao.md) passa a comandar sequência, prioridades, dependências, agentes e critérios de conclusão. A base 0.6 está em revalidação após os relatos do playtest. Este documento preserva princípios e decisões iniciais; os portões antigos abaixo não autorizam saltar a fatia vertical ou iniciar exportações nesta etapa.

## Compromisso criativo

A história original permanece intacta em `luna_vale_historia.md`. É material de referência narrativa. O pedido do usuário governa a implementação: RPG de ação e vida rural original, com pixel art, Godot e progressão contínua. Stardew Valley informa a rotina e Chrono Trigger informa descoberta, vínculos e contraste entre eras; personagens, mundo e regras têm identidade própria.

## Estrutura antes da implementação

1. Bíblia de mundo e elenco completo: narrativa.
2. Campanha, dependências, diálogos e atividades secundárias: narrativa.
3. Economia, habilidades, combate, pesca, insetos e geração procedural: sistemas.
4. Arquitetura, persistência, acessibilidade e critérios de qualidade: sistemas.
5. Direção visual baseada nas referências reais de Miaupocalipse: arte.
6. Integração, implementação e validação no motor: coordenação.

As definições são registradas antes de cada implementação correspondente. Dados narrativos separados da lógica permitem ampliar o conteúdo sem reescrever os sistemas.

## Primeira campanha executável

18 marcos do retorno ao epílogo; fazenda e cinco comunidades conectadas pelo bosque; 24 moradores; 12 pisos da Mina da Aurora, com guardiões nos pisos 4, 8 e 12; três santuários; restauração de Clóvis; pet e casa secundária; final de estabilização e exploração procedural continuada. Agricultura, energia regenerativa, fome leve, comércio, culinária, equipamentos, habilidades, pesca ativa, captura de insetos e coleção são integrados à mesma persistência.

O tempo de campanha e os números de equilíbrio são hipóteses até playtest. Conteúdo amplo como romance profundo, rede co-op, festivais elaborados e portabilidade para consoles exige etapas próprias de produção. Não será apresentado como pronto sem implementação e testes.

## Decisões técnicas

- Godot 4.7.2 instalado localmente; GDScript, renderer Compatibility, resolução lógica 960×540, filtro nearest.
- Mundo 2D top-down; movimento contínuo e colisão na malha; visual organizado por profundidade.
- Dados de conteúdo, estado persistente, gerador de masmorras, apresentação do mundo e interface em módulos separados.
- Semente persistente e RNG local por piso; conexões garantidas e validadas antes de distribuir recursos.
- Salvamento JSON versionado, escrita temporária e cópia de segurança. Transições e descanso salvam o progresso.
- Teclado/mouse e controle com ações nomeadas; menus com foco. Exportações desktop e Web verificáveis localmente; Android/iOS dependem de SDK, assinatura e dispositivo.

## Portões de qualidade

1. Importação sem erros e campanha sem dependências circulares.
2. Teste de conectividade procedural em milhares de pisos.
3. Teste de estado: agricultura, inventário, progressão, compra/crafting, save/load e todas as condições da campanha.
4. Execução real do jogo e inspeção visual de fazenda, vila, menus e mina.
5. Build Windows e Web quando os templates estiverem presentes. Registrar exatamente o que foi executado e o que ainda requer validação humana.

Não há promessa tecnicamente verificável de “perfeição”. Os critérios são ausência de falhas observadas, comportamento testável, acessibilidade das rotas e transparência sobre os limites da versão.
