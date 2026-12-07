# Aula 5
## Objetivos
- Comparar cinco políticas de escalonamento
- Construir diagramas de Gantt
- Calcular espera, retorno e resposta
## Escalonador e dispatcher
- Fila de prontos contém tarefas aptas a executar
- Escalonador escolhe a próxima tarefa
- Dispatcher efetiva a troca de contexto
## Critérios
- Utilização da CPU e vazão
- Tempo de retorno, espera e resposta
- Justiça, previsibilidade e sobrecarga
## Modelo de cálculo
- A: chegada; B: duração de CPU; F: primeiro início; C: conclusão
- Retorno = C − A; espera = retorno − B
- Resposta = F − A
## FCFS
- Executa por ordem de chegada
- Não preemptivo; desempate pela ordem de entrada
- Pode produzir efeito comboio
## SJF
- Escolhe menor duração entre prontos
- Não preemptivo; exige estimativa de duração
- Processos longos podem esperar muito
## SRTF
- Escolhe menor duração restante
- Preemptivo quando chega tarefa mais curta
- Desempate por chegada e ordem de entrada
## Round Robin
- Fila FIFO com fatias de tempo (quantum)
- Tarefa incompleta retorna ao fim da fila
- Quantum pequeno aumenta trocas; grande aproxima FCFS
## Prioridade
- Menor número = maior prioridade neste laboratório
- Modelo não preemptivo no simulador
- Aging reduz risco de starvation
## Exemplo FCFS
- P1=5, P2=3, P3=1; chegada zero
- Gantt: P1 0–5, P2 5–8, P3 8–9
- Espera: 0, 5, 8; média 13/3
## Exemplo SJF
- P3 0–1, P2 1–4, P1 4–9
- Espera P1=4, P2=1, P3=0
- Espera média = 5/3
## Exemplo SRTF
- P1: A=0 B=5; P2: A=2 B=1
- Gantt: P1 0–2, P2 2–3, P1 3–6
- Espera P1=1, P2=0
## Exemplo Round Robin
- P1=5, P2=3, P3=1; todos chegam em zero; q=2
- Gantt: P1 0–2, P2 2–4, P3 4–5, P1 5–7, P2 7–8, P1 8–9
- Espera P1=4, P2=5, P3=4
## Simulador offline
- Abra src/simulador-escalonamento/index.html
- Modifique chegadas, duração, quantum e prioridade
- Compare as médias e confira o Gantt
## Limites do modelo
- O SO real usa políticas mais complexas e múltiplos núcleos
- Duração de CPU nem sempre conhecida
- E/S, prioridades dinâmicas e trocas afetam desempenho
## Fixação e EX05
- Compare duas políticas com os mesmos processos
- Explique a escolha conforme o objetivo
- Entrega em 12/12 com Gantt e cálculos
