# Passagem da preparação para o lançamento

A [medição da projeção](release_projection01.json) compara a haste e a ponta nas poses 110, 190 e 270 ms. A passagem de 190 para 270 ms é a maior nos perfis sul, oeste, sudeste e sudoeste. A distância ideal da ponta fica entre 75 e 87 pixels nessas quatro vistas. A geometria indica onde olhar nas capturas. O parecer visual depende da linha presa à ponta antes da soltura e da trajetória da boia depois dela.

Se as capturas confirmarem uma quebra brusca, o próximo ensaio pode acrescentar uma pose intermediária própria a 230 ms apenas nas vistas afetadas. Os dois intervalos da preparação final teriam 40 ms. A soltura continua em 270 ms, a boia chega em 480 ms e o controlador nativo mantém custo, tempo de pesca, recibo e recarga.

Uma nova pose visível antes da soltura exige que o cancelamento preserve a entrada exata do desenho. A hipótese usa um percurso explícito para a segunda parte de K3. O identificador do percurso já cabe no pacote de saída e permite manter o índice lógico de K3. O efeito dessa alteração deve ser conferido em 30, 60 e 144 Hz, em especial no cancelamento durante a nova pose. Os perfis congelados continuam disponíveis para comparação.

