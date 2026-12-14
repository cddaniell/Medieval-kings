# Direção de arte • Vale do Trigo

A estrada leva o olhar da feira até o moinho. Faixas de tecido vermelho e linho separam o comércio das tendas. As grandes empenas com madeira exposta distinguem os edifícios permanentes. O brasão traz três grãos sob uma coroa. A capa do protagonista repete as espigas douradas da heráldica. Uma escala de um metro por unidade permite comparar a porta de cerca de 2 m com o corpo de aproximadamente 1,85 m.

| Material | Referência da paleta |
|---|---|
| Floresta e musgo | #344B35 · #718052 |
| Carvalho e palha | #68472F · #CEB27C |
| Pedra e ferro | #85847A · #383B3B |
| Vinho, ouro e azul | #762D32 · #B79852 · #344C65 |
| Pergaminho, terra e linho | #E6D5AE · #70553C · #E2DED0 |

## Uma pintura em movimento

O tratamento mistura geometria esculpida, paleta em cores de vértice e texturas procedurais com marcas de pincel. A luz do dia atravessa a rua em diagonal. Ao entardecer, lanternas, vidros e a fogueira ganham tons âmbar. A neblina esfria os planos distantes. O relevo do horizonte é desenhado no céu. A água recebe ondas e brilhos suaves. Não há reflexão da cena inteira.

- **Figuras.** A túnica azul e a capa vinho com guarnição dourada identificam o fundador. Botas, bolsa com costuras, camisa, broche, punhos e cabelo são partes da malha. Há seis modelos de moradores com proporções e vestuário próprios. O arquivo GLB do fundador contém 19.854 triângulos antes dos níveis de detalhe da importação. Cada personagem usa uma malha ligada a um esqueleto.
- **Edificações.** A casa varia em largura, profundidade, altura, posição da porta, cor das venezianas e telhado. Lintéis, pranchas, juntas, ferragens, caixilhos em losango, vegetação nas floreiras e placas dão escala. O armazém e o celeiro têm carroças. O telhado e as vigas continuam legíveis de cima. A entrada local fica em +Z. Conferir raio, beiral, fundação e silhueta a cada revisão.
- **Vegetação.** Carvalho, bétula, faia, salgueiro e conífera têm silhuetas distintas no atlas. Flores, capim, espigas e juncos marcam as bordas dos caminhos. As cores mudam com a estação. A geada de inverno é estilizada.
- **Fauna.** Há cavalos, vacas, ovelhas, porcos, cabras, cervos, cães, gatos, lebres, galinhas, patos, gansos e andorinhas. Peixes usam uma malha independente. O movimento dos animais é parte da ambientação. Não existem montaria ou pecuária jogáveis nesta edição.

## Originais e ferramentas

A arte de intenção em `art/source/concept_art/Vale.png` é uma ilustração gerada para orientar a composição. As capturas anteriores estão em `art/references`. Ambos ficam fora da distribuição jogável. O motor desenha o cenário em tempo real.

Os arquivos editáveis são `art/source/blender/people.blend` e `fauna.blend`. Os edifícios são gerados por `craft.gd` e `timber.gd`. As importações GLB, mapas de textura e atlas PNG acompanham o projeto. Jogar ou abrir o projeto não requer os geradores.

Para reconstruir os originais em uma cópia de trabalho, use Blender 4.3.2 e Python 3 com NumPy, Pillow e SciPy. Os comandos recriam arquivos existentes e substituem edições feitas diretamente nas malhas ou nos mapas.

```sh
blender --background --factory-startup -t 2 --python-exit-code 1 --python tools/modeling/people.py
blender --background --factory-startup -t 2 --python-exit-code 1 --python tools/modeling/fauna.py
python3 tools/modeling/ground_palette.py
python3 tools/modeling/grove_atlas.py
python3 tools/baking/pigments.py
godot --headless --editor --quit
```

## Fontes e limites

Não há modelos de terceiros. A fonte DejaVu Serif acompanha a licença Bitstream Vera. Música modal sintetizada em ciclo de 48 segundos, vento, pássaros, passos e sino originais. A validação histórica de vestimentas, encaixes, telhados e implementos agrícolas está pendente. Para a próxima revisão, comparar com iluminuras do Saltério de Luttrell (British Library, Add MS 42130) e levantamentos de edifícios rurais do Weald & Downland Living Museum, anotando data e região antes de adotar detalhes.

## Pelagem e integridade de encaixes em 0.3

A pelagem malhada da vaca, as listras do gato, a sela de cor do cão e a marca traseira do cervo são cores por vértice no corpo contínuo. A geratriz interpola perfis e avalia as manchas no espaço local, com variação entre flancos. Não há lâminas ou esferas brancas extras para simular a tinta. No tronco bovino, o úbere e as quatro tetas são os únicos volumes anatômicos independentes da pele. O arquivo GLB da fauna passou de 1.095.860 para 1.301.220 bytes.

A auditoria inicial identificou dez conjuntos sem contato físico na pose de repouso. Quatro no cavalo, dois no cervo e dois em cada ave aquática. O antigo volume branco da vaca intersectava a pele, o que explica a necessidade de verificar a topologia e inspecionar o contorno além do teste de contato. A revisão inclui botões da sela, traços de focinho e narinas.

Para repetir em uma cópia importada com Blender 4.3 e Godot 4.7.2, execute os comandos abaixo na raiz.

~~~sh
godot --headless -s tests/fauna_pose.gd -- /tmp/posesKM.json
blender -b art/source/blender/fauna.blend --python-exit-code 1 -P tools/modeling/check_fauna.py -- /tmp/posesKM.json
godot --audio-driver Dummy -s tests/animal_views.gd -- /tmp/fauna
~~~

O segundo comando usa conectividade de componentes, limites espaciais, interseção de superfícies e proximidade. São 110 peças, 13 espécies, uma pose base e 16 amostras animadas. Nenhum conjunto desconectado foi detectado na revisão. A auditoria não mede a qualidade de toda interseção, a aderência de cada pata ao terreno ou todos os instantes entre amostras.
