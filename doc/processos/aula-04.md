# Aula 4
## Objetivos
- Distinguir programa, processo e thread
- Explicar estados e troca de contexto
- Observar processos em Windows e Linux
## Programa e processo
- Programa: código armazenado; processo: instância em execução
- Cada instância tem identificação e espaço de endereçamento
- Recursos incluem descritores, memória e threads
## Estrutura do processo
- Código, dados, heap e pilha
- PCB: bloco de controle com estado, contexto e identificação
- Recursos e informações de escalonamento são mantidos pelo SO
## PID e PPID
- PID identifica o processo em seu contexto de execução
- PPID identifica o processo pai no Linux
- PIDs podem ser reutilizados após término
## Estados clássicos
- Novo → pronto → executando → terminado
- Executando → bloqueado ao aguardar evento de E/S
- Bloqueado → pronto; preempção: executando → pronto
## Mudança de contexto
- Salvar registradores e contador de programa da tarefa anterior
- Restaurar o contexto da próxima tarefa
- A troca consome tempo; não realiza trabalho da aplicação
## Multiprogramação e paralelismo
- Multiprogramação mantém trabalho disponível para a CPU
- Concorrência: tarefas progridem em intervalos sobrepostos
- Paralelismo: execução simultânea em recursos distintos
## SMP, multicore e NUMA
- SMP: processadores compartilham recursos e participam do SO
- Multicore: vários núcleos em um chip
- NUMA: latência de memória depende da localização
## Criação e término
- Linux: fork cria processo, exec substitui imagem do programa
- wait coleta estado do filho; exit termina a execução
- Windows: criação via API, por exemplo CreateProcess
## Sinais e controle
- SIGTERM solicita término; SIGKILL força término no Linux
- SIGSTOP e SIGCONT suspendem e retomam
- Prioridade nice influencia escalonamento normal
## Laboratório Linux
- sleep 120 & ; registre o PID com echo $!
- ps -o pid,ppid,stat,ni,comm -p PID
- kill -STOP PID; kill -CONT PID; kill -TERM PID
## Laboratório Windows
- Get-Process; Get-CimInstance Win32_Process
- Start-Process notepad -PassThru
- Inspecione PID e finalize apenas o processo de teste
## Oficina Prime como estudo de caso
- pgrep -a node; ss -lntp
- Identifique o PID do servidor e os recursos associados
- lsof -p PID; observe /proc/PID/status
## Diagnóstico e revisão
- CPU baixa não comprova ausência de travamento
- Investigue espera por E/S, logs e recursos antes de reiniciar
- EX04: evidências de estados, hierarquia e sinais
