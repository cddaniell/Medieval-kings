# Kings Medieval 0.8.0 • Pátio de treino

O treino G usa dois personagens equipados da biblioteca local. A câmera acompanha o oponente. O guarda decide quando bloquear, atacar ou se afastar. Em Personalizado, o intervalo de decisão usa o planejamento do conselho. Não há dano ou recompensa na campanha.

A lógica de fases e fôlego está em systems/combat/fencer.gd. As poses em scenes/player/fencing.gd deformam a base e a ponta da lâmina pelo osso HandR. Entre 340 e 550 ms, cada subpasso testa a distância entre a lâmina e a cápsula do alvo. Um toque encerra a janela. A guarda usa orientação e tempo de elevação. O som de cada contato é sintetizado localmente.

Limites atuais incluem a cápsula única, o bloqueio sem colisão da malha do escudo e o uso de um representante equipado no lugar do fundador. O treino pausa a campanha e oculta os moradores temporariamente. Algumas combinações de postura ainda podem atravessar tecidos ou escudos. As poses são procedurais. A consulta ao servidor da CMU expirou e nenhum movimento externo foi incorporado. Faltam captura humana, integração do combate individual às guerras, física de queda e validação em GPUs dedicadas. A meta visual de 200% permanece sem comprovação.

## Histórico de entregas

# Kings Medieval 0.7.0 • Trajes do vale

Protótipo offline em Godot 4.7.2 Compatibility, para PC. Esta versão preserva os arquivos de desenvolvimento e as fontes do Blender.

## O que mudou

Os 15 modelos receberam ajustes de proporção. Antes, a blusa podia atravessar o avental e a bota aparecia pela saia durante a corrida. Agora as cores do painel compartilham posições e pesos na mesma superfície. A saia acompanha joelhos e tornozelos. As bolsas e mangas foram redimensionadas. O cavaleiro abre mais as pernas e afasta o escudo do pescoço da montaria. A câmera verifica a trajetória interpolada e o jogador respeita o espaço dos animais maiores. Detalhes em [MOVEMENT.md](MOVEMENT.md).

## Validação

- 17 testes do jogo passaram. Confira [TEST_RUN.txt](TEST_RUN.txt). O teste de vestuário percorreu 360 poses e verificou limites de deslocamento, troca de uniformes, afastamento, cavalo e tronco.
- A verificação independente em Python encontrou 996 posições de cores distintas com os mesmos pesos de animação. Consulte [seams07.log](audit/seams07.log). Não houve varredura exaustiva de interseções de triângulos.
- A primeira tentativa de fechar automaticamente a janela Linux atingiu o limite de tempo. Na repetição isolada a janela abriu e encerrou com código zero. O pacote Windows iniciou sem renderização por 75 quadros no Wine com código zero. O Wine registrou avisos de serviço Bluetooth e TLS de thread. Windows nativo segue sem teste.
- A captura em [solo07.log](audit/solo07.log) mediu 36 quadros da vila com 28 moradores a 960 × 540 em llvmpipe. Média de 294,7 ms por quadro, 3,39 FPS e 543, 440 e 376 chamadas de desenho. A primeira medição em paralelo com o jogo foi descartada da comparação por contenção de CPU. Não há medição de VRAM física.

O estilo permanece semirrealista. Ainda podem ocorrer contatos indevidos em multidões, poses extremas e terreno irregular. O combate continua estratégico. A nova etapa de combate corporal e fotorrealismo permanece em desenvolvimento.

---

# Kings Medieval 0.6.0 • Vozes do vale

19 de dezembro de 2026. Protótipo offline em português brasileiro, Godot 4.7.2 Compatibility.

## Entregue e testado

Quinze modelos humanos reconstruídos a partir do arquivo de geração em Blender. O véu de Leonor deixava partes das sobrancelhas encobertas. A abertura agora acompanha as laterais do rosto. Sete bases variam em mandíbula, boca, olhos, projeção do nariz e marcas de idade. Os dois grupos armados usam escudos de cores próprias. Uma primeira pose inclinava a superfície para cima. Ajustamos a rotação do punho e repetimos as capturas.

O comando F consulta um morador próximo. As falas usam os dados da simulação. O teste valida, entre outros casos, a falta e a reposição de farinha na padaria sem alterar o estado do mundo pela conversa. A fala é uma resposta curta em texto. Não há dublagem ou conversas ramificadas.

