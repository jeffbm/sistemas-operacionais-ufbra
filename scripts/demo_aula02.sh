#!/usr/bin/env bash
set -u
# Demonstração guiada. Não requer sudo. Ctrl+C encerra.
step(){ printf '\n===== %s =====\nCONCEITO: %s\nCOMANDO: %s\n' "$1" "$2" "$3"; if [[ ${1:-} != '' && ${AUTO:-0} != 1 ]]; then read -r -p 'Pressione ENTER para executar... ' _ || true; fi; }
obs(){ printf '\nCOMO INTERPRETAR: %s\nPERGUNTA: %s\n' "$1" "$2"; }
run(){ "$@" || printf 'Consulta indisponível neste ambiente. Continue a demonstração.\n'; }
echo 'UFBRA | Aula 02 — Arquitetura e componentes'
step '1. CPU e núcleos' 'A CPU executa instruções; núcleos e CPUs lógicas permitem distribuir trabalho. Registradores e cache ajudam a reduzir acessos mais lentos.' 'lscpu'
lscpu | head -n 24
obs 'CPU(s) são processadores lógicos visíveis. Núcleos físicos e lógicos não são necessariamente iguais; uma VM pode ver apenas CPUs virtuais.' 'Por que quatro CPUs lógicas não garantem quatro vezes o desempenho?'
step '2. RAM e disco' 'RAM é a bancada de trabalho volátil; disco é o armário persistente. O kernel administra ambos.' 'free -h; lsblk -o NAME,SIZE,TYPE,FSTYPE'
run free -h; run lsblk -o NAME,SIZE,TYPE,FSTYPE
obs 'available estima RAM disponível. lsblk mostra dispositivos e partições, não o espaço livre dentro dos volumes.' 'RAM e SSD têm a mesma função?'
step '3. Drivers e entrada/saída' 'Drivers permitem que o núcleo dialogue com dispositivos. No DMA a CPU prepara a operação; o controlador movimenta dados e pode avisar por interrupção.' 'uname -r; lsmod (se disponível); modelo ilustrativo de DMA'
run uname -r
if command -v lsmod >/dev/null; then lsmod | head -n 10; else echo 'lsmod indisponível'; fi
printf '%s\n' 'MODELO DIDÁTICO (não é medição DMA):' '1. CPU prepara buffer e solicita leitura.' '2. Controlador transfere dados para RAM.' '3. Dispositivo sinaliza conclusão; CPU trata evento.'
obs 'Módulos listados podem implementar drivers ou outras funções. O esquema DMA é conceitual, não demonstra uma transferência física medida.' 'Por que DMA libera a CPU de copiar cada unidade de dados?'
step '4. Carga limitada de CPU' 'Vamos comparar uma tarefa de espera com uma tarefa que calcula continuamente por poucos segundos. Isso não é um teste de desempenho.' 'sleep; timeout 4s bash -c loop; ps'
sleep 8 & waiter=$!
# timeout limita o processo mesmo se a sessão for interrompida.
timeout 4s bash -c 'while :; do :; done' & load=$!
trap 'kill "$waiter" "$load" 2>/dev/null || true; wait "$waiter" "$load" 2>/dev/null || true' EXIT
sleep 2
ps -o pid,stat,pcpu,time,comm --ppid "$load"; ps -p "$waiter,$load" -o pid,stat,pcpu,time,comm
wait "$load" || true; kill "$waiter" 2>/dev/null || true; wait "$waiter" 2>/dev/null || true; trap - EXIT
obs '%CPU do ps é uma média desde o início do processo; TIME é CPU acumulada. sleep normalmente quase não usa CPU. A carga é limitada a uma tarefa.' 'CPU alta durante cálculo é necessariamente defeito?'
echo 'FIXAÇÃO: explique CPU, RAM, driver, E/S, DMA e interrupção.'
