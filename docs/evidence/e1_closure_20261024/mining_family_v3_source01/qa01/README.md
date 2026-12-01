# QA de fonte original v3

Revisão preservada do handoff `518c15ef…abe7`, reader `d0e0363c…2ee3`, antes das correções sucessoras. `audit_source01.py` verificou 85 pins sem divergência, comparou os40 bindings starter com as fixtures pinadas e leu apenas os cabeçalhos PNG dos nove materiais.

Achados concretos em `review01.json`:

- **P1, reader linha191:** canvas de atlas inteira comparado com tamanho de um recorte. Todos os nove materiais reais seriam recusados: E/S200×56 contra40×56; N240×64 contra48×64.
- **P2, teste linhas98–108:** fase e limites de tempo esperados vêm do próprio runtime. Calcular fase/chave/limites a partir das fixtures pinadas e conferir duração/contact separadamente.

Gate restrito: a root pode executar parse/CPU dos oito starters existentes. Nenhuma aprovação de materiais,32pares, Main/GPU, arte, plataforma ou publicação. Revisão da correção precisa de outro recibo; este relatório não se atualiza automaticamente com mudanças posteriores.

Nenhum código do autor foi alterado. Auditoria executada com Python padrão, sem Godot/GUI/serviço e sem escrita de imagem.
