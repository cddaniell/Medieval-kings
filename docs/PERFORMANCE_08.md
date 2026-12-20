# Validação do Pátio de treino

Godot 4.7.2 Compatibility, Mesa llvmpipe em tela virtual 960 × 540. Renderização por CPU. O driver recusou o ajuste de VSync. A vila de demonstração tem 28 habitantes. Cada vista descarta cinco quadros e mede doze. A média de tempo abrange os 36 quadros e o FPS corresponde ao inverso dessa média.

| Versão e perfil | Tempo médio | FPS | Chamadas por vista | Memória estática máxima observada |
|---|---:|---:|---|---:|
| 0.7 Balanced | 294,71 ms | 3,39 | 543 / 440 / 376 | 137.297.484 B |
| 0.8 Balanced | 297,64 ms | 3,36 | 543 / 440 / 376 | 137.562.239 B |
| 0.8 Potato Mode | 132,18 ms | 7,57 | 193 / 165 / 249 | 135.612.540 B |

A amostra do perfil mínimo coincidiu com parte dos testes sem janela. A medição de Balanced precedeu o ajuste da dificuldade do treino. Estes dados cobrem a vila fora de combate. A amostra é curta para avaliar o 1% inferior. O contador de vídeo do llvmpipe não mede uma placa física. As metas de 30 e 60 FPS seguem abertas.

Para reproduzir, execute em um perfil de usuário vazio, com os recursos já importados. O último comando grava preferências no diretório temporário.

    XDG_DATA_HOME=$(mktemp -d) godot --audio-driver Dummy -s tests/survey.gd -- /tmp/vila 960 demo
    XDG_DATA_HOME=$(mktemp -d) godot --audio-driver Dummy -s tests/survey.gd -- /tmp/minimo 960 demo "Potato Mode"

Os registros estão em docs/audit/solo07.log, solo08.log e low08.log. A comparação de câmera usa os mesmos três enquadramentos. A imagem do duelo documenta a nova atividade em separado.

A suíte tools/check.sh executou 18 cenários sem janela. Consulte docs/TEST_RUN.txt. O teste de tecido abrange poses selecionadas. A avaliação de contato ainda precisa incluir todas as posturas de combate e montaria.
A imagem vila08.jpg em docs/audit apresenta em ordem vertical a versão 0.7 Balanced, a 0.8 Balanced e a 0.8 Potato Mode.

## Pacotes

O Linux x86-64 abriu o menu em 960 × 540 com áudio Dummy e encerrou com código 0 após o pedido de fechamento. O Windows x86-64 iniciou sob Wine sem janela por 75 quadros e saiu com código 0. Os dois ZIPs passaram em unzip -tq. Os testes não cobrem o renderizador do Windows nativo.
