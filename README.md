# KINGS MEDIEVAL
### The First Settlement · 0.1.0 · protótipo jogável em português brasileiro

Dez pessoas chegaram ao Vale do Trigo. A primeira colheita depende de você. A partida é local, para um jogador, sem conta ou conexão de rede.

## Jogar

Extraia **todo** o ZIP. No Windows x86-64 abra `KingsMedieval.exe`. No Linux x86-64 abra `KingsMedieval.x86_64`. Mantenha o arquivo `.pck` de mesmo nome ao lado do executável. A versão de desenvolvimento não possui assinatura digital. O renderizador Compatibility requer driver OpenGL 3.3 ou equivalente. Em máquinas lentas, desligue sombras, grama e suavização em Configurações.

## Primeiros dez minutos

1. Escolha **Novo reino**. Ande com WASD, olhe com o mouse, corra com Shift e salte com Espaço. Use a roda para afastar a câmera.
2. Pressione **B**. Casa camponesa já estará selecionada. Mova o mapa com WASD. O terreno aberto a oeste das tendas é um bom começo. Use R para girar, ou segure para ajuste contínuo. Clique com o contorno verde. Uma pessoa livre leva 12 madeiras, 4 pedras e 2 tábuas até a obra. Abra espaço no canteiro se aparecer uma objeção.
3. Pressione **P**. Selecione uma pessoa livre e atribua a vaga **Lenhador**. Q fecha o painel. Observe a madeira aumentar a cada entrega durante o expediente. Use **I** para ver os estoques e clique no posto de trabalho na visão aérea para ver o acumulado.
4. Atribua um moleiro ao moinho existente. Construa uma fazenda e uma padaria e preencha as vagas de lavrador e padeiro. Cada pessoa consome um pão por dia. A caravana vende pão e madeira em **T**. Venda um lote para registrar a primeira exportação.
5. Amplie as moradias. Monte uma serraria e uma pedreira para repor materiais. Construa um caminho de terra e uma casa administrativa. Adquira a Margem Leste em **K** por 500 cobres. Há uma travessia a nordeste do acampamento.
6. Para obter o título de aldeia, chegue à virada do dia com 50 moradores, pelo menos 50 pães após o consumo, um caminho, uma venda, a nova terra e produção já entregue por fazenda, moinho e padaria com trabalhadores. O jogo continua após a meta.

## Teclas adicionais

| Comando | Ação |
|---|---|
| V, Tab ou M | Alternar entre personagem e mapa. Na vista aérea, arraste o botão direito para girar |
| E ou F | Inspecionar a construção próxima |
| 1, 2, 3, 4 | Simulação em 1×, 2×, 5× ou 10×. Um dia dura 240 segundos em 1× |
| Q | Voltar ou abandonar uma prévia. Obras confirmadas ainda não podem ser desfeitas |
| Esc | Fechar o painel atual ou abrir a pausa |
| F5, F3 | Salvamento rápido e diagnóstico |

Os painéis de gestão pausam o mundo. A construção e a inspeção mantêm o tempo em movimento. Os atalhos podem ser trocados no arquivo `teclas.cfg`, com o jogo fechado. Altere os valores entre aspas e evite duplicatas. Os textos da interface continuam mostrando os padrões.

## Dados da partida

Windows usa `%APPDATA%/Godot/app_userdata/Kings Medieval/`. Linux usa `~/.local/share/godot/app_userdata/Kings Medieval/` por padrão. Há espaços manual, rápido e dois automáticos alternados, com intervalo configurável em minutos. Arquivos `.bak` e `.tmp` participam da recuperação. Guarde cópias externas antes de substituir a versão do protótipo.

## Desenvolver

Importe `project.godot` no Godot 4.7.2 estável e pressione F5 no editor. Para terminal Linux com Godot no PATH, execute na raiz:

```sh
godot --headless --editor --quit
./tools/check.sh
./tools/export.sh
```

O último comando requer modelos oficiais de exportação Windows e Linux x86-64. A geração de áudio é opcional. Os arquivos prontos acompanham o projeto. Para recriar, use Python com NumPy em `tools/score.py`, converta vale e brisa de WAV para Ogg Vorbis e mantenha o loop ativo. O jogo distribuído só depende do motor incorporado e dos dados do pacote.

Veja `docs/DEVELOPMENT_STATUS.md` no código-fonte para limites, evidências e próximos passos. Licenças do motor e da fonte acompanham cada distribuição. Modelos, brasão e áudio foram criados para este projeto.