As dezesseis rotinas em tools/check.sh concluíram com código zero. TEST_RUN.txt registra a execução. No Linux a janela abriu com o menu 0.6.0 em Xvfb. O primeiro teste automático com --verbose atingiu o limite de 65 segundos ao solicitar fechamento. Repetido em modo normal após nove segundos de inicialização, fechou pela janela com código zero. A causa do primeiro atraso não foi isolada. O driver da tela virtual não aceita a alteração de V-Sync. A exportação Windows iniciou em Wine sem interface por 75 quadros e encerrou com código zero. O serviço Bluetooth do Wine não iniciou. Não houve teste em Windows nativo.

## Limites desta versão

A prévia Atelie.mp4 mostra as mesmas malhas e animações do jogo em uma cena de teste com câmera próxima e luz fixa. Não é uma medição em tempo real. Não há captura facial, colisão entre armas ou garantia contra toda interpenetração. O acionamento do golpe é visual e preserva o cálculo estratégico. O teste gráfico curto indica queda no tempo médio e piora no pico. Validar estabilidade, transições de detalhe, sombras e encerramento em computadores físicos. Ver PERFORMANCE_06.md e MOVEMENT.md. A fauna, a montaria e a campanha conservam as limitações da versão anterior.

---

# Kings Medieval 0.5.0 • Chuva no vale

19 de dezembro de 2026. Protótipo offline para Windows e Linux. O conteúdo da versão anterior permanece no jogo.

## Implementado e conferido

- Materiais para cinco superfícies, quinze mapas CC0 verificados, relevo próximo, estrada úmida, iluminação por cobertura de nuvens, chuva e neve. Tela Imagem e cinco perfis com recomendação heurística por adaptador.
- Variações de casas e tecidos. Ctrl reduz velocidade, abaixa o corpo e acompanha a altura com a câmera. Tecla fixa nesta versão.
- Quatorze cenários em tools/check.sh concluíram com código zero. TEST_RUN.txt registra os resultados. Validação gráfica da vila e da janela de configuração em Mesa. O executável Linux exibiu o menu e fechou pela janela. O executável Windows iniciou via Wine sem renderização durante 75 quadros. O serviço Bluetooth do Wine falhou, sem erro do Godot. A sessão Xvfb não suporta alterar V-Sync.
- O comparativo em PERFORMANCE_05.md mostra uma regressão de tempo de quadro nas duas cargas. Na vila, o pico de RAM passou de 647 a 711 MiB. As metas em hardware físico não estão validadas.

## Correções e pendências

Habilitamos mipmaps nos materiais locais, aumentamos o alcance mínimo dos perfis para a câmera elevada e corrigimos o número fixo da versão no menu. A verificação de oclusão passou a exigir a tintura individual restaurada. Uma saída forçada com --quit-after durante reprodução sonora deixou quatro recursos ativos. O fechamento regular com a janela encerrou sem esse erro. Permanecem testes de encerramento abrupto e de longa duração.

Esta edição não conclui a remodelagem de todo o elenco e fauna, os veículos, todas as animações, streaming integral, revisão de todas as combinações, geração por IA ou validação em Windows nativo. Persistem os limites de campanha da edição anterior. Consulte VISUAL_IDENTITY.md para as ferramentas e licenças.

---

# Kings Medieval 0.4.0 • A cidadela do vale

Edição de desenvolvimento para um jogador, offline, em português brasileiro. Godot 4.7.2 com Compatibility. Verificação em 14 de dezembro de 2026.

## Novidades jogáveis

- **A cidadela do vale** abre uma campanha de demonstração no dia 7, com 38 moradores nesta semente. A simulação desenvolve a vila, acumula materiais e paga 117 pedras e 65 madeiras em oito trechos. Os três portões podem ser operados pelo traçado ou a pé.
- **B → Muralhas** oferece encaixe, cinco opções de curva incluindo a reta, três alturas, torre, portão, previsão de custo e remoção do último trecho. O desnível do solo é acompanhado por módulos escalonados. Cada trecho é construído imediatamente. Portões fechados afetam rotas.
- **M** mostra o mapa político ilustrado. Seleção por área, diplomacia, aliados, convocação, marcha, ocupação e título utilizam o mesmo estado do conselho. A interface permite avançar horas enquanto a partida está pausada.
- Civil e convocado compartilham esqueleto. Seis trajes do vale e dois da guarda. O comandante aparece montado a partir de seis convocados. A apresentação rival usa uma montaria em disputas com quatro ou mais guardas. A presença visual do cavalo não altera o resultado.

## O que já é jogável

