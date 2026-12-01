# Tentativa anterior — rota de contorno

Falha preservada: o waypoint `(790,214)` ficava na água visual/consulta Terrain010. O corpo parou corretamente em `(788.13,195.33)`, sem atravessar a margem. O teste não deve remover a água nem reposicionar o personagem para aprovar o tronco. A revisão do harness usa `(790,188)` e `(730,188)` para contornar em chão seco antes de retornar à frente.

Contato norte/sul, fade 0,28 e hashes estáveis foram observados nesta tentativa, mas o conjunto teve uma falha e não é um percurso aprovado. Relatório, quatro PNGs e harness exato permanecem neste diretório; quadros brutos continuam localmente ignorados no Git.
