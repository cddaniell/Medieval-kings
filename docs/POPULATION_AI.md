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

As pessoas mantêm o identificador e alternam entre seis modelos importados conforme o resto da divisão desse identificador por seis. Um modelo pode aparecer em várias famílias. Os nomes continuam independentes da aparência. A posição lógica avança em passos e a apresentação interpola o movimento. O saco de carga acompanha a existência de material em trânsito. A pose de trabalho é compartilhada e ainda falta contato preciso com os objetos. A fauna percorre pequenos circuitos locais, sem alterar saldos ou ocupar vagas.
