#!/usr/bin/env bash
# UFBRA - Aula 05: Escalonamento de processos
set -u
# Roteiro didático: explicar, prever, executar e interpretar.
# Os comandos de observação não alteram configurações do sistema.
explica(){ printf "\nCONCEITO: %s\n" "$1"; }
observa(){ printf "\nCOMO INTERPRETAR: %s\n" "$1"; }
pids=()
cleanup(){ for p in "${pids[@]}"; do kill -CONT "$p" 2>/dev/null || :; kill "$p" 2>/dev/null || :; done; for p in "${pids[@]}"; do wait "$p" 2>/dev/null || :; done; pids=(); }
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
pause(){ printf '\nPressione ENTER para continuar... '; read -r _ || exit 0; }
section(){ printf '\n\033[1;36m%s\033[0m\n%s\n' "$1" '============================================================'; }
command -v python3 >/dev/null || { echo 'Python 3 necessário: sudo apt install python3'; exit 1; }
section '01 | CPU e núcleos'
explica 'Imagine a CPU como um trabalhador. Núcleos são unidades físicas de processamento; CPUs lógicas são os recursos que o sistema pode escalonar.'
printf '%s\n' 'COMANDOS: lscpu; nproc'
lscpu | head -n 20
printf 'CPUs disponíveis: '; nproc
observa 'Compare CPU(s), Core(s) e nproc. Uma CPU lógica não é necessariamente um núcleo físico.'
pause
section '02 | Processos reais'
explica 'Um processo é um programa em execução. ps lista processos existentes; não cria nem encerra nenhum.'
printf '%s\n' 'COMANDOS: ps -eo pid,ppid,stat,ni,pri,psr,pcpu,comm'
ps -eo pid,ppid,stat,ni,pri,psr,pcpu,comm --sort=-pcpu | head -n 15
printf '\nR = executando ou pronto; S = espera interrompível; T = suspenso.\n'
observa 'PID identifica o processo; PPID identifica seu pai; STAT mostra estado; NI indica nice; PSR indica CPU recente; %CPU de ps é uma média histórica.'
pause
section '03 | Concorrência em uma CPU lógica'
explica 'Dois programas de teste disputam uma única CPU lógica. taskset limita a afinidade; o escalonador alterna as tarefas.'
printf '%s\n' 'COMANDOS: taskset -c CPU python3 (dois processos temporários)'
# Seleciona uma CPU permitida, inclusive em ambientes virtualizados.
cpu=$(python3 -c 'import os; print(min(os.sched_getaffinity(0)))')
# Cada processo tem limite de duração e termina também no encerramento do script.
worker='import time; end=time.monotonic()+180
while time.monotonic()<end: pass'
taskset -c "$cpu" python3 -c "$worker" & p1=$!; pids+=("$p1")
taskset -c "$cpu" python3 -c "$worker" & p2=$!; pids+=("$p2")
echo "CPU lógica: $cpu | P1=$p1 | P2=$p2"
sleep 2
ps -p "$p1,$p2" -o pid,stat,ni,pri,psr,pcpu,comm
observa 'Compare os dois PIDs e PSR. Ambos podem progredir, embora não executem simultaneamente nessa CPU. A carga tem duração limitada.'
pause
section '04 | Suspensão e retomada'
explica 'Vamos suspender apenas P1, criado pelo script, com SIGSTOP. Depois SIGCONT permite que ele volte a disputar a CPU.'
printf '%s\n' 'COMANDOS: kill -STOP PID; kill -CONT PID'
kill -STOP "$p1" 2>/dev/null || :
ps -p "$p1,$p2" -o pid,stat,ni,psr,comm
printf 'P1 suspenso por SIGSTOP: estado T (não equivale a bloqueio por E/S).\n'
observa 'T significa suspenso; R significa executando ou pronto. Suspensão manual não é espera de entrada/saída.'
pause
kill -CONT "$p1" 2>/dev/null || :
ps -p "$p1,$p2" -o pid,stat,ni,psr,comm
pause
section '05 | Prioridades reais: nice e renice'
explica 'Aumentar nice de P2 para 10 reduz sua preferência relativa. Não estamos alterando a prioridade de programas do usuário.'
printf '%s\n' 'COMANDOS: renice -n 10 -p PID; top'
renice -n 10 -p "$p2" || :
echo 'NI maior geralmente significa menor peso de CPU para tarefas comuns.'
if command -v top >/dev/null; then top -b -d 2 -n 2 -p "$p1,$p2"; fi
cleanup
printf 'Processos da demonstração encerrados.\n'
observa 'Compare NI e as amostras de CPU do top; a primeira pode refletir histórico. A divisão não tem proporção garantida.'
pause
section '06–10 | Simulação didática dos cinco algoritmos'
explica 'Agora deixamos o sistema real e usamos uma CPU imaginária com três tarefas. Cada unidade de tempo é uma etapa matemática.'
printf '%s\n' 'COMANDOS: python3 (simulador matemático)'
python3 - <<'PY'
from collections import deque
from statistics import mean
import sys

