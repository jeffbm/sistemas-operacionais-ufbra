#!/usr/bin/env bash
set -u
# Demonstração guiada. Não requer sudo. Ctrl+C encerra.
step(){ printf '\n===== %s =====\nCONCEITO: %s\nCOMANDO: %s\n' "$1" "$2" "$3"; if [[ ${1:-} != '' && ${AUTO:-0} != 1 ]]; then read -r -p 'Pressione ENTER para executar... ' _ || true; fi; }
obs(){ printf '\nCOMO INTERPRETAR: %s\nPERGUNTA: %s\n' "$1" "$2"; }
run(){ "$@" || printf 'Consulta indisponível neste ambiente. Continue a demonstração.\n'; }
echo 'UFBRA | Aula 04 — Processos e estados de execução'
step '1. Programa, processo e pai' 'Programa é receita; processo é a receita sendo executada. PID identifica a instância, PPID identifica seu pai.' 'ps -p $$ -o pid,ppid,stat,comm'
ps -p $$ -o pid,ppid,stat,comm
obs 'O script é executado por um shell. PID não é permanente: pode ser reutilizado.' 'Duas execuções do mesmo programa têm o mesmo PID?'
step '2. Duas instâncias e espera' 'Vamos criar duas instâncias de sleep. Elas aguardam um temporizador, sem gastar CPU continuamente.' 'sleep 60 & (duas vezes); ps -p PID1,PID2'
sleep 60 & a=$!; sleep 60 & b=$!
trap 'kill -CONT "$a" "$b" 2>/dev/null || true; kill "$a" "$b" 2>/dev/null || true; wait "$a" "$b" 2>/dev/null || true' EXIT
ps -p "$a,$b" -o pid,ppid,stat,time,comm
obs 'Os nomes são iguais, os PIDs diferentes. S normalmente indica espera interrompível; não significa que o computador está travado.' 'O que pode tornar uma tarefa pronta novamente?'
step '3. Suspensão e retomada' 'SIGSTOP suspende uma tarefa; SIGCONT permite retomar. Suspensão não é o mesmo que espera de E/S.' 'kill -STOP PID1; ps; kill -CONT PID1; ps'
if kill -STOP "$a" 2>/dev/null; then sleep 0.2; ps -p "$a,$b" -o pid,stat,comm; kill -CONT "$a" 2>/dev/null || true; sleep 0.2; ps -p "$a,$b" -o pid,stat,comm; else echo 'O processo já terminou; execute novamente para observar.'; fi
obs 'T indica parada por sinal. Depois de CONT pode voltar a S, pois sleep ainda espera seu temporizador. R inclui pronto ou executando.' 'Por que STOP não representa espera normal por disco?'
step '4. Encerrar e verificar' 'Finalizar um processo libera seus recursos. Nunca encerre processos desconhecidos. Vamos finalizar somente os dois criados aqui.' 'kill PID1 PID2; wait; ps'
kill "$a" "$b" 2>/dev/null || true; wait "$a" "$b" 2>/dev/null || true; trap - EXIT
ps -p "$a,$b" -o pid,stat,comm || true
obs 'Se restar apenas o cabeçalho, os processos não estão mais presentes. O kernel pode reutilizar PIDs no futuro.' 'Qual a diferença entre suspender e terminar?'
step '5. Mudança de contexto (modelo)' 'O SO salva e restaura o estado de execução. Como um aluno que pausa uma questão e anota onde parou.' 'printf (simulação, não medição do kernel)'
printf '%s\n' 'P1 executa -> salva contexto P1 -> restaura P2 -> P2 executa -> salva contexto P2 -> restaura P1'
obs 'O modelo mostra alternância em uma CPU. Em CPUs distintas pode haver paralelismo; o modelo não mede o custo real da troca.' 'Concorrência significa sempre execução simultânea?'
echo 'FIXAÇÃO: explique PID, PPID, pronto, executando, espera, suspensão e término.'
