# Movimento • The Living Valley

## Controles e resposta

O controle em terceira pessoa usa a direção da câmera. WASD escolhe o rumo, Shift acelera e Espaço inicia o salto. Soltar a direção inicia a frenagem. Trocar para a câmera aérea interrompe o deslocamento do fundador. O ritmo do protagonista é independente da velocidade de produção.

| Parâmetro | Valor inicial |
|---|---|
| Caminhada | 1,72 m/s |
| Corrida | 4,95 m/s |
| Aceleração para andar e correr | 7,4 e 10,5 m/s² |
| Frenagem em solo | 15,7 m/s² |
| Controle no ar | 2,8 m/s² |
| Distância de um ciclo completo | Cerca de 1,53 m andando e 3,26 m correndo |
| Alcance nominal de coxa e perna | 0,420 e 0,406 m |

A partir da velocidade máxima em terreno plano e livre, a desaceleração ideal dura cerca de 0,32 s e percorre 0,78 m. Esses dois números são estimativas cinemáticas. O resultado discreto varia com o intervalo dos quadros. O movimento usa deslocamento médio durante o passo e subdivisões de até 16 cm para verificar obstáculos. O passo visual usa o avanço efetivo após as colisões.

## Poses

Cada ciclo alterna apoio, retirada do calcanhar, avanço da perna e novo contato. A função de apoio encurta na corrida. O controlador guarda a posição mundial do tornozelo no início da fase de apoio, solta o vínculo antes da saída e reduz sua influência em curvas ou diferenças bruscas de velocidade. As pernas usam cinemática inversa de dois segmentos. A direção de flexão do joelho vem do eixo frontal do corpo. A altura de cada tornozelo considera Land e o plano do tabuleiro das pontes. Ao soltar a direção, os pés voltam para uma base ligeiramente assimétrica em dois tempos. A bacia redistribui o peso, os ombros relaxam e a bolsa e a capa perdem o balanço gradualmente.

Há 26 ossos no fundador e 23 por modelo de morador. A respiração afeta mãos, peito e braços. A cabeça faz pequenas mudanças de direção no repouso. O ritmo da parte superior do corpo varia com a carga, o trabalho, a velocidade e o salto. O som de contato é emitido pela mudança de fase e pelo pouso. O timbre varia entre trilhas e campo.

A posição dos moradores acompanha o estado lógico com aproximação gradual. Ao passar pelo fundador, um deslocamento visual curto abre espaço perto da câmera. A movimentação dos animais terrestres alterna marcha, curva e descanso. O deslocamento real controla o ciclo das patas. As andorinhas alternam batidas e planeio. As aves aquáticas e os peixes oscilam com ritmos diferentes. As pás do moinho ganham e perdem velocidade por aproximação gradual.

## Verificação

O teste `tests/motion.gd` aciona W por dois segundos, mantém Shift e W por mais dois, solta ambas as teclas e observa a estabilização. Ele percorre o mesmo corredor de campo com passos fixos de 1/30, 1/60 e 1/120 s. Confere aceleração, limites de velocidade, repouso, flexão no pouso, contatos, rotações, deslocamento longitudinal do tornozelo esquerdo na parte estável do apoio e variação vertical da bacia. Os números registrados em TEST_RUN.txt são testes de cálculo. Não medem a cadência de renderização nem toda a superfície das solas.

O vídeo de 21 segundos é reconstruído por `tools/reel.sh` em Linux com Godot, uma tela gráfica, Python 3 e FFmpeg. A primeira vista usa a câmera normal. A câmera lateral acompanha um percurso controlado por teclado simulado. O restante usa câmeras de apresentação dentro do vale. O tempo é fixo em 30 amostras por segundo. Música, vento e passos do jogo são mixados na codificação do vídeo. O áudio dos passos usa os instantes de contato do mesmo percurso. A taxa do vídeo é independente da velocidade de renderização do computador.

## Limites

A animação é procedural. A posição dos pés usa a função de altura do mapa e pode apresentar pequenos deslizamentos em giros rápidos, mudanças de inclinação e bordas da ponte. Não há simulação física completa de tecidos, captura de movimento ou colisão detalhada de mãos com equipamentos. Os gestos de trabalho são genéricos. Os moradores ainda podem se cruzar. A fauna é uma camada visual com trajetos locais. Os estados de pose transitórios são reconstruídos ao carregar uma partida.

## Revisão 0.3

