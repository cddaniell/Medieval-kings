# Estado do desenvolvimento • 0.1.0

Protótipo interno de Kings Medieval — The First Settlement, 13/12/2026. A entrega prioriza a primeira sessão de jogo do documento mestre.

## Implementado e exercitado

- Projeto Godot 4.7.2 Compatibility em GDScript, interface em português, menu com mundo animado e modelos construídos em código.
- Entrada no vale, caminhada, salto, câmera de exploração e vista aérea. Posicionamento e rotação de casa sem grade, aquisição de materiais, montagem e ocupação.
- Moradores persistentes, atribuição de ofícios, transporte físico de lotes, estoque, seis receitas, consumo, comércio básico, crescimento, caminho, ponte e compra da segunda margem.
- Salvamento, restauração durante obra e recuperação por backup quando o principal foi truncado. Teste lógico comparou a continuação de duas partidas, uma delas recarregada.
- Testes de cena, campanha e custo lógico registrados em TEST_RUN.txt. A campanha automatizada atingiu 50 moradores no dia 11 e chegou ao dia 29 com o título, 200 pães, 100 de ânimo, saldos não negativos e o total de cobre preservado. O teste usa ordens diretas na simulação. O teste de cena separado usa eventos de entrada e cliques.
- Pacotes Windows e Linux x86-64. Execução Linux sem interface. Renderização em Linux via Godot e do executável Windows pelo Wine 10 em tela virtual com Mesa llvmpipe. O Wine abriu o vale, gravou com F5 e o executável final carregou a partida pelo menu, retornou ao início e saiu pelo botão Sair com código zero. O adaptador virtual não informou nível de branco SDR. Testes com saída de áudio simulada, sem avaliação auditiva.

## Parcial

- Extensão de 1 km² com detalhe concentrado no centro. A vegetação é carregada por setores. Terreno, estrada principal e grade de navegação permanecem residentes. As colisões são geométricas simplificadas. Cercas, flores, lanternas e alguns adereços podem se sobrepor aos modelos. O mapa usa o mesmo vale em todas as partidas.
- O catálogo oferece 15 construções e caminho. Alguns tipos compartilham modelos. As etapas de montagem e o trabalho são resumidos. Não há garantia de acesso se o jogador cercar o depósito. O indicador de distância da câmera usa amostras e pode atravessar beirais. A rotação da ponte é fixa para cruzar o rio.
- A agricultura depende de posição, poços e inverno. O clima não é simulado. Território vizinho é uma compra de direito de construção. Mercado, armazém e produção usam estoque comunal. O mercado inicial já habilita o comércio. Vagas ocupadas podem exigir liberação de espaço no depósito antes da troca de profissão.
- Som, opções gráficas, remapeamento por arquivo, diagnóstico e dois espaços de salvamento automático implementados. Não foram validados manualmente todos os monitores, dispositivos de áudio, intervalos de salvamento e cenários reais de desligamento. A alternância automática reinicia pelo primeiro espaço ao reabrir o jogo.
- A exportação em isolamento registrou recusas de socket do servidor local do editor. Os processos de exportação terminaram e os pacotes abriram offline. Os relatórios de desempenho não representam GPUs de referência.

## Pendente

Windows nativo e hardware econômico, sessões prolongadas, medições com GPU, regionalização completa, interiores, cavalos, criação de personagem, demolição e cancelamento pós-confirmação, zonas, serviços individuais, logística entre estoques, impostos, famílias dinásticas, reinos independentes, diplomacia, conflitos, modos adicionais, miniaturas e migração de formatos. O catálogo futuro, a revisão histórica e os marcos comerciais estão descritos no roteiro.
