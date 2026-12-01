A primeira bancada headless de quatro fontes não carregou o gallery auxiliar:
`Cannot infer the type of path variable` na linha72. A listaIDS era Variant,
e a concatenação inferida com `:=` não fornecia tipo fixo. Seguiu-se erro de
load/new, sem resultado, GPU ou imagem. Corrigiu-se somente a variável local
para `var path: String`. O texto original do auxiliar fica preservado em
gallery_four_attempt01_parse.gd.txt. Nenhum runtime, PNG, socket, tol ou perfil
foi alterado por causa desse erro de harness.
