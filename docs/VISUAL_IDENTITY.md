# Kings Medieval Visual Identity System · Chuva no vale

## Critérios da vila

Uma unidade equivale a um metro. Frente dos edifícios em +Z, chão em Y=0. A porta simples tem abertura visual de 1,01 × 2,02 m. A cobertura de entrada avança cerca de 0,9 m e usa tábuas inclinadas sobre mãos francesas. O ID de cada casa determina a composição. Conservar a implantação nos jogos salvos. Para validar, comparar a silhueta distante com o edifício próximo e testar passagem junto à entrada. A colisão simplificada segue a planta.

A estrada e o moinho orientam a vista na feira. Preservar sombras legíveis entre o carvalho e as fachadas claras. Reservar o vinho e o ouro para heráldica. Partir da paleta de ART_DIRECTION.md. Em moradores, o multiplicador da tintura se concentra no tronco. Cada morador mantém o mesmo material após uma oclusão da câmera. O agachamento interpola a bacia e a coluna e usa o apoio de pés existente. Não reduz o volume de colisão.

## Superfícies

Os cinco conjuntos CC0 em polyhaven.json usam albedo sRGB, normal OpenGL e canais lineares ARM (oclusão, rugosidade e metalicidade). As superfícies escolhidas são dielétricas. O canal azul de ARM não as torna metálicas. UVs projetadas em metros usam derivadas para orientar o relevo. Os mapas 1K têm mipmaps e compressão de vídeo no projeto. O perfil reduzido pode ignorar o relevo. Desligar a opção não descarrega texturas já vinculadas. Em clima natural a fase diária e a estação determinam a precipitação. A umidade altera os caminhos e a luz muda com as nuvens. Não há simulação hidrológica, neve acumulada em telhados ou reflexo de objetos na água.

## Kings Medieval Asset Studio

- Na raiz, Python 3 com Pillow executa `python3 tools/studio/library.py`. O comando confere os hashes dos quinze arquivos, aponta duplicatas e escreve assets.json com tamanhos, dimensões, triângulos e ossos quando disponíveis. A estimativa RGBA é sem compressão e sem mipmaps. Recursos gerados em tempo de execução não são arquivos da biblioteca.
- `--search wood` consulta o catálogo local. `--restore` recupera apenas arquivos ausentes dos endereços oficiais fixados, exige curl e confere SHA-256 antes da troca. A execução do jogo dispensa essas ferramentas. O material usa a licença CC0 de https://polyhaven.com/license. Os metadados de cada conjunto identificam autoria e procedência. A licença da fonte está em assets/interface/LICENSE.txt.
- Para malhas estáticas de procedência conferida, execute `blender -b --factory-startup --python-exit-code 1 -P tools/studio/static.py -- lote.json /tmp/revisao`. Use um diretório novo fora da árvore do jogo. O lote é uma lista JSON com file (OBJ ou GLB relativo ao lote), sha256, author, source, license (Kings Medieval ou CC0-1.0) e height_m. Os metadados são declarações do curador. Conferir a licença original e materiais auxiliares antes de importar.
- O Blender nivela a base, aplica a escala, funde vértices, recalcula normais, cria UV se ausente e exporta detalhe, malha distante acima de 64 faces e caixa de colisão em arquivos separados. Recusa esqueletos, ações e morphs. Revisar UV, dimensões, normais, silhuetas e colisões antes de selecionar o recurso para assets. Não importar automaticamente a caixa como objeto visível. Teste com OBJ procedural de 128 faces no Blender 4.3.2 gerou os três GLBs e altura de 0,40 m. A automação não substitui revisão de topologia.

## Seleção e restrições

Os endereços consultados e respostas estão em audit/sites.log. As consultas a Fab, ambientCG, Sketchfab, BlenderKit, Mixamo e bibliotecas complementares não produziram outros recursos incorporados. A rota de pacotes Quaternius retornou 404 e a consulta Kenney, 403. Uma página acessível não comprova o direito de redistribuição.

O equipamento não expõe GPU NVIDIA. As documentações de Hunyuan3D 2.1, TRELLIS e TRELLIS.2 informam respectivamente 29 GB para forma e textura, 16 GB e 24 GB de memória gráfica. Pesos e licenças comerciais dessas soluções não foram validados. Nenhuma delas foi instalada. O complemento opcional Blender MCP permite execução de código recebido. O processamento local por arquivo evita iniciar esse serviço.

## Revisão

Comparacao.jpg na entrega mostra 0.4 à esquerda e 0.5 à direita, com estrada, feira, vista aérea e início de campanha. Os horários e poses são aproximados devido à execução em tempo real. Critérios para o próximo passe incluem custo do relevo em GPU integrada, faces e mãos, contato das ferramentas, transição da montaria e colisão de grupos. A arte atual permanece estilizada.