- O Vale do Trigo continua com mapa de cerca de 1 km², dez fundadores, meta de 50 pessoas, 15 construções e caminho de terra. É possível caminhar, correr, saltar, trocar de câmera, atribuir ofícios, seguir entregas, negociar, salvar e recarregar.
- A Carta dos Amieiros acrescenta três domínios. O Passo é visitável a leste da ponte. Brumal e Fontel têm simulação agregada e relações comerciais. O minimapa do conselho é esquemático. O título dos Amieiros libera construção no entorno do posto. A compra da Margem Leste por 500 cobres continua separada.
- Pacífico, Fácil, Normal, Difícil, Muito difícil e Personalizado. Perfis locais, agressividade, frequência, risco, pressão, memória, paciência e planejamento. A política pode mudar durante a partida. Pacífico pede confirmação ao desmobilizar ou encerrar uma guerra.
- Trânsito, proteção com tributo temporário, união aduaneira bilateral, compra parcelada com garantia integral e pacto defensivo. Cartas, resposta ou contraproposta, recusa, validade, estoque na assinatura, entregas diárias, atraso e ruptura. A escassez altera pedágios. Fontel e Brumal podem firmar contratos de trigo.
- Uma companhia, comandante escolhido entre os livres, remuneração individual, alimentação, deslocamento, pausa da marcha, encontro, disputa, retirada, controle provisório, paz e retorno. A força rival depende de recursos próprios. A cessão depende do objetivo e do desfecho. Há opções de tributo e passagem. Governo local com escolha de política, administrador, lealdade e perda de domínio.
- Missão opcional O pão de amanhã. É possível rastrear o insumo faltante, atribuir um moleiro, importar pão e observar a retomada. Reservas, lotes em processamento e remessas têm contagens separadas.
- Uma prévia de obra testa acesso às portas, mostra saldo e desnível e revalida no clique. Obras podem ser canceladas. Lotes reservados voltam ao estoque, viajantes retornam com a carga e materiais incorporados se perdem. Prédios concluídos só podem ser demolidos quando as proteções permitem.
- A pelagem da vaca, do gato, do cão e do cervo é pintada na pele. Há variação de gestos de trabalho, cargas visíveis, cestos conforme o pão, nova acomodação dos pés e transferência de peso ao frear. O remapeamento de teclas está nas configurações.
- A demonstração e a missão compartilham quatro espaços próprios. Continuar usa o horário do arquivo válido selecionado. A versão 0.4 lê os formatos 1 e 2 e grava o formato 3.

## Verificações da versão 0.4.0

A importação de uma cópia limpa pelo Godot 4.7.2 concluiu sem falhas de importação. Os 13 programas em `tools/check.sh` passaram. A saída está em `docs/TEST_RUN.txt`. As verificações desta rodada incluem as seguintes.

| Cenário | Resultado observado |
|---|---|
| Muralhas | Custo, curva, encaixe, bloqueio de casa, acesso, rejeição de fechamento sem saída, passagem central e recuperação parcial após remoção |
| Portões | Fechamento negado com jogador no meio, estado fechado persistido, abertura e operação pelos controles do editor |
| Cidadela | Oito trechos pagos. Geração de 50 destinos acessíveis distintos. Doze convocados de fato atravessaram, chegaram a posições distintas, venceram a disputa simulada e retornaram |
| Mapa | Seleção dos três vizinhos, convocação de seis moradores, confirmação, marcha, ocupação temporária, cessão e recarga. Os seis trajes civis foram restabelecidos |
| Campanha | A simulação de referência alcançou a meta de 50 habitantes. O teste de até dez mil habitantes mediu apenas lógica |
| Imagem | Cenas de estúdio, prévia, abertura, portão fechado, mapa e mudança de domínio conferidos em capturas. Clipe de 480 quadros com simulação acelerada em alguns trechos, câmera de apresentação e música mixada |
| Pacotes | Windows x86-64 sob Wine e Linux x86-64 iniciaram com e sem interface. A tela virtual usou Mesa llvmpipe. Windows nativo e GPUs de referência continuam pendentes |

No executável Linux, o encerramento imposto pelo motor com `--quit-after 12` e áudio Dummy reproduziu um aviso de oito objetos e quatro recursos retidos. O registro detalhado apontou as duas faixas Ogg e suas estruturas de reprodução. O fechamento normal via mensagem de janela, que para os canais antes de sair, retornou código zero sem esse aviso. O encerramento automático do motor continua sendo uma limitação dos testes. O driver virtual Linux não ofereceu controle da sincronização vertical e o Wine indicou ausência de nível de branco SDR.

## Evidências da versão 0.3

O registro anterior, disponível na versão v0.3.0 do Git, cobria dez programas de teste. Os testes de lógica e de cliques verificam regras específicas e fluxos de interface.

