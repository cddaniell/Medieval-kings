# Arquitetura da versão 0.3

A cena principal instancia os módulos e recebe comandos. O estado autoritativo é o dicionário de Settlement. Nenhum Node, referência gráfica ou relógio da GPU é serializado. As posições persistentes usam Vector2 (X, Z). A projeção tridimensional consulta Land. A semente 1367 controla a decoração do vale.

| Módulo | Responsabilidade e contrato |
|---|---|
| Settlement | Valida ordens, coordena relógio, conclusão, crescimento e emite changed e message |
| Catalog | Dados de projetos, receitas, nomes e saldos iniciais |
| Ledger | Transferências, capacidade, consumo e preço |
| Work | Deslocamento em rota, estados individuais, carga e conversão |
| Routes | AStarGrid2D com passo de 1 m, obstáculos, ocupação de pontes e velocidade local |
| Valley, Craft, Geometry | Geração visual, setores de vegetação de 50 m, composição das estruturas e luz |
| Traveler, ViewRig | Representação interpolada, movimento e câmera |
| Hud, Parchment | Leitura de estado, desenho e emissão de comandos identificados por texto |
| Profile, Bindings | Preferências persistentes em ConfigFile e métricas |
| Archive | Leitura de versões 1 e 2, validação de referências, gravação v2 e recuperação |
| Charter | Três domínios, ofertas, parcelas, governo, produção e comércio regional |
| Expedition | Vínculos de serviço, ordens, reserva do oponente, disputa e retorno |
| Provisions | Diagnóstico de insumos, entregas e missão contextual |
| Atlas, Council | Mapa esquemático, audiências, comandos e confirmações |
| Delegation | Representação da travessia e do estoque exposto |


## Apresentação na versão 0.2

- `ground.gd` amostra Land, compartilha normais nas bordas dos blocos e cria uma máscara RG8 de 2.048². Os canais registram solo gasto nas entradas e caminhos construídos e a sombra da base. A máscara é reconstruída quando muda o número de obras. Uma futura edição de posição deve invalidá-la explicitamente. A ondulação da margem é visual.
- `grove.gd` e `wildflowers.gd` fornecem as malhas dos setores. Uma troca de perfil ou de estação invalida os lotes. A localização das árvores permanece determinística. O carregamento dos lotes é síncrono.
- `timber.gd` monta peças em coordenadas locais. `Craft.model` combina a construção em uma superfície. O estágio segue o progresso real. As pás, chaminés, luzes e animais usam nós e materiais próprios. O custo das sombras de contato é compartilhado em um MultiMesh limitado a 96 marcas.
- `Traveler` aplica poses locais a Skeleton3D. `fauna.gd` percorre articulações da coleção GLB. A simulação de trabalho não depende de visibilidade nem das animações.
- `showcase.gd` executa 14 ordens válidas e designa seis trabalhadores na mesma Settlement usada na campanha. O resultado passa pelo caminho comum de entrada no mundo. A vila não exige um save distribuído.
- `tests/valley.gd` protege a compatibilidade com o arquivo de referência da versão 0.1.0, os vínculos da vila e o isolamento entre preferências e simulação.

## Evolução segura

IDs de prédio e de pessoa correspondem à posição de inserção em arrays que só crescem. Não remover nem ordenar esses arrays. Prédios removidos têm progresso negativo e conservam seu índice. A grade e as instâncias são reconstruídas com sites ativos. Habitantes e depósitos em uso bloqueiam remoções incompatíveis. Os postos do Passo usam um intervalo próprio acima de 999.999. Cada trabalho mantém um vínculo bilateral exclusivo. Apenas a simulação altera o inventário. A câmera pode mudar sem remover o estado. O documento MOVEMENT.md detalha o ciclo de locomoção e seus testes.

O acumulador avança em passos de 0,2 s com limite de 0,5 s de tempo real por quadro antes da multiplicação de velocidade. Quadros muito lentos atrasam o calendário. O mundo fica pausado nos diálogos de gestão. A grade é reconstruída ao carregar e demolir. A prévia aplica células candidatas temporárias, testa rotas das portas até o centro e desfaz a máscara. O clique repete a checagem com posições das pessoas. O caminho e o índice corrente acompanham cada pessoa.

## Gravação

Em user://, um arquivo contém versão de 32 bits, SHA-256 hexadecimal de 64 bytes e var_to_bytes do estado. A leitura não instancia objetos externos. O hash detecta dano acidental. Não autentica saves de terceiros. O tamanho máximo aceito é 64 MB. A escrita fecha o temporário, relê e valida, move a versão anterior íntegra para .bak e promove .tmp por renomeação na mesma pasta. A recuperação tenta principal, temporário, backup. São duas renomeações com recuperação entre elas. Não há garantia de durabilidade perante falha física do disco. Um formato futuro precisa de migração explícita e teste de compatibilidade. A versão 0.3 grava o formato 2 e aceita os formatos 1 e 2. O arquivo efetivo fornece o horário usado por Continuar. Em empate prevalecem rápido, manual, automático I e II, nessa ordem. A visita e a missão usam o prefixo demo_.
