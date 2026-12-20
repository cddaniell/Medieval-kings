# KINGS MEDIEVAL
### Pátio de treino · 0.8.0 · protótipo jogável em português brasileiro

Dez pessoas chegaram ao Vale do Trigo. A primeira colheita depende de você. A partida é local, para um jogador, sem conta ou conexão de rede.

**[Baixar o jogo para Windows ou Linux](https://github.com/cddaniell/Medieval-kings/releases/tag/v0.8.0)** · [Vídeo de movimentos](https://raw.githubusercontent.com/cddaniell/Medieval-kings/ca0e5e028f0771daa628663e1ff3e2183101a358/Ajustes.mp4) · [Créditos e licenças](THIRD_PARTY_ASSETS.md)

![A vila do Vale do Trigo em Kings Medieval](art/references/Vale-do-Trigo.png)

## O que experimentar nesta versão

A pé em terceira pessoa, pressione **G** para treinar com a guarda. Você controla o combatente de vermelho. Use **WASD** para se aproximar ou circular, clique com o **botão esquerdo** para golpear e segure **A** ao clicar para inverter o arco. Segure o **botão direito** para erguer o escudo. Use **Espaço** para esquivar na direção escolhida. Sem direção, você recua. A barra verde mostra o fôlego. Solte a defesa para recuperá-lo.

Quatro toques vencem. **Enter** reinicia após o resultado. **G**, **Q** ou **Esc** voltam à campanha, que fica pausada durante o exercício. No modo Pacífico, a guarda permanece como alvo de treino. Os atalhos podem ser trocados em Configurações.

![Duelo na vila, captura no Godot](art/references/Duelo.jpg)

Em **Configurações → Imagem**, escolha o campo de visão e ative a câmera sobre o ombro para explorar a pé. Para o menor custo, selecione **Potato Mode** em Qualidade gráfica. Ele reduz a escala 3D para 65%, a distância de visão para 200 m e a exibição de moradores para 24 m. A simulação continua para toda a população.

Na vila demonstrativa, observe os aventais e as barras ao caminhar e correr. Segure Ctrl para baixar o corpo. Aproxime-se de um morador a pé. Use **F** quando aparecer o nome dele. A resposta considera o trabalho, o carregamento e a disponibilidade atual de materiais. A simulação continua enquanto a mensagem aparece. Para observar os uniformes, vá ao outro lado do rio ou convoque tropas no mapa político. Na visão de perto, observe as expressões, os escudos e as cores de cada grupo.

## Jogar

Extraia **todo** o ZIP. No Windows x86-64 abra `KingsMedieval.exe`. No Linux x86-64 abra `KingsMedieval.x86_64`. Mantenha o arquivo `.pck` de mesmo nome ao lado do executável. A versão de desenvolvimento não possui assinatura digital. O renderizador Compatibility requer driver OpenGL 3.3 ou equivalente. Para reduzir o custo gráfico, abra **Configurações** e clique em **Qualidade gráfica** até chegar a **Ultra Performance**. A primeira execução usa **Balanced**. Em **Configurações → Imagem**, veja a sugestão para seu adaptador, ajuste a escala 3D ou compare os materiais com PBR desligado. A largura selecionada vale para a janela 16∶9. A opção Atual preserva o tamanho corrente.

Para ver o clima, escolha **Visitar vila demonstrativa**, siga a estrada até o moinho e segure **Ctrl** para andar agachado. Em **Esc → Configurações → Imagem → Clima**, alterne entre Natural, Limpo, Chuva e Neve. Volte à partida e espere alguns segundos para a luz e o chão reagirem. Partículas ficam perto do solo. O clima visual forçado não altera a estação agrícola.

A versão usa cinco materiais CC0 do Poly Haven. Autores, URLs e hashes acompanham o jogo em `polyhaven.json`. No código-fonte, consulte `docs/VISUAL_IDENTITY.md`, `docs/polyhaven.json` e `docs/PERFORMANCE_06.md`.

## A cidadela do vale

No menu, escolha **A cidadela do vale** para entrar na vila fortificada no dia 7. A cena começa do alto. Use a roda para aproximar e o botão direito para girar e inclinar a câmera. **V** volta ao fundador. A demonstração usa os espaços das outras visitas. Para começar com dez pessoas, escolha **Novo reino**.

- **B → Muralhas** abre o traçado. Escolha Cortina, Torre final ou Portão. Ajuste a altura e a curvatura antes do segundo clique. O portão pede um trecho reto de pelo menos 12 m. Clique no início e no fim. A próxima seção já começa no último ponto. Aproxime o cursor de uma ponta antiga para unir os trechos.
- Cada clique válido ao fim de um trecho aplica a despesa indicada e ergue a alvenaria. As três alturas são 3,6, 5,2 e 6,8 m. **Q** encerra a linha e depois sai da ferramenta. **Remover último trecho** exige confirmação e recupera metade de cada material, arredondada para baixo. Construa uma pedreira antes de traçar um perímetro longo.
- **Operar portões** mostra os controles nas entradas visíveis. A pé, use **E** perto do arco. A passagem precisa estar desocupada para fechar. Conserve um caminho entre o depósito, os moradores e os postos.
- **M** abre o mapa político. Clique nos domínios. Selecione **Ordens e composição** para ajustar a companhia e o objetivo. Em Normal, convoque seis pessoas livres e selecione Amieiros. Confira o custo antes de confirmar a disputa. **Ver tropas** acompanha o comandante. **Q** solta a câmera. No mapa, os comandos de uma e seis horas avançam toda a economia.
- Uma ocupação é temporária. Para incorporar o domínio, escolha cessão do título antes da declaração e sele a paz após a vitória. Visite **Governo** e confira a lealdade. Em Pacífico, negocie uma compra em **Diplomacia**.

## Conhecer a vila

**Visitar vila demonstrativa** abre uma partida jogável na manhã do dia 5. Há 28 moradores, 5 casas e seis ofícios em produção. Caminhe até o moinho, atravesse o rio pela ponte e visite a padaria a oeste das tendas. Use **F2** para esconder ou recuperar a interface e **V** para ver tudo do alto. A vila foi desenvolvida pelo simulador com os materiais iniciais. Você pode continuar construindo nela. Ela compartilha o intervalo automático com a campanha. Os espaços são separados. Use **Carregar partida → Ver partidas de demonstração** para recuperar uma visita ou a missão de abastecimento.

**Novo reino** abre a escolha da dificuldade. **Fundar o vale** começa o dia 1 com dez moradores e o estoque inicial. **Continuar** considera as campanhas recuperáveis e lê os dois formatos anteriores. Gravações novas usam o formato 3. Guarde cópias das partidas antigas para voltar às versões anteriores.

## Novidades para experimentar

- **A Carta dos Amieiros** fica em **K → Conselho e exércitos**. Clique num brasão para selecionar o domínio. Consulte os prazos e avance uma ou seis horas por vez dentro do conselho. Esses botões também simulam trabalho, consumo e imigração. Os demais diálogos pausam a simulação. Use **Ver a travessia** para centrar o mapa. Em terceira pessoa, siga a estrada a leste da ponte e use **E** na feira do Passo.
- **Acordo pacífico**. Funde o vale em Pacífico e construa a casa administrativa. Escolha Amieiros, entre em Tratados e ofereça um presente de 40 cobres. Clique no tipo até aparecer Compra. Envie a carta, confira e sele o acordo. A garantia de 360 cobres fica retida na assinatura e passa ao senhor em parcelas. O título muda quando a última parcela é paga. Vigie a comida. Configure o governo local e observe a receita e a lealdade. A compra da Margem Leste por 500 cobres é independente.
- **Uma disputa pelo mesmo território**. Inicie uma partida Normal. Selecione Amieiros e abra Exércitos. Reúna seis pessoas livres. Confira o objetivo, declare a disputa e confirme. Veja a marcha com **Ver companhia** ou acompanhe as etapas avançando horas no conselho. Para transferir o título, escolha cessão como objetivo e sele a paz durante a ocupação. A vitória depende da condição da companhia. Há custos mesmo sem expedição. A retirada abre mão do controle provisório.
- **Rivais** ajusta o padrão geral, o perfil local, a agressividade e a frequência. Pacífico afeta todos e exige confirmação de armistício se houver companhia ou guerra. Um acordo pode atrair a atenção de Brumal. Alimentos da caravana ajudam em períodos de escassez.
- **O pão de amanhã**, no menu inicial, abre um exercício isolado com cinco pães. Em **Moradores** selecione Martim e atribua o moinho. Em **I → O pão de amanhã**, acompanhe a farinha e selecione **Seguir**. **Q** solta o acompanhamento. A padaria já tem uma trabalhadora. Para desenvolver a produção depois dos primeiros lotes, construa uma fazenda e dê emprego a um lavrador.
- **Obras**. Clique na construção na vista aérea e escolha cancelar ou demolir. Leia o destino dos materiais antes de confirmar. Reservas voltam ao depósito, carregamentos precisam retornar e material incorporado se perde. Ocupantes, emprego ativo, falta de espaço, travessias concluídas e estruturas originais impedem a remoção.


## Primeiros dez minutos

1. Escolha **Novo reino**. Ande com WASD, olhe com o mouse, corra com Shift e salte com Espaço. Use a roda para afastar a câmera. Solte Shift para voltar a caminhar. Ao soltar a direção durante a corrida, o personagem ainda percorre uma curta distância enquanto freia.
2. Pressione **B**. Casa camponesa já estará selecionada. Mova o mapa com WASD. O terreno aberto a oeste das tendas é um bom começo. Use R para girar, ou segure para ajuste contínuo. Clique com o contorno verde. Uma pessoa livre leva 12 madeiras, 4 pedras e 2 tábuas até a obra. Abra espaço no canteiro se aparecer uma objeção.
3. Pressione **P**. Selecione uma pessoa livre e atribua a vaga **Lenhador**. Q fecha o painel. Observe a madeira aumentar a cada entrega durante o expediente. Use **I** para ver os estoques e clique no posto de trabalho na visão aérea para ver o acumulado.
4. Atribua um moleiro ao moinho existente. Construa uma fazenda e uma padaria e preencha as vagas de lavrador e padeiro. Cada pessoa consome um pão por dia. A caravana vende pão e madeira em **T**. Venda um lote para registrar a primeira exportação.
5. Amplie as moradias. Monte uma serraria e uma pedreira para repor materiais. Construa um caminho de terra e uma casa administrativa. Adquira a Margem Leste em **K** por 500 cobres. Há uma travessia a nordeste do acampamento.
6. Para obter o título de aldeia, chegue à virada do dia com 50 moradores, pelo menos 50 pães após o consumo, um caminho, uma venda, a nova terra e produção já entregue por fazenda, moinho e padaria com trabalhadores. O jogo continua após a meta.

## Teclas adicionais

| Comando | Ação |
|---|---|
| V ou Tab | Alternar entre personagem e vista aérea. Arraste o botão direito para girar e inclinar |
| M | Abrir ou fechar o mapa político |
| B | Construir edificações e muralhas |
| E | Inspecionar a construção próxima ou interagir com o portão |
| F | Conversar com um morador a até 2,75 m. Sem moradores próximos, repete a ação de E |
| 1, 2, 3, 4 | Simulação em 1×, 2×, 5× ou 10×. Um dia dura 240 segundos em 1× |
| Q | Voltar, parar de seguir ou abandonar uma prévia |
| Esc | Fechar o painel atual ou abrir a pausa |
| F2 | Ocultar ou mostrar a interface na exploração e no mapa |
| F5, F3 | Salvamento rápido e diagnóstico |

A construção e a inspeção mantêm o tempo em movimento. Os comandos deste guia usam os padrões. **Configurações → Alterar teclas** permite reatribuir comandos, rejeita duplicatas e oferece restauração.

## Dados da partida

Windows usa `%APPDATA%/Godot/app_userdata/Kings Medieval/`. Linux usa `~/.local/share/godot/app_userdata/Kings Medieval/` por padrão. Há espaços manual, rápido e dois automáticos alternados, com intervalo configurável em minutos. Arquivos `.bak` e `.tmp` participam da recuperação. Guarde cópias externas antes de substituir a versão do protótipo.

## Desenvolver

Importe `project.godot` no Godot 4.7.2 estável e pressione F5 no editor. No terminal Linux, com Godot no PATH, use os comandos abaixo na raiz do projeto.

```sh
godot --headless --editor --quit
./tools/check.sh
./tools/export.sh
```

O último comando requer modelos oficiais de exportação Windows e Linux x86-64. A geração de áudio é opcional. Os arquivos prontos acompanham o projeto. Para recriar o áudio, use Python com NumPy em `tools/score.py`, converta vale e brisa de WAV para Ogg Vorbis e mantenha o loop ativo. O jogo distribuído só depende do motor incorporado e dos dados do pacote.

Os modelos importados e texturas já vêm prontos. As cenas editáveis do Blender e a arte conceitual ficam em `art/source`. As instruções de reconstrução estão em `docs/ART_DIRECTION.md`.

Veja `docs/DEVELOPMENT_STATUS.md` no código-fonte para limites, evidências e próximos passos. Licenças do motor e da fonte acompanham cada distribuição. Modelos, brasão e áudio foram criados para este projeto.