| Verificação | Resultado observado |
|---|---|
| Campanha | 50 moradores, 200 pães e ânimo 100 no dia 29 |
| Compatibilidade | Leitura das referências 0.1.0 e 0.2.0. Regravação da primeira sem mudança do estado. Compra da margem na segunda antes de ativar o conselho |
| Integridade | Limites de imigração, IDs inválidos, principal truncado, seleção de cópia, demonstrações isoladas, relógio, retorno de carga e troca de teclas |
| Missão | Mesma situação lógica final com origem perto ou longe, lotes de dez passos e recarga durante a entrega. 35 pães após 1.200 passos. Câmera e renderização foram exercitadas separadamente |
| Política | Contraoferta, atraso, garantia, cessão, derrota, retirada, armistício, aliado e restauração em marcha. Campanhas pacífica e por disputa chegaram ao mesmo título |
| Animação | Apoios, parada, corrida, meia-volta e pouso em testes controlados. Auditoria em Blender de 13 espécies, 110 peças e 16 poses mais repouso |
| Distribuição | Pacotes x86-64 Linux e Windows iniciados com e sem interface. Quatro saídas de código zero. Windows executado sob Wine |
| Imagem | Comparação da vaca em três ângulos, rotação isolada, paisagem, caminhada, entrega, marcha e painéis conferidos por capturas. Vídeos com câmera de apresentação, passo fixo, montagem e áudio mixado conforme MOVEMENT.md |

A tela virtual Xvfb usou Mesa llvmpipe. O driver Linux informou ausência de controle de sincronização vertical e o Wine não obteve o nível de branco SDR. Uma primeira gravação longa do vale emitiu aviso de oito objetos e quatro recursos retidos ao encerrar. O script de captura passou a interromper o áudio antes de sair. A captura posterior da entrega encerrou sem esse aviso. O vídeo completo do vale não foi repetido após essa alteração. Os quatro testes de inicialização dos pacotes não apresentaram esse erro. Aderência contínua das patas, ausência global de interseções, precisão das mãos e estabilidade durante muitas horas continuam sem comprovação.

## Limites da versão

- O mapa político é uma representação regional. Não se pode editar o relevo, caminhar sobre as muralhas nem organizar um cerco. A altura ajusta a arquitetura. A disputa é estratégica e a movimentação em cena representa o encontro. Não há combate individual jogável. As forças distantes são representadas no Passo e no mapa.
- A troca dos trajes e a entrada na sela são imediatas. Pode haver interseções em movimento, sobretudo no acesso à ponte, em grupos grandes e nas mãos do cavaleiro. Os cavalos voltam ao pasto ao fim do serviço. Só os moradores locais usam a navegação pela grade. A representação de uma coluna rival em trânsito é aproximada.

- Os perfis usam heurísticas. O teste de oito dias com vinte sementes por perfil mostra pouca separação entre Normal e Difícil neste cenário. Só uma companhia e uma disputa simultânea. O comandante identifica a liderança sem habilidades individuais próprias. A representação local de grupos é simplificada. Sem divisão de exércitos, cerco detalhado, baixas permanentes, prisioneiros ou administração de capitais alternativas.
- O pedido de passagem altera a circulação comercial. A caminhada do jogador pela ponte continua livre. Há três domínios definidos e novos postos evitam sobrepor edifícios preexistentes. Não há outras cidades 3D, diplomacia multilateral geral, direitos militares separados, linhagens, casamentos, sucessão, impostos por classe ou economia doméstica completa.
- Não há reassentamento, remoção de pontes concluídas, estradas curvas, zonas ou colisão perfeita de todos os adereços. A simulação agrícola e as estações continuam simplificadas. Animais são ambientação. Faltam pecuária econômica, montaria controlada pelo jogador, interiores, clima completo e pesquisa histórica ampliada.
- A população da campanha continua limitada a 50. Testes até dez mil medem somente lógica. A grade inteira permanece em memória. A validação de trajetos pode ficar cara com muitos edifícios. Restam testes de falha abrupta, monitores, som em equipamento físico e hardware de referência. Pacotes portáteis de desenvolvimento sem assinatura.

## Três próximas prioridades

1. Variar as decisões rivais com mais cenários de fronteira e alianças. A amostra atual expõe comportamentos repetidos.
2. Medir sessões prolongadas no Windows nativo com GPUs de entrada. Verificar percentis, memória, busca de caminhos e retomada antes de elevar o limite populacional.
3. Consolidar trajetos, poses e interações físicas. Medir deslizamento em curvas e declives e revisar as sobreposições das colunas antes de aumentar o número de grupos.
