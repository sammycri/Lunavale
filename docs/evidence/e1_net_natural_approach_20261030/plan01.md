# Rede E/inicial — abordagem curta no bosque intacto

Executar título e prólogo por teclas reais e declarar uma única chegada ao Bosque dos Sussurros em(800,544), resolvida pelo fluxo nativo. A bancada não percorre a campanha anterior. Após essa chegada, não altera pés, mapa, relógio, sementes aleatórias, insetos, fases ou recursos.

O controlador inspeciona a navegação e os insetos atuais, registra candidatos e recusas e escolhe a rota viável mais curta. A primeira aproximação tenta ficar a24pixels do inseto para observar um possível erro por proximidade excessiva. Se essa rota não existe, pode começar diretamente pela boca. Após um erro, anda/recuar/realinha por WASD até colocar a boca própria perto do inseto. A meta observada é renovada no máximo duas vezes por segundo; a locomoção continua exclusivamente por input e colisão nativos. Não ajusta entidades ou poses por quadro.

Limites fechados:1200passos a60Hz (20segundos simulados), duas ações, sem Shift/dash. O identificador observado orienta apenas a navegação; o evento160ms escolhe o inseto vivo atual por sua própria abertura/LOS/ordem. Outro inseto capturado naturalmente é registrado, sem forçar a escolha antiga. Nenhuma captura no orçamento gera `bounded_not_demonstrated`, sem aprovação ou expansão da família.

A cada ação, registrar antes/depois do contato e recuperação360ms, posição corrente dos insetos, decisão real, energia, remoção, coleção, inventário e naturezaXP. Um acerto cobra3 somente no contato; um erro não cobra. Manter colisores, recursos, bases/fases/IDs e geometria dos props idênticos. A única exclusão do fingerprint é `occlusion_alpha`, que o sistema nativo altera ao passar atrás do cenário; não é editado pela bancada.

CPU primeiro. Só se houver demonstração e invariantes válidos, capturar a mesma bancada com poucas imagens originais (chegada, posicionamento, antes/depois e recuperação; até9imagens). Não repete a galeria de arte nem a matriz cartesiana. Esta é condução assistida por dados e input real; não prova jogador humano sem ajuda, descoberta da vila, universalidade, FPS, outras vistas ou publicação normal.
