# Vozes do vale · Ensaio de renderização

Godot 4.7.2 Compatibility, Mesa llvmpipe, Xvfb, 960 × 540, 28 habitantes na demonstração. Configurações limpas de cada execução. Mesmo roteiro em tests/survey.gd com 5 quadros de aquecimento e 12 cronometrados por vista. Tempo médio em milissegundos. Memória estática do Godot e memória de vídeo informada pelo motor em MiB. O valor de vídeo não representa VRAM física. Início em ms até a primeira posição da câmera.

| Revisão | Estrada | Praça | Alto | Média | FPS | Pior quadro | Chamadas | Início | Estática | Vídeo |
|---|---|---|---|---|---|---|---|---|---|---|
| 0.5.0 | 345.5 | 340.9 | 309.6 | 332.0 | 3.01 | 395.1 | 551/450/385 | 1815 | 130.5 | 103.5 |
| 0.6 em desenvolvimento | 304.3 | 294.9 | 291.6 | 296.9 | 3.37 | 348.3 | 543/440/375 | 1576 | 130.9 | 103.8 |
| 0.6 com uniformes | 298.5 | 360.2 | 263.1 | 307.2 | 3.25 | 486.7 | 543/440/375 | 1314 | 130.9 | 104.3 |
| 0.6.0 final | 333.3 | 289.5 | 262.9 | 295.2 | 3.39 | 559.1 | 543/440/375 | 1297 | 130.8 | 104.3 |

O tempo médio caiu, mas o quadro mais lento da versão final demorou mais que o do controle. Uma amostra de 36 quadros é curta demais para caracterizar o 1% inferior. A variação entre as três passagens da 0.6 mostra o efeito de picos isolados. Na vista da praça a medição intermediária com uniformes foi mais lenta que o controle. O ganho de estabilidade continua em aberto. Não extrapolar os FPS para uma GPU física.

As árvores e casas passam a usar geometria simplificada mais cedo. Na configuração Balanced a troca das árvores ocorre aos 64 m e a das casas aos 44 m. A sombra de casas com segundo nível de detalhe usa somente a silhueta base, sem projetar todos os acabamentos. A economia e o alcance de interação continuam independentes da malha. Verificar a troca de silhuetas e o custo em GPUs integradas na próxima rodada.

Ordem dos logs em docs/audit — before06, pass06, after06 e final06. Para repetir, use um diretório de dados limpo e execute `godot --audio-driver Dummy -s tests/survey.gd -- /tmp/medicao 960 demo`. O teste de 10 mil cidadãos em TEST_RUN.txt mede somente lógica por intervalo.
