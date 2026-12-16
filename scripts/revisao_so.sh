#!/usr/bin/env bash
# UFBRA — revisão das oito aulas, 16/12/2026. Professor Jefferson Brandão.
# Sem sudo. Cada função representa uma aula. --auto elimina pausas para teste.
set -u
AUTO=0; [[ ${1:-} == --auto ]] && AUTO=1
LAB=$(mktemp -d) || exit 1
child=''
cleanup(){ if [[ -n $child ]]; then kill -CONT "$child" 2>/dev/null || true; kill "$child" 2>/dev/null || true; wait "$child" 2>/dev/null || true; fi; rm -rf -- "$LAB"; }
trap cleanup EXIT
trap 'exit 130' INT TERM
say(){ printf '%s\n' "$*"; }
pause(){ if (( ! AUTO )); then read -r -p 'ENTER para continuar... ' _ || true; fi; }
run(){ say "COMANDO: $1"; shift; "$@" || say 'Consulta indisponível neste ambiente; prossiga com o conceito.'; }

# Aula 01: conceito, evidência e fixação.
aula1() {
 say =================================================================
 say 'AULA 01 — Fundamentos — quem manda nessa bagunça?'
 say 'CONCEITO: O SO é o gerente; o kernel é seu núcleo. A aplicação pede serviços por chamadas de sistema. O driver comunica-se com o dispositivo. O shell interpreta comandos e a GUI oferece janelas. Modo usuário limita privilégios; modo kernel permite operações protegidas. Lote agrupa trabalhos; multiprogramação alterna tarefas; multicore permite paralelismo. Tempo real exige previsibilidade de prazos.'
 pause
 run 'uname -r' uname -r
run 'cat /etc/os-release' cat /etc/os-release
run 'pwd' pwd
say 'Observe: versão do kernel não é o nome da distribuição. pwd mostra a pasta atual.' 
 say 'PERGUNTA: Terminal, Bash e kernel são a mesma coisa?'
 pause
 say 'RESPOSTA: Não. Terminal é a interface de entrada/saída; Bash é um shell; kernel gerencia recursos.'
 pause
}

# Aula 02: conceito, evidência e fixação.
aula2() {
 say =================================================================
 say 'AULA 02 — Arquitetura — o cozinheiro, a bancada e o armário'
 say 'CONCEITO: CPU executa instruções; registradores e cache aceleram acessos; RAM guarda dados ativos; SSD guarda dados persistentes. DMA transfere dados entre dispositivo e RAM após configuração pela CPU. Uma interrupção pode avisar a conclusão; exceção está ligada à instrução. Linux: núcleo monolítico modular; microkernel: serviços fora do núcleo; Windows NT: arquitetura híbrida.'
 pause
 run 'lscpu (primeiras linhas)' bash -c 'lscpu | head -n 14'
run 'free -h' free -h
run 'lsblk' lsblk -o NAME,SIZE,TYPE
say 'CPU lógica não equivale necessariamente a núcleo físico. RAM available estima o que pode ser usado.' 
 say 'PERGUNTA: CPU ocupada significa computador defeituoso?'
 pause
 say 'RESPOSTA: Não. Observe duração da carga, resposta da aplicação e outros recursos.'
 pause
}

# Aula 03: conceito, evidência e fixação.
aula3() {
 say =================================================================
 say 'AULA 03 — Virtualização e arquivos — um PC dentro do PC'
 say 'CONCEITO: Hipervisor tipo 1 opera sobre hardware; tipo 2 usa um SO hospedeiro, como VirtualBox. O convidado vê recursos virtuais. NAT facilita acesso de saída e reduz exposição direta. FAT32 limita arquivo a menos de 4 GiB; exFAT serve a mídias removíveis; NTFS usa ACL; ext4 usa permissões POSIX e journaling. Caminho absoluto parte da raiz; relativo parte da pasta atual.'
 pause
 run 'systemd-detect-virt (se disponível)' systemd-detect-virt
run 'df -hT (primeiras linhas)' bash -c 'df -hT | head -n 8'
mkdir -p "$LAB/pasta"; printf 'Registro fictício\n' > "$LAB/pasta/nota.txt"
run 'cp nota.txt copia.txt (na pasta temporária)' cp "$LAB/pasta/nota.txt" "$LAB/pasta/copia.txt"
run 'chmod 750 pasta' chmod 750 "$LAB/pasta"
run 'chmod 640 nota.txt' chmod 640 "$LAB/pasta/nota.txt"
run 'ls -ld pasta; ls -l nota.txt' ls -ld "$LAB/pasta" "$LAB/pasta/nota.txt"
say 'O primeiro caractere d significa diretório; os 9 seguintes são permissões. Arquivos reais não foram alterados.' 
 say 'PERGUNTA: Uma pasta 750 permite que o grupo crie arquivos?'
 pause
 say 'RESPOSTA: Não. 7=rwx, 5=r-x, 0=---. Em diretório, x permite travessia; criar arquivos requer w e x. ACL do Windows não equivale diretamente ao chmod.'
 pause
}

