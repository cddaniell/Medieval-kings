# População e trabalho

Um registro conserva ID, nome, moradia, posição, trabalho, tarefa, estado legível, temporizador, carga, rota, índice de avanço e alvo. O nome de família é cosmético. Não há parentesco nem envelhecimento simulados nesta versão.

## Ciclo individual

- Livre. O morador alterna visitas ao caminho e à moradia, com uma pausa modulada pelo ID. À noite prefere voltar à residência.
- Obra. A primeira pessoa desocupada recebe o pedido, retira a reserva no centro, anda até a entrada e monta a estrutura. A conclusão libera a vaga e atualiza os efeitos do prédio.
- Produção. O trabalhador verifica capacidade e insumo no centro, segue para a oficina, processa o lote e o entrega. A coleta inicia entre 6h e 6h30 e cessa após 21h. Tarefas já iniciadas continuam. Uma pessoa só mantém um vínculo. É preciso terminar obra, processamento e entrega antes de sair.
- Bloqueio. A interface distingue entrada inacessível, falta de insumo, depósito cheio e repouso. Construções invalidam as rotas existentes, que são recalculadas sob demanda.

## Limitações conhecidas

Movimento em células com interpolação visual. Sem evitação mútua, filas espaciais ou obstáculos de árvores para moradores. Atravessamentos entre pessoas são possíveis. A malha visual pode sumir acima de 300 m sem cancelar ordens. As decisões continuam individuais em todo o vale. A campanha limita imigração a 50. Antes de elevar o teto, escalonar buscas de rota, reduzir trabalho de pessoas paradas e medir piores quadros. O teste de dez mil registros só exercita o custo lógico.

## Representação visual em 0.2

As pessoas mantêm o identificador e alternam entre seis modelos importados conforme o resto da divisão desse identificador por seis. Um modelo pode aparecer em várias famílias. Os nomes continuam independentes da aparência. A posição lógica avança em passos e a apresentação interpola o movimento. Desde 0.3, cada lote determina o volume nas mãos. A família de gestos de trabalho varia com o ofício. Ainda falta contato preciso com objetos. A fauna percorre pequenos circuitos locais, sem alterar saldos ou ocupar vagas.

## Serviço público e retorno em 0.3

As tarefas return e levy excluem a pessoa da lista de trabalhadores livres. Uma devolução carrega o lote até o centro e aguarda se o depósito estiver lotado. Uma convocação seleciona apenas moradores livres e sem carga. A primeira pessoa da lista é o comandante. Trabalhos ocupados precisam ser encerrados pelo jogador. Após o retorno, a pessoa segue para casa e pode receber outra profissão. O visual da coluna é derivado das posições da companhia. Os moradores do outro lado da ponte são representações regionais limitadas, sem inventários locais duplicados.

## Deslocamento pelas muralhas em 0.4

A prévia testa obstáculos, materiais e presença de moradores. O clique final testa a conectividade do estoque com os destinos. Cidadãos ociosos voltam ao depósito se não puderem visitar o ponto habitual. A campanha atribui um local acessível e distinto por pessoa no Passo. Se não houver espaço para todos, a companhia recebe ordem de retorno. Uma lista de posições de chegada não resolve aglomerações durante a viagem. A representação ainda usa deslocamentos laterais aproximados em grupos.
