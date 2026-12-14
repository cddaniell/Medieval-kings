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

## Amostra de simulação • 0.2.0

Godot 4.7.2 oficial em Linux, máquina virtual AMD EPYC 9V74 com quota de duas CPUs. Uma execução de tests/logic.gd. Média aritmética de 50 chamadas Settlement.tick de 0,2 segundo por cenário. Instrumentação de relógio monotônico em microssegundos. Um vale novo por tamanho. Personagens sem emprego, em rotas locais. Sem renderização, gravação, criação do mundo ou atualização diária no intervalo medido.

| Registros | µs por passo |
|---:|---:|
| 10 | 17,18 |
| 50 | 66,56 |
| 100 | 127,12 |
| 500 | 597,54 |
| 1.000 | 1.240,12 |
| 5.000 | 6.505,36 |
| 10.000 | 13.060,02 |

Com 10 mil pessoas e 10×, 50 passos por segundo exigiriam aproximadamente 653 ms de CPU por segundo **para esta carga isolada**. O custo cresce aproximadamente com a população. Não é evidência de que uma cidade de 10 mil seja jogável. O teste de 50 moradores com cadeias completas é separado. Ver TEST_RUN.txt.

## Renderização observada • 0.2.0

Em 14 de dezembro de 2026, o Godot 4.7.2 executou `tests/capture.gd` no Linux, com Mesa 25.0.7, llvmpipe, LLVM 19.1.7 e tela virtual. Sem GPU física. Cada amostra contém sete intervalos consecutivos entre sinais de fim de desenho após a captura da vista inicial sem interface. Mesma saída de 1.280 × 720 e dez moradores. A resolução interna do mundo é reduzida no Econômico. Custo de leitura da imagem não incluído. A tela virtual não suportou alterar a sincronização vertical.

| Perfil | Mediana por quadro | Chamadas na captura | Primitivas na captura | Memória estática após a amostra |
|---|---:|---:|---:|---:|
| Médio | 326,894 ms | 518 | 850.570 | 129,6 MiB |
| Econômico | 122,822 ms | 199 | 297.286 | 130,3 MiB |

A renderização por software está abaixo das metas de fluidez. Esta amostra curta ajuda a localizar custos. Nenhum perfil foi validado em hardware de referência. As medições de memória são cumulativas na mesma sessão e incluem caches e recursos previamente carregados. Não são medidas do conjunto residente. Para comparar hardware, gravar séries de quadros mais longas com a mesma câmera e população.

Em diagnóstico intermediário com a mesma vista, antes da divisão da malha de terreno e da revisão das sombras, a mediana com sombras a 68 m foi de 2.115,997 ms com MSAA 2× e 407,562 ms sem MSAA. A forte diferença ocorreu em llvmpipe. Por isso o perfil Médio começa com MSAA desligado. A opção é independente e pode ser reativada.

## Escolha do renderizador

Compatibility é o ponto de partida pela cobertura de OpenGL em PCs modestos. Mobile e Forward+ exigem comparação em drivers modernos. Os três renderizadores ainda não foram comparados diretamente.

| Perfil | Escala 3D solicitada | Sombras | MSAA | Grama |
|---|---:|---:|---:|---|
| Econômico | 75% | desligadas | desligado | desligada |
| Baixo | 90% | 32 m | desligado | esparsa |
| Médio | 100% | 68 m | desligado | intermediária |
| Alto | 100% | 90 m | 2× | completa |
| Ultra | 100% | 120 m | 2× | completa |

O terreno se divide em blocos para descarte fora do campo de visão. As árvores trocam de malha por distância. Casas e oficinas têm silhuetas simplificadas. Os modelos GLB solicitam geração de níveis de detalhe na importação. A vegetação usa MultiMesh por setor e variante. Entre 40 e 120 m o esqueleto de cada morador é atualizado a cada quatro quadros. Acima de 120 m só a posição é atualizada e a representação é ocultada a 300 m. A simulação econômica continua ativa.

Ainda faltam fila com orçamento de tempo, carregamento assíncrono, ocultação por oclusão medida, ajuste dinâmico de resolução, iluminação pré-calculada, redução de animação orientada por visibilidade, cobertura de LOD para todas as estruturas e simulação regional agregada. A malha do terreno e a grade de navegação permanecem residentes. Perfilar o A*, a montagem de setores e o uso real da GPU antes de avaliar C++.