# Aula 04: conceito, evidência e fixação.
aula4() {
 say =================================================================
 say 'AULA 04 — Processos — esperando não é estar morto'
 say 'CONCEITO: Programa é código armazenado; processo é uma instância em execução. PID identifica; PPID indica o pai no Linux. PCB representa informações de controle, contexto e recursos. Estados: novo, pronto, executando, bloqueado e terminado. Troca de contexto salva/restaura estado e custa tempo. Concorrência é progresso intercalado; paralelismo é execução simultânea.'
 pause
 sleep 15 & child=$!
run 'ps -o pid,ppid,stat,comm -p PID' ps -o pid,ppid,stat,comm -p "$child"
kill -STOP "$child" 2>/dev/null || true
run 'ps após SIGSTOP' ps -o pid,ppid,stat,comm -p "$child"
kill -CONT "$child" 2>/dev/null || true
kill "$child" 2>/dev/null || true; wait "$child" 2>/dev/null || true; child=''
say 'S = espera interrompível; T = suspensão por sinal. Não é um travamento. Encerramos apenas o processo criado aqui.' 
 say 'PERGUNTA: Terminou a leitura do disco. Para onde vai o processo bloqueado?'
 pause
 say 'RESPOSTA: Para pronto; receber CPU depende do escalonador. Suspensão manual não é o mesmo que espera por E/S.'
 pause
}

# Aula 05: conceito, evidência e fixação.
aula5() {
 say =================================================================
 say 'AULA 05 — Escalonamento — a fila do café'
 say 'CONCEITO: Escalonador escolhe; dispatcher realiza a troca. FCFS: chegada; SJF: menor duração entre prontos; SRTF: menor restante, preemptivo; RR: fatias de tempo; prioridade: preferência (pode causar espera indefinida; aging ajuda). Retorno=conclusão-chegada; espera=retorno-duração; resposta=primeiro início-chegada. Modelo: uma CPU, sem E/S ou custo de troca.'
 pause
 say 'SIMULAÇÃO: os números abaixo representam unidades de tempo, não segundos reais.'
say 'RR com quantum 3: A 0-3 | B 3-5 | C 5-8 | A 8-11 | C 11-12.'
say 'A: conclusão 11, espera 5, resposta 0; B: 5, 3, 3; C: 12, 8, 5.'
say 'Espera média = 16/3 = 5,33. Quantum muito pequeno aumenta trocas reais.'
say 'SRTF: X chega em 0 e dura 7; Y chega em 3 e dura 2. X 0-3 | Y 3-5 | X 5-9.' 
 say 'PERGUNTA: A=6, B=2, C=4, chegada zero. Qual fila reduz a espera média?'
 pause
 say 'RESPOSTA: FCFS: A 0-6, B 6-8, C 8-12; espera (0+6+8)/3=4,67. SJF: B 0-2, C 2-6, A 6-12; espera (0+2+6)/3=2,67. Menor média não garante justiça.'
 pause
}

# Aula 06: conceito, evidência e fixação.
aula6() {
 say =================================================================
 say 'AULA 06 — Threads — dois funcionários, uma planilha'
 say 'CONCEITO: Threads compartilham memória do processo, mas têm pilha e contexto próprios. start inicia execução concorrente; join aguarda término. contador++ envolve ler, somar, gravar. Mutex protege seção crítica; semáforo limita acessos simultâneos. Deadlock envolve espera circular; impor ordem de aquisição ajuda a prevenir. Pthreads e OpenMP são recursos para programação concorrente/paralela.'
 pause
 say 'SIMULAÇÃO de interleaving (não é um teste de threads reais):'
contador=0; leitura_a=$contador; leitura_b=$contador
contador=$((leitura_a+1)); say "A grava $contador"
contador=$((leitura_b+1)); say "B grava $contador (deveria ser 2)"
contador=0; contador=$((contador+1)); contador=$((contador+1))
say "Modelo de seção crítica serializada: resultado $contador."
say 'Em Java, synchronized pode proteger a operação; em C, mutex. Semáforo de 4 vagas permite até 4 acessos.' 
 say 'PERGUNTA: Duas threads leem 0 e gravam 1. Por que não resulta em 2?'
 pause
 say 'RESPOSTA: Uma atualização foi perdida. Proteger leitura, cálculo e escrita juntos evita essa corrida.'
 pause
}

