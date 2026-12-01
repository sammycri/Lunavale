# Semeadura norte: piloto Main isolado 01

Preparado para execução nativa pelo coordenador e revisão independente. Nenhuma execução Godot, aprovação Main, publicação normal ou conclusão E1 é alegada pelo autor.

A fonte norte já aprovada (`independent_cycle_review01`,123/0) permanece literal:11 poses próprias320/160ms,64×64/P32,60/REG0,2,cinco planos corporais,grão original S8×8 e disponibilidade capturada. As texturas são configuradas uma vez e mantidas por referência forte. Nenhuma alteração de PNG,fixture,helper N,S/E,Main966,Game,manifesto ou projeto.

O Main novo deriva literalmente do E01, mudando apenas helper/direções para N e acrescentando `contact_mark_plane`: exclusivamente marcas `soil` ficam no chão quando o piloto está habilitado. Outros tipos delegam ao Core966; ponto,vida,evento e mecânica não mudam. A muda nova espera o mesmo `grain.visible` do presenter acabar. Este indicador declara existência da camada; **não prova que os pixels estejam visíveis atrás do personagem**. Oclusão física da fonte N é preservada.

A matriz conserva24gestos:duas espécies×quatro condições×30/60/144Hz. Os oito guardas E/S existentes são literais, assim como os oráculos `step`, `finish`, `summary` e `same`. Acrescenta-se um nono guarda: depois de semear e terminar recovery, andar uma célula lateral real de32px via InputEvent, sem escrever posição do personagem/crop/câmera/oclusor. Compara o mesmo dicionário salvo em Game.plots e status do mesmo tile; captura antes/depois para o revisor identificar a muda e vizinha preexistente. O guarda herdado de save/load continua cobrindo persistência em arquivo privado; o nono não se apresenta como novo teste de carregamento.

Cada begin captura repouso normal anterior. Os originais GPU incluem matriz60Hz,última semente e novo guarda. Metadados anotam transformação real da câmera,tile/centro projetado,status,marcas originais/plano e pixels da cabeça. O probe GPU usa somente pixels opacos da cabeça da fonte K0(rows0..27) como máscara de posições e compara **RGBA do viewport original** com o repouso normal anterior, exigindo zero diferença; não desenha referência sintética. Modal e passo lateral com outra direção são explicitamente excluídos desse probe. Oclusões transparentes fora da máscara não são tratadas como cabelo. Muda e vizinha ainda exigem inspeção óptica independente das capturas, sem usar contador de draw como prova.

A coorte é fechada:93arquivos/69scripts de dependências e testemunhas S/E,catálogos normais,fixture e oito rasters N,recibos da fonte e ponte de plano Main966. O Main E aceito historicamente usa Main532; o piloto N fixa explicitamente Main966 e o parecer da ponte neutra,sem reescrever a aprovação histórica E.

109checagens estáticas passaram. Importação,compilação e engine não foram executados pelo autor. Não inferir sucesso nativo a partir desse resultado.

## Execução pelo coordenador

Usar somente `C:/Users/Sammy/Documents/ChatGPT/Lunavale Game`. Pastas de evidência devem ainda não existir. O executável Godot é escolhido pelo coordenador.

Headless: `--headless --path "C:/Users/Sammy/Documents/ChatGPT/Lunavale Game" --script res://tests/test_seed_north_current01.gd -- --evidence-root=res://test-results/e1_seed_n_current_20261030/headless01/native`

GPU: `--path "C:/Users/Sammy/Documents/ChatGPT/Lunavale Game" --script res://tests/test_seed_north_current01.gd -- --capture --evidence-root=res://test-results/e1_seed_n_current_20261030/gpu01/native`

A janela GPU precisa manter foco. Há late load do Main depois do Game autoload e Save5 privado exclusivo com restauração,sem ler progresso pessoal. Em aborto de configuração,examinar `setup_abort01.json`; só `report01.json` com zero falhas e revisão independente pode sustentar o gate deste piloto. Não usar diretórios antigos para repetir nem sobrescrever falha.

Revisão: custos/estoque de ambas espécies,última semente HUD0 ainda autorizada,gesto seguinte vazio,failed-begin,pause,map/title,cancel,save,input,bookends; 5planos/ordem far antes do corpo; zero pixels novos no cabelo; fluxo→muda; mesma muda legível após passo real. Não exigir grão visível sob oclusão natural. Não aprovar outras cinco vistas de semeadura,família,publicação ou E1 com esse piloto.
