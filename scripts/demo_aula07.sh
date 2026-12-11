#!/usr/bin/env bash
set -u
# Roteiro didático: explicar, prever, executar e interpretar.
# Os comandos de observação não alteram configurações do sistema.
explica(){ printf "\nCONCEITO: %s\n" "$1"; }
observa(){ printf "\nCOMO INTERPRETAR: %s\n" "$1"; }
pause(){ printf '\n%s — ENTER\n' "$1"; read -r _ || true; }
echo 'UFBRA | Aula 07 — Memória'
explica 'RAM é a bancada de trabalho; SSD é armazenamento persistente. Cache guarda dados reutilizáveis. Swap apoia a memória, mas não substitui sua velocidade.'
printf '%s\n' 'COMANDOS: free -h; swapon --show'
pause '1. RAM, cache e swap'; free -h; swapon --show
observa 'free: total é a RAM visível; free é a parte sem uso; available estima o que pode ser usado sem recorrer a swap. Swap usada não prova lentidão.'
explica 'vmstat observa o sistema repetidamente. top mostra os processos e recursos.'
printf '%s\n' 'COMANDOS: vmstat 1 5; top -b -n 1'
pause '2. Amostras: si/so, r, b, wa'; vmstat 1 5; top -b -n 1 | head -n 15
observa 'r: tarefas executáveis; b: bloqueadas em espera ininterruptível; si/so: entrada/saída de swap; wa: tempo de CPU ociosa com E/S pendente. Desconsidere a primeira amostra histórica de vmstat ao comparar intervalos.'
explica 'Uma página é um bloco de endereços virtuais; um quadro é um bloco na RAM. A MMU traduz endereços e a TLB guarda traduções recentes.'
printf '%s\n' 'COMANDOS: python3 (simulação de páginas)'
pause '3. Tradução e substituição de páginas (modelo didático)'
python3 - <<'PY'
size=4096; addr=4500; page,offset=divmod(addr,size); table={0:2,1:5,3:1}
print('Página = divisão inteira de 4500 por 4096; deslocamento = resto. Página 1 está no quadro 5.')
print('Endereço físico = 5 x 4096 + 404 = 20884.')
print(f'VA={addr}; página={page}; deslocamento={offset}; PA={table[page]*size+offset}')
print('Página 2 ausente: page fault; TLB miss pode encontrar página presente na tabela.')
for policy in ('FIFO','LRU'):
 frames=[]; faults=0; print(policy)
 for p in [1,2,3,1,4,2]:
  hit=p in frames
  if not hit:
   faults+=1
   if len(frames)==3: frames.pop(0)
   frames.append(p)
  elif policy=='LRU': frames.remove(p); frames.append(p)
  print(p,frames,'acerto (já residente)' if hit else 'falha')
 print('Falhas:',faults)
PY
observa 'FIFO remove a página mais antiga; LRU remove a menos recentemente usada. Compare o número de falhas, não apenas a ordem dos quadros.'
explica 'Vamos reservar e tocar uma pequena região de memória para observar seu efeito. Não vamos esgotar a RAM.'
printf '%s\n' 'COMANDOS: python3 (alocação de 16 MiB); free -h'
pause '4. Alocação limitada: 16 MiB, sem forçar swap'
python3 - <<'PY'
import resource
print('RSS máximo antes (KiB):',resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)
a=bytearray(16*1024*1024)
for i in range(0,len(a),4096): a[i]=1
print('RSS máximo depois (KiB):',resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)
print('Memória será liberada ao encerrar este processo.')
PY
free -h
observa 'RSS máximo é o pico de memória residente, não o consumo instantâneo. A diferença pode variar; a memória é liberada ao terminar o processo Python.'