# Aula 07: conceito, evidência e fixação.
aula7() {
 say =================================================================
 say 'AULA 07 — Memória — a bancada tem endereço'
 say 'CONCEITO: Cada processo tem espaço virtual. Página virtual mapeia quadro físico. MMU traduz; TLB guarda traduções recentes. TLB miss pode ser resolvido pela tabela; page fault exige tratamento e nem sempre envolve disco. Swap auxilia, mas não é RAM. Thrashing é movimentação excessiva de páginas. FIFO retira a mais antiga na fila; LRU a menos recentemente usada.'
 pause
 run 'free -h' free -h
run 'vmstat 1 3' vmstat 1 3
say 'Ignore a primeira linha de médias desde o boot ao analisar intervalos; observe si/so.'
say 'SIMULAÇÃO: referências 2 4 6 2 8 6 4; 3 quadros vazios.'
say 'FIFO: F F F A F A A (4 falhas); LRU: F F F A F A F (5 falhas).'
say 'F = falha; A = acerto. FIFO mantém ordem de entrada; LRU atualiza recência a cada acesso.' 
 say 'PERGUNTA: Página de 4096 bytes; endereço virtual 4200; página 1 no quadro 3. Qual endereço físico?'
 pause
 say 'RESPOSTA: Página=4200 div 4096=1; deslocamento=104; físico=3*4096+104=12392. Se página válida não residente, ocorre page fault.'
 pause
}

# Aula 08: conceito, evidência e fixação.
aula8() {
 say =================================================================
 say 'AULA 08 — Diagnóstico — reiniciar e rezar?'
 say 'CONCEITO: Primeiro sintoma e horário, depois evidências, hipótese, teste reversível e verificação. CPU, RAM, espaço em disco, atividade de E/S e rede são medidas diferentes. Serviço é função gerenciada; processo é instância em execução. Logs registram eventos. Menor privilégio, atualizações, backup e hash ajudam na segurança. Hash igual indica conteúdo igual com altíssima confiança, não garante origem autêntica.'
 pause
 run 'uptime' uptime
run 'ps (maiores valores de CPU média)' bash -c 'ps -eo pid,comm,pcpu,pmem --sort=-pcpu | head -n 7'
run 'df -h (primeiras linhas)' bash -c 'df -h | head -n 7'
run 'systemctl --failed (se systemd ativo)' systemctl --failed --no-pager
printf 'Dado fictício\n' > "$LAB/original.txt"; cp "$LAB/original.txt" "$LAB/backup.txt"
run 'sha256sum original e cópia' sha256sum "$LAB/original.txt" "$LAB/backup.txt"
printf 'Alteração\n' >> "$LAB/backup.txt"
run 'sha256sum após alteração da cópia' sha256sum "$LAB/original.txt" "$LAB/backup.txt"
cp "$LAB/original.txt" "$LAB/backup.txt"
run 'sha256sum após restauração' sha256sum "$LAB/original.txt" "$LAB/backup.txt"
say 'Hashes iguais após restaurar. Não alteramos serviços nem arquivos pessoais.' 
 say 'PERGUNTA: CPU 92%, RAM disponível 5 GiB, disco ativo 20%, lentidão numa chamada. O que investigar?'
 pause
 say 'RESPOSTA: Identificar atividade de CPU por processo durante o sintoma e verificar rede; não concluir causa só por uma amostra. Disco ativo não é espaço ocupado.'
 pause
}

all(){ for i in {1..8}; do "aula$i"; done; }
if (( AUTO )); then all; exit; fi
while true; do
 say 'UFBRA | REVISÃO FINAL | 16/12/2026'
 say '1 Fundamentos | 2 Arquitetura | 3 Arquivos e VM | 4 Processos'
 say '5 Escalonamento | 6 Threads | 7 Memória | 8 Diagnóstico'
 say 'T Todas as aulas | 0 Sair'
 read -r -p 'Escolha: ' op || break
 case "$op" in [1-8]) "aula$op";; T|t) all;; 0) break;; *) say 'Escolha inválida.';; esac
done
say 'Fim. Explique com suas palavras, mostre cálculos e justifique.'
