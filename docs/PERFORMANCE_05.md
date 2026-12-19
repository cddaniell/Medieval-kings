# Ensaio gráfico local · Vale do Trigo

Godot 4.7.2, Compatibility, Mesa llvmpipe em Xvfb, renderização por CPU. Configurações iniciais de cada versão, sem HUD. Três enquadramentos fixos em sequência, cinco quadros de aquecimento e doze amostras por câmera. Média em FPS calculada pelo tempo total. O percentil inferior de 1% com 36 quadros se reduz ao quadro mais lento. Serve apenas de alerta de pico. O vídeo é a estimativa do motor em memória compartilhada. RSS é o pico do processo. Início inclui a criação da cena até o posicionamento e exclui o primeiro desenho.

| Versão | Tamanho | Pessoas | FPS | Pior FPS | ms/quadro | RSS MiB | Vídeo MiB | Início ms | Chamadas por vista |
|---|---|---|---|---|---|---|---|---|---|
|0.4|960×540|28|3.14|2.65|318.6|646.9|89.4|1179|554/452/392|
|0.5|960×540|28|2.96|2.06|338.0|710.7|103.5|1222|551/450/385|
|0.4|720×405|10|4.32|3.56|231.4|606.7|77.5|920|523/442/366|
|0.5|720×405|10|4.14|3.42|241.3|610.2|89.8|1021|519/439/359|

Os ensaios mudam população e resolução juntos. Não isolam o efeito de cada variável. Os tempos de CPU e GPU do viewport em audit/*.log incluem o renderizador por software. Não extrapolar para GPU dedicada. As metas de 30 e 60 FPS continuam abertas. Verificar em hardware físico com sessões longas, V-Sync desativado e câmeras idênticas antes de recomendar requisitos mínimos.

Para repetir, use configurações limpas e execute `godot --audio-driver Dummy -s tests/survey.gd -- /tmp/ensaio 960 demo` ou `720 new` nos dois últimos argumentos. No Linux registre também o pico RSS do processo em KiB. Para o controle, copie o mesmo script para fora do projeto e execute na revisão c191f84. Recrie esta tabela com `python3 tools/studio/report.py`.
