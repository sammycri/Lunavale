# QA independente — corpos sul S2/S3

Parecer limitado: permitir uma montagem experimental **somente sul**, com a ferramenta curta e altura real de 47 px. Estes corpos isolados não aprovam contato, ciclo, publicação ou expansão para SE/SW.

Li a comparação original em 1× e 6×. A cabeça mantém a identidade, e a cabeça mais baixa junto do tronco comprimido comunica abaixar o corpo. Pescoço, ombros e cintura permanecem ligados. As duas palmas contêm pele visível. O punho distante fica baixo, próximo da bota elevada; parte do antebraço/cuff desaparece atrás dela. A silhueta pequena da mão ainda é distinguível, mas sua ligação precisa continuar legível com o cabo a 47 px. Se a montagem fizer a mão parecer ligada à perna, a pose deve voltar para autoria.

A auditoria independente em `qa_south_body01.json` reconstrói cada patch sobre a fonte e compara todos os RGBA com as duas candidatas. Conferi 430 pixels da cabeça em translação rígida, 78 pixels protegidos de botas por pose, as 19/31 oclusões declaradas e os centros das duas palmas. As alterações são exatamente 915/935 pixels; as silhuetas possuem 890/875 pixels opacos. Nenhuma divergência técnica. Isto comprova preservação e rastreio, não anatomia por contagem.

O próximo gate precisa mostrar corpo, cabo e cabeçote juntos, fora do rosto e com punhos coerentes; depois, o golpe no minério centralizado, incluindo contato, assentamento e volta ao idle. O contato visual anterior continua reprovado: o quadro amostrado a 200 ms não deve ser descrito como uma imagem obtida exatamente no evento de 190 ms.

Nenhum motor executado, nenhuma arte/runtime alterados. Fonte histórica, poses 0/1/4 e aprovação anterior permanecem registros separados.
