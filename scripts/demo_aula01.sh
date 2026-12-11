#!/usr/bin/env bash
set -u
# Demonstração guiada. Não requer sudo. Ctrl+C encerra.
step(){ printf '\n===== %s =====\nCONCEITO: %s\nCOMANDO: %s\n' "$1" "$2" "$3"; if [[ ${1:-} != '' && ${AUTO:-0} != 1 ]]; then read -r -p 'Pressione ENTER para executar... ' _ || true; fi; }
obs(){ printf '\nCOMO INTERPRETAR: %s\nPERGUNTA: %s\n' "$1" "$2"; }
run(){ "$@" || printf 'Consulta indisponível neste ambiente. Continue a demonstração.\n'; }
echo 'UFBRA | Aula 01 — Fundamentos dos sistemas operacionais'
step '1. Qual é o sistema operacional?' 'O SO organiza os recursos como um gerente organiza uma empresa. Linux é o núcleo; Ubuntu é uma distribuição que inclui o núcleo e outros programas.' 'cat /etc/os-release; uname -r'
run cat /etc/os-release; run uname -r
obs 'PRETTY_NAME identifica a distribuição; uname -r informa a versão do kernel, não a versão do Ubuntu.' 'Qual a diferença entre Ubuntu e kernel Linux?'
step '2. Terminal e shell' 'Terminal é a interface de entrada e saída. Bash interpreta os comandos; a interface gráfica oferece janelas e ícones.' 'echo; pwd; ps -p $$'
echo "Olá, turma!"; pwd; ps -p $$ -o pid,comm
obs 'pwd mostra o diretório atual. O shell é um programa em execução, não o próprio kernel.' 'É possível usar o SO sem interface gráfica?'
step '3. Programas em execução' 'Um processo é uma instância de um programa. O PID é seu identificador temporário, como uma senha de atendimento.' 'ps -e -o pid,comm'
ps -e -o pid,comm | head -n 15
obs 'Cada linha representa um processo. A lista é um retrato de um instante e muda continuamente.' 'Por que há vários processos mesmo sem abrir aplicativos?'
step '4. O SO fornece serviços' 'Ao solicitar a hora, um programa usa serviços oferecidos pelo sistema. O SO controla o acesso aos recursos.' 'date; id; uptime'
run date; run id; run uptime
obs 'O relógio, a identidade e o tempo de funcionamento são informações fornecidas pelo sistema. Não é necessário acessar diretamente o hardware.' 'Que outros serviços o SO oferece a um navegador?'
echo 'FIXAÇÃO: explique SO, kernel, terminal, shell e processo com suas próprias palavras.'
