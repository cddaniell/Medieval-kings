# Estado do desenvolvimento • 0.2.0

Kings Medieval — The Living Valley. Edição jogável em desenvolvimento, 14/12/2026. A campanha The First Settlement continua disponível em **Novo reino**. A revisão inclui a reconstrução da arte 3D e o trabalho de movimento.

## Implementado e exercitado

- Projeto Godot 4.7.2 em GDScript com Compatibility, menu animado e interface em português. Vale de cerca de 1 km². Visões em terceira pessoa e aérea, construção e inspeção. Modo sem interface com F2.
- Nova aparência do fundador e seis modelos de moradores, arquivos de origem Blender e importações GLB. Poses esqueléticas, cálculo dos apoios das pernas, caminhada e corrida com velocidades distintas, frenagem e estabilização dos pés, meia-volta, pouso, inércia de vestimentas e gestos de repouso. A cobertura de uma figura diminui se ela se aproximar da lente. Detalhes em MOVEMENT.md.
- Estruturas de madeira com esquadrias e elementos funcionais de identificação, cinco variações de casas, tendas, moinho, ponte, bancas e adereços. Céu animado, luz da hora, fogo, fumos e janelas. Solo texturizado, caminhos integrados, margem de rio, vegetação sazonal e animais com articulações e pausas. Cinco perfis de qualidade persistentes.
- Partida nova com dez moradores, quinze tipos de construções e caminho, custos, encomendas, trabalho, cargas, produção, consumo, comércio, crônicas, imigração e compra de terra. Visita jogável ao dia 5 com 28 pessoas e seis ofícios em produção.
- Salvamento com checksum, recuperação e restauração durante obra e transporte. A partida de referência criada pela versão 0.1.0 foi aberta e regravada sob o mesmo formato, com comparação integral do estado.
- A campanha automatizada atingiu 50 moradores no dia 11 e chegou ao dia 29 com o título, 200 pães e 100 de ânimo. Foram testados os limites de estoque, o total de cobre e os vínculos de trabalho. A campanha emite ordens diretamente na simulação. O teste de cena usa cliques e teclas.
- Pacotes Windows e Linux x86-64. Capturas no Godot em Linux com Mesa llvmpipe. Execução do pacote Linux sem interface. O executável Windows abriu sob Wine 10 em tela virtual a 960 × 540 e carregou o arquivo anterior pelo menu. A primeira captura revelou um morador dentro da câmera. Após o ajuste de visibilidade, duas capturas no mesmo percurso mostraram o protagonista desobstruído.
- Resultados em TEST_RUN.txt e PERFORMANCE_BUDGET.md. As frequências de 30, 60 e 120 Hz do teste de movimento são intervalos de cálculo controlados. A amostra com tela virtual mede renderização por software. A fluidez nas GPUs de referência permanece desconhecida.

## Parcial

- O detalhe do mapa se concentra no núcleo da vila. A vegetação vem em setores. Terreno e navegação ficam na memória. A posição de animais e plantas é local à apresentação. Não existe pecuária econômica, montaria ou simulação de ecossistema. As estações mudam a paleta e o rendimento da fazenda. Ainda falta clima dinâmico.
- As animações são procedurais. Faltam gestos específicos para cada ofício, interação precisa entre mãos e objetos e contato exato com todo tipo de terreno. Pessoas, animais, roupa, objetos e beirais podem se atravessar. Há colisões simplificadas, e a aproximação da câmera de obstáculos ainda merece testes em locais apertados. A pose do momento é recomposta ao recarregar.
- O catálogo compartilha peças. As etapas de obra são resumidas. O jogador ainda pode bloquear rotas se cercar o depósito. A ponte cruza o rio com rotação fixa. O estoque é comunal e a terra vizinha vende o direito de construção. Não há finanças individuais nem estoques por estabelecimento.
- A janela de opções muda a qualidade, sombras, grama, suavização, tela cheia, áudio e intervalo de salvamento automático. O remapeamento está em arquivo. A alternância automática recomeça no primeiro espaço após reiniciar. A vila de demonstração usa os mesmos espaços. Ainda faltam testes com diferentes monitores, encerramento abrupto e avaliação auditiva em hardware real.
- A distribuição de desenvolvimento é portátil e sem assinatura. Validar Windows nativo e placas de vídeo reais antes de considerar distribuição pública. O driver virtual não forneceu o nível de branco SDR no Wine nem controle de sincronização vertical no Linux.

## Pendente

Sessões prolongadas, profiling em GPU, animações e roupas adicionais, validação histórica, regiões independentes, interiores, criação do personagem, demolição e devolução de reservas após confirmação, zonas, serviços individuais, frete entre estoques locais, impostos, dinastias, reinos independentes, diplomacia, conflitos, modos adicionais, miniaturas e migração para futuros formatos. O teto atual da campanha é 50 pessoas. Os cenários até 10 mil registros exercitam exclusivamente a simulação lógica.
