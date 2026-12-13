# Arquitetura da versão 0.1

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
| Archive | Serialização binária versão 1 e recuperação local |

## Evolução segura

IDs de prédio e de pessoa correspondem à posição de inserção em arrays que só crescem. Não remover nem ordenar esses arrays. Antes de implementar demolição, migrar para índice de IDs independentes, reassentar ocupantes e cancelar ou devolver cargas. Cada trabalho mantém um vínculo bilateral exclusivo. Apenas a simulação altera o inventário. A câmera pode mudar sem remover o estado.

O acumulador avança em passos de 0,2 s com limite de 0,5 s de tempo real por quadro antes da multiplicação de velocidade. Quadros muito lentos atrasam o calendário. O mundo fica pausado nos diálogos de gestão. A grade é reconstruída ao carregar. O caminho e o índice corrente acompanham cada pessoa.

## Gravação

Em user://, um arquivo contém versão de 32 bits, SHA-256 hexadecimal de 64 bytes e var_to_bytes do estado. A leitura não instancia objetos externos. O hash detecta dano acidental. Não autentica saves de terceiros. O tamanho máximo aceito é 64 MB. A escrita fecha o temporário, relê e valida, move a versão anterior íntegra para .bak e promove .tmp por renomeação na mesma pasta. A recuperação tenta principal, temporário, backup. São duas renomeações com recuperação entre elas. Não há garantia de durabilidade perante falha física do disco. Um formato futuro precisa de migração explícita e teste de compatibilidade. A versão 1 rejeita outros cabeçalhos.
