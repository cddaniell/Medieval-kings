# Kings Medieval 0.3.0 • Da aldeia à coroa

Edição de desenvolvimento para um jogador, offline, em português brasileiro. Godot 4.7.2 com Compatibility. Verificação em 14 de dezembro de 2026.

## O que já é jogável

- O Vale do Trigo continua com mapa de cerca de 1 km², dez fundadores, meta de 50 pessoas, 15 construções e caminho de terra. É possível caminhar, correr, saltar, trocar de câmera, atribuir ofícios, seguir entregas, negociar, salvar e recarregar.
- A Carta dos Amieiros acrescenta três domínios. O Passo é visitável a leste da ponte. Brumal e Fontel têm simulação agregada e relações comerciais. O mapa do conselho é esquemático. O título dos Amieiros libera construção no entorno do posto. A compra da Margem Leste por 500 cobres continua separada.
- Pacífico, Fácil, Normal, Difícil, Muito difícil e Personalizado. Perfis locais, agressividade, frequência, risco, pressão, memória, paciência e planejamento. A política pode mudar durante a partida. Pacífico pede confirmação ao desmobilizar ou encerrar uma guerra.
- Trânsito, proteção com tributo temporário, união aduaneira bilateral, compra parcelada com garantia integral e pacto defensivo. Cartas, resposta ou contraproposta, recusa, validade, estoque na assinatura, entregas diárias, atraso e ruptura. A escassez altera pedágios. Fontel e Brumal podem firmar contratos de trigo.
- Uma companhia, comandante escolhido entre os livres, remuneração individual, alimentação, deslocamento, pausa da marcha, encontro, disputa, retirada, controle provisório, paz e retorno. A força rival depende de recursos próprios. A cessão depende do objetivo e do desfecho. Há opções de tributo e passagem. Governo local com escolha de política, administrador, lealdade e perda de domínio.
- Missão opcional O pão de amanhã. É possível rastrear o insumo faltante, atribuir um moleiro, importar pão e observar a retomada. Reservas, lotes em processamento e remessas têm contagens separadas.
- Uma prévia de obra testa acesso às portas, mostra saldo e desnível e revalida no clique. Obras podem ser canceladas. Lotes reservados voltam ao estoque, viajantes retornam com a carga e materiais incorporados se perdem. Prédios concluídos só podem ser demolidos quando as proteções permitem.
- A pelagem da vaca, do gato, do cão e do cervo é pintada na pele. Há variação de gestos de trabalho, cargas visíveis, cestos conforme o pão, nova acomodação dos pés e transferência de peso ao frear. O remapeamento de teclas está nas configurações.
- A demonstração e a missão compartilham quatro espaços próprios. Continuar usa o horário do arquivo válido selecionado. A versão 0.3 lê o formato legado e grava o formato 2.

## Evidências desta entrega

Uma cópia exportada do índice do Git, sem cache do editor, foi importada e passou pelos dez programas de teste em tools/check.sh. TEST_RUN.txt preserva a saída. Os testes de lógica e de cliques verificam regras específicas e fluxos de interface.

| Verificação | Resultado observado |
|---|---|
| Campanha | 50 moradores, 200 pães e ânimo 100 no dia 29 |
| Compatibilidade | Leitura das referências 0.1.0 e 0.2.0. Regravação da primeira sem mudança do estado. Compra da margem na segunda antes de ativar o conselho |
| Integridade | Limites de imigração, IDs inválidos, principal truncado, seleção de cópia, demonstrações isoladas, relógio, retorno de carga e troca de teclas |
| Missão | Mesma situação lógica final com origem perto ou longe, lotes de dez passos e recarga durante a entrega. 35 pães após 1.200 passos. Câmera e renderização foram exercitadas separadamente |
| Política | Contraoferta, atraso, garantia, cessão, derrota, retirada, armistício, aliado e restauração em marcha. Campanhas pacífica e por disputa chegaram ao mesmo título |
| Animação | Apoios, parada, corrida, meia-volta e pouso em testes controlados. Auditoria em Blender de 13 espécies, 110 peças e 16 poses mais repouso |
| Distribuição | Pacotes x86-64 Linux e Windows iniciados com e sem interface. Quatro saídas de código zero. Windows executado sob Wine |
| Imagem | Comparação da vaca em três ângulos, rotação isolada, paisagem, caminhada, entrega, marcha e painéis conferidos por capturas. Vídeos com câmera de apresentação, passo fixo, montagem e áudio mixado conforme MOVEMENT.md |

A tela virtual Xvfb usou Mesa llvmpipe. O driver Linux informou ausência de controle de sincronização vertical e o Wine não obteve o nível de branco SDR. Uma primeira gravação longa do vale emitiu aviso de oito objetos e quatro recursos retidos ao encerrar. O script de captura passou a interromper o áudio antes de sair. A captura posterior da entrega encerrou sem esse aviso. O vídeo completo do vale não foi repetido após essa alteração. Os quatro testes de inicialização dos pacotes não apresentaram esse erro. Aderência contínua das patas, ausência global de interseções, precisão das mãos e estabilidade durante muitas horas continuam sem comprovação.

## Limites da versão

- Os perfis usam heurísticas. O teste de oito dias com vinte sementes por perfil mostra pouca separação entre Normal e Difícil neste cenário. Só uma companhia e uma disputa simultânea. O comandante identifica a liderança sem habilidades individuais próprias. A representação local de grupos é simplificada. Sem divisão de exércitos, cerco detalhado, baixas permanentes, prisioneiros ou administração de capitais alternativas.
- O pedido de passagem altera a circulação comercial. A caminhada do jogador pela ponte continua livre. Há três domínios definidos e novos postos evitam sobrepor edifícios preexistentes. Não há outras cidades 3D, diplomacia multilateral geral, direitos militares separados, linhagens, casamentos, sucessão, impostos por classe ou economia doméstica completa.
- Não há reassentamento, remoção de pontes concluídas, traçado curvo, zonas ou colisão perfeita de todos os adereços. A simulação agrícola e as estações continuam simplificadas. Animais são ambientação. Faltam pecuária econômica, montaria, interiores, clima completo e pesquisa histórica ampliada.
- A população da campanha continua limitada a 50. Testes até dez mil medem somente lógica. A grade inteira permanece em memória. A validação de trajetos pode ficar cara com muitos edifícios. Restam testes de falha abrupta, monitores, som em equipamento físico e hardware de referência. Pacotes portáteis de desenvolvimento sem assinatura.

## Três próximas prioridades

1. Variar as decisões rivais com mais cenários de fronteira e alianças. A amostra atual expõe comportamentos repetidos.
2. Medir sessões prolongadas no Windows nativo com GPUs de entrada. Verificar percentis, memória, busca de caminhos e retomada antes de elevar o limite populacional.
3. Consolidar trajetos, poses e interações físicas. Medir deslizamento em curvas e declives e revisar as sobreposições das colunas antes de aumentar o número de grupos.