## Rodada 0.3.0 em 14 de dezembro de 2026

Godot 4.7.2 Linux, execução sem interface após reimportação limpa. Média do tempo por passo de lógica em 50 passos do cenário de teste. Dez pessoas levaram 25,30 µs, 50 levaram 71,06 µs, 100 levaram 136,14 µs, 500 levaram 667,66 µs, mil levaram 1.340,60 µs, cinco mil levaram 6.824,96 µs e dez mil levaram 15.909,82 µs. A cena não renderiza esses habitantes. Atingir 30 ou 60 FPS nas máquinas propostas permanece uma meta.

### Experimento de reação à passagem

Execute `godot --headless -s tests/rivals.gd`. Cada caso usa 9.600 passos de 0,2 s, correspondendo a oito dias. São 20 sementes por nível com colheita variável e uma compra idêntica de trânsito por sete dias. As ofertas recebidas foram descartadas. Não foram atribuídas vagas de produção nem convocada a companhia. Em caso de disputa, o teste pede paz após o desfecho. Zero no saldo de pão ao final é consequência dessa ausência de produção e do crescimento demográfico. A coluna de insolvência conta tesouros com saldo final zero. A duração considera disputas encerradas. O perfil Personalizado usa valores iniciais. Medição sob carga compartilhada, inclusive com renderização em paralelo durante parte da amostra.

| Perfil | Casos | Cartas recebidas | Contratos cumpridos | Disputas | Insolvências | Pães finais em média | Horas por disputa | µs por passo |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Pacífico | 20 | 20 | 20 | 0 | 0 | 0.00 | 0.00 | 21.70 |
| Fácil | 20 | 20 | 20 | 6 | 0 | 0.00 | 14.02 | 21.48 |
| Normal | 20 | 20 | 20 | 20 | 0 | 0.00 | 14.02 | 23.47 |
| Difícil | 20 | 20 | 20 | 20 | 0 | 0.00 | 14.02 | 27.52 |
| Muito difícil | 20 | 20 | 20 | 19 | 0 | 0.00 | 14.02 | 27.07 |
| Personalizado | 20 | 20 | 20 | 20 | 0 | 0.00 | 14.02 | 27.15 |

Na primeira rodada houve 20 declarações em todos os perfis com conflito. Após a revisão, a alternativa comercial e a necessidade projetada de reservas influenciaram a decisão. A amostra revela baixa diferenciação em vários perfis. A duração de 14,02 horas foi a mesma nas campanhas encerradas porque o alvo, a distância e a ausência de defesa eram constantes. Este protocolo não mede chance de vitória, desempenho de renderização ou equilíbrio em cenários diferentes.

## Rodada 0.4.0 em 14 de dezembro de 2026

O Godot 4.7.2 importou uma cópia limpa no Linux. O teste `tests/logic.gd` mediu estes tempos médios de lógica em 50 passos. A entrada de dez mil pessoas é sintética. Os resultados não medem FPS ou a capacidade da campanha com esses grupos.

| Habitantes lógicos | µs por passo |
|---:|---:|
| 10 | 19,72 |
| 50 | 71,36 |
| 100 | 154,18 |
| 500 | 676,00 |
| 1.000 | 1.365,60 |
| 5.000 | 6.945,16 |
| 10.000 | 14.630,20 |

O protagonista usa 33.612 triângulos no modelo de maior detalhe. As seis aparências civis usam de 13.712 a 17.512, e os trajes de marcha de 15.380 a 16.564. A combinação do uniforme com o esqueleto existente evita sobrepor duas malhas corporais. O portão requer objetos móveis adicionais. As seções estáticas de alvenaria são agrupadas por trecho, com alcance de desenho de 340 m. Confirmar o traçado faz uma busca por destino ativo e abrir o portão reconstrói a grade. Ambas as operações merecem medição em perímetros muito extensos.

As capturas usam Mesa llvmpipe sobre Xvfb e um relógio fixo. Todas as metas de hardware do documento mestre continuam sem validação em máquinas de referência.
