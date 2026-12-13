# Orçamento e medições

## Metas de produto ainda sem validação

| Perfil | Referência | Meta |
|---|---|---|
| Econômico | UHD 620, 8 GB | 720p a 30 FPS |
| Baixo | Vega 8, 8 GB | 900p a 30 FPS |
| Médio | GTX 1050 Ti, 8 GB | 1080p a 60 FPS |
| Alto | GTX 1660, 16 GB | 1080p a 60 FPS |
| Ultra | RTX 3060, 16 GB | 1440p a 60 FPS |

Uma atualização completa tem 33,33 ms a 30 FPS e 16,67 ms a 60 FPS. Almejar menos de 4 GB residentes no econômico e instalação abaixo de 5 GB. Medir RAM do processo, CPU, GPU, tempo de quadro mediano e percentis 95 e 99. F3 informa memória estática do motor, que exclui parte do processo e a VRAM. CPU mostra tempo de processo do Godot. GPU é exibida somente quando o driver disponibiliza medição.

## Amostra de simulação • 0.1.0

Godot 4.7.2 oficial em Linux, máquina virtual AMD EPYC 9V74 com quota de duas CPUs. Uma execução de tests/logic.gd. Média aritmética de 50 chamadas Settlement.tick de 0,2 segundo por cenário. Instrumentação de relógio monotônico em microssegundos. Um vale novo por tamanho. Personagens sem emprego, em rotas locais. Sem renderização, gravação, criação do mundo ou atualização diária no intervalo medido.

| Registros | µs por passo |
|---:|---:|
| 10 | 17,26 |
| 50 | 66,46 |
| 100 | 146,12 |
| 500 | 605,58 |
| 1.000 | 1.231,74 |
| 5.000 | 6.181,50 |
| 10.000 | 13.095,78 |

Com 10 mil pessoas e 10×, 50 passos por segundo exigiriam aproximadamente 655 ms de CPU por segundo **para esta carga isolada**. O custo cresce aproximadamente com a população. Não é evidência de que uma cidade de 10 mil seja jogável. O teste de 50 moradores com cadeias completas é separado. Ver TEST_RUN.txt.

## Escolha do renderizador

Compatibility é o ponto de partida pela cobertura de OpenGL em PCs modestos. Mobile exige suporte aos drivers modernos e será comparado no perfil intermediário. Forward+ só faz sentido se efeitos adicionais justificarem o custo. Não foram executados comparativos entre os três. A captura gráfica desta entrega usou Mesa llvmpipe por software.

A vegetação usa MultiMesh por setor e variante, troca de detalhe de árvores por distância e descarte dos setores afastados. Materiais simples usam cores nos vértices. Sombras têm quatro níveis. A animação individual é reduzida entre 40 e 120 m, para além de 120 m só se atualiza a posição e acima de 300 m a representação é ocultada. O diagnóstico conta modelos ativos, não testa a visibilidade exata de cada pixel. A matriz de navegação permanece residente. Não há ainda orçamento de tempo de fila, streaming de terreno, LOD de casas, resolução dinâmica, lightmaps ou simulação regional agregada. Antes de migrar código para C++, perfilar o custo do A*, montagem de setores e desenhos com o jogo exportado.