def sim(rows, alg, quantum=2):
    n=len(rows); rem=[r[2] for r in rows]; first=[None]*n; end=[None]*n
    t=0; timeline=[]; current=None; used=0; queue=deque(); admitted=set()
    while any(rem):
        ready=[i for i in range(n) if rows[i][1]<=t and rem[i]>0]
        if alg=='RR':
            for i in sorted(ready,key=lambda i:(rows[i][1],i)):
                if i not in admitted: queue.append(i); admitted.add(i)
            if current is not None and (rem[current]==0 or used==quantum):
                if rem[current]: queue.append(current)
                current=None
            if current is None and queue: current=queue.popleft(); used=0
        elif alg=='SRTF':
            current=min(ready,key=lambda i:(rem[i],rows[i][1],i)) if ready else None
        elif current is None or rem[current]==0:
            key={'FCFS':lambda i:(rows[i][1],i),'SJF':lambda i:(rows[i][2],rows[i][1],i),'PRIORIDADE':lambda i:(rows[i][3],rows[i][1],i)}[alg]
            current=min(ready,key=key) if ready else None
        label='IDLE' if current is None else rows[current][0]
        if timeline and timeline[-1][0]==label: timeline[-1][2]=t+1
        else: timeline.append([label,t,t+1])
        if current is not None:
            if first[current] is None: first[current]=t
            rem[current]-=1; used+=1
            if rem[current]==0: end[current]=t+1
        t+=1
    metrics=[(end[i]-r[1]-r[2],end[i]-r[1],first[i]-r[1]) for i,r in enumerate(rows)]
    print('\nGantt: '+' | '.join(f'{a} [{b}–{c}]' for a,b,c in timeline))
    print(f'{"Proc":<6}{"A":>4}{"B":>4}{"Prio":>6}{"F":>4}{"C":>4}{"Espera":>9}{"Retorno":>9}{"Resposta":>10}')
    for i,r in enumerate(rows):
        w,turn,resp=metrics[i]
        print(f'{r[0]:<6}{r[1]:>4}{r[2]:>4}{r[3]:>6}{first[i]:>4}{end[i]:>4}{w:>9}{turn:>9}{resp:>10}')
    avg=tuple(mean(m[k] for m in metrics) for k in range(3))
    print('Médias: espera %.2f | retorno %.2f | resposta %.2f'%avg)
    return avg

def pause():
    try:
        with open('/dev/tty') as tty:
            print('\nPressione ENTER para continuar...',end='',flush=True); tty.readline()
    except OSError: pass

base=[('P1',0,5,3),('P2',0,3,1),('P3',0,1,2)]
alt=[('P1',0,5,3),('P2',2,3,1),('P3',4,1,2)]
pre=[('P1',0,5,3),('P2',2,1,1)]
print('Cenário: P1 precisa de 5, P2 de 3 e P3 de 1 unidade de CPU; todos chegam em t=0.')
print('Gantt: cada intervalo [início–fim] mostra quem ocupa a CPU.')
print('A=chegada | B=duração CPU | F=primeiro início | C=conclusão')
print('Retorno=C-A | Espera=Retorno-B | Resposta=F-A')
notes={'FCFS':'Ordem de chegada; observe o efeito comboio.','SJF':'Menor duração entre os prontos; sem preempção.','SRTF':'Menor tempo restante; permite preempção.','RR':'Fila circular; quantum=2; observe o tempo de resposta.','PRIORIDADE':'Menor número = maior prioridade; sem preempção neste modelo.'}
results={}
for alg in notes:
    print('\n=== '+alg+' ===\n'+notes[alg])
    print('PREVEJA: quem executará primeiro?')
    results[alg]=sim(base,alg)
    print('INTERPRETE: espera é tempo na fila; retorno vai da chegada à conclusão; resposta vai da chegada ao primeiro uso da CPU.')
    pause()
print('\n=== SRTF: exemplo de preempção da Aula 5 ==='); sim(pre,'SRTF'); pause()
print('\n=== LAB05: chegadas 0, 2 e 4 ===')
for alg in ('SJF','SRTF'):
    print('\n'+alg); sim(alt,alg)
pause()
print('\n=== Round Robin: efeito do quantum ===')
for q in (1,2,10):
    print('\nQuantum =',q); sim(base,'RR',q)
pause()
print('\n=== 11 | Comparação com a mesma carga de trabalho ===')
print(f'{"Algoritmo":<14}{"Espera":>10}{"Retorno":>10}{"Resposta":>10}')
for a,v in results.items(): print(f'{a:<14}{v[0]:>10.2f}{v[1]:>10.2f}{v[2]:>10.2f}')
print('\nModelo de uma CPU, sem E/S, sem custo de troca de contexto.')
print('Não representa as políticas internas do escalonador real do Linux.')
print('Discussão: qual política reduz espera? Qual favorece interatividade?')
PY
