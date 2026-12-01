# Leitura do autor — resultado retido

Inspecionei W0→piloto→idle em1×/3× nativos, na projeção CPU47 rotulada e no recorte literal da face. **Concordo com a retenção da coordenação.** O cumprimento da máscara é verificável, mas a orientação intermediária ainda não está convincente.

A silhueta cresce e sobe de forma graduada: bboxes nativos W0(20,5,42,59), piloto(19,4,43,59), idle(18,4,43,60). Com seus registros literais, o topo passa de−54 para−55 e−56 relativo aos pés. Isso trata uma parte do salto de altura/volume, sem mover o bitmap ou mexer nas botas. Coroa, tons de cabelo, mão/cuff e apoio continuam reconhecíveis.

O problema é mais específico: a maior parte do olho, a relação entre nariz e orelha e a queda da franja ainda conservam a leitura de perfil de W0. Expandir o contorno e clarear/aumentar a bochecha não desenhou uma rotação suficiente. A gola/parte alta da camisa abrem um pouco, porém a abertura de rosto e ombro do idle ainda aparece de uma vez na última chave. O recorte `face_literal_references_12x.png` torna isso claro; não trato a redução de cores ou o crescimento de alpha como melhora artística por si.

Foram49 adições de alpha,129 mudanças RGBA entre pontos opacos e nenhuma remoção. Esse viés de expansão é coerente com o defeito observado: a fonte ganhou massa, mas quase não substituiu os planos que indicavam a vista antiga. A faixa frontal inferior e os cuffs protegidos continuam exatos; isso não prova que qualquer giro maior caiba com anatomia correta dentro desta máscara. Se não couber, reter antes de ampliar.

Não fiz uma correção extra. Uma revisão futura precisa redesenhar relações de olho/sobrancelha/nariz/orelha/franja e a inserção pescoço–gola–ombro, incluindo substituição/remoção legítima no contorno permitido, sem copiar a cabeça idle ou abrir uma janela no corpo. Ela depende de novo aceite do plano curto solicitado pelo root. W4 e as ligações próprias O0/O4/O5 não herdam nada deste estudo.