A acomodação dos pés dura de 350 a 480 ms conforme a corrida acumulada. A bacia transfere peso para o pé de apoio e a segunda aproximação começa após 45% desse período. Braços e cabeça acompanham ritmos específicos de trabalho. Os volumes distinguem madeira, tábuas, pão, pedra, trigo e farinha. A condição de parada, a meia-volta, o pouso e os apoios são exercitados pelo teste de movimento com passos fixos.

Movimento.mp4 combina o percurso lateral da versão 0.2 e uma nova captura em 0.3, além da aproximação da padaria e do acompanhamento do moleiro. A fase de movimento e a câmera têm pequenas diferenças entre tomadas. Vale.mp4 usa câmera de apresentação a 30 passos por segundo, com corte para uma companhia já em marcha. O áudio foi mixado com os sons originais do projeto. Conselho.mp4 monta capturas da interface de duas campanhas em sequência e da missão do pão. Esses vídeos não medem a taxa de quadros em tempo real.

## 0.6 • Vozes do vale

Lids e Brow são filhos da cabeça nos quinze GLBs. A primeira junta comprime verticalmente o conjunto visível do olho, a segunda desloca as sobrancelhas alguns milímetros. Os ciclos dependem da identidade e do tempo local. Abaixo de 12 m da câmera, o morador volta a atualizar essas juntas. A saudação dura 1,8 s e preserva a trajetória. Não há reconhecimento ou síntese de fala.

Os equipamentos pertencem à malha do uniforme, com a espada ligada a HandR e o escudo a HandL. Guard e clash são pesos suavizados. A orientação de confronto já definida pelo exército aciona a preparação, o golpe e a recuperação com fases diferentes por ator. O resultado permanece na simulação de campanha. O cavaleiro usa a pose de montaria, que sobrepõe os braços. Não há detecção de impacto da lâmina, transição de saque ou pareamento físico dos adversários.

Para reconstruir os personagens use o comando do cabeçalho de tools/modeling/people.py no Blender 4.3.2. Reimporte no Godot e execute tools/check.sh. Para inspecionar em luz fixa, execute `godot --audio-driver Dummy -s tests/portrait.gd -- /tmp/retrato`. Para os 232 quadros da demonstração use `godot --audio-driver Dummy -s tests/atelier.gd -- /tmp/atelie` e depois `ffmpeg -framerate 24 -i /tmp/atelie/%04d.png -pix_fmt yuv420p -c:v libx264 -crf 17 -movflags +faststart Atelie.mp4`. A cadência do vídeo é definida pela exportação quadro a quadro.

## 0.7 • Modelagem e folgas

Blender usa metros e Z vertical. O gerador modela manga e bota ao redor de cada articulação. A barra, o avental e o filete de cor usam as mesmas posições e pesos. Cada face pertence a um único painel. Duplicação na costura só se aplica à cor. O peitilho dos moradores acompanha a malha da blusa. As partes internas da calça e da camisa sob o traje foram encurtadas. O capote do fundador tem menos balanço e uma única aba. A bolsa fica mais próxima do cinto.

O esqueleto compartilha DrapeFront, DrapeBack, EdgeFront e EdgeBack. A cadeia de apoio calcula joelhos e calcanhares no referencial da bacia. O vestido comprido usa os quatro controles para acomodar o avanço do joelho e a elevação dos pés. Os trajes curtos recebem peso gradual da coxa até a barra. Uniformes usam as mesmas juntas para preservar a troca sem trocar a árvore de ossos. O cavaleiro afasta as mãos e abre as pernas de acordo com a largura da sela.

Em terceira pessoa, a câmera testa o segmento interpolado a cada 14 cm. Para o jogador, sete espécies têm perfis elípticos rotacionados, com saída permitida caso a partida seja restaurada em sobreposição. A separação visual considera até 24 moradores civis em 6 m ao redor do jogador. Os ajustes locais respeitam a simulação, sem mudar rotas, produção ou a titularidade das mercadorias.

### Reprodução

- `godot --audio-driver Dummy -s tests/fit.gd -- /tmp/trajes` gera seis vistas de quatro personagens.
- `godot --audio-driver Dummy -s tests/saddle.gd -- /tmp/sela` gera quatro ângulos da montaria.
- `godot --audio-driver Dummy -s tests/dress_reel.gd -- /tmp/movimento` gera 240 quadros. Para codificar use `ffmpeg -framerate 24 -i /tmp/movimento/%04d.png -c:v libx264 -crf 16 -pix_fmt yuv420p filme.mp4`.
- O teste tailoring verifica os limites das juntas em 360 poses, troca de roupa, distância entre moradores, rotação da área de colisão do cavalo, saída de sobreposição e câmera junto a um tronco. Não compara triângulos de todas as peças.
