#!/usr/bin/env bash
set -u
# Demonstração guiada. Não requer sudo. Ctrl+C encerra.
step(){ printf '\n===== %s =====\nCONCEITO: %s\nCOMANDO: %s\n' "$1" "$2" "$3"; if [[ ${1:-} != '' && ${AUTO:-0} != 1 ]]; then read -r -p 'Pressione ENTER para executar... ' _ || true; fi; }
obs(){ printf '\nCOMO INTERPRETAR: %s\nPERGUNTA: %s\n' "$1" "$2"; }
run(){ "$@" || printf 'Consulta indisponível neste ambiente. Continue a demonstração.\n'; }
echo 'UFBRA | Aula 03 — Virtualização e sistemas de arquivos'
step '1. Hospedeiro e convidado' 'Uma VM é como um computador dentro de outro. VirtualBox é um hipervisor tipo 2; o convidado tem seu próprio SO.' 'systemd-detect-virt (se disponível); uname -r'
if command -v systemd-detect-virt >/dev/null; then systemd-detect-virt || true; else echo 'Detector indisponível'; fi
run uname -r
obs 'Uma detecção positiva indica virtualização. Uma resposta none não prova ausência em todos os ambientes. Não alteraremos a VM nem seus discos.' 'Qual é o hospedeiro e qual é o convidado no laboratório?'
step '2. Discos e sistemas de arquivos' 'Partições dividem o disco; sistemas de arquivos organizam nomes e dados. NTFS, ext4, FAT32 e exFAT são exemplos.' 'lsblk -o NAME,SIZE,TYPE,FSTYPE; df -hT'
run lsblk -o NAME,SIZE,TYPE,FSTYPE; df -hT | head -n 12
obs 'df mostra volumes montados e espaço livre. lsblk mostra dispositivos de bloco. Nenhum comando formata o disco.' 'Partição e sistema de arquivos são a mesma coisa?'
lab=$(mktemp -d) || exit 1
trap 'rm -rf -- "$lab"' EXIT
step '3. Caminhos e arquivos' 'Caminho absoluto começa em /; relativo depende da pasta atual. Vamos trabalhar apenas numa pasta temporária própria.' 'mkdir; cd; pwd; printf; ls; cat; cp; mv; rm'
mkdir "$lab/documentos"; cd "$lab" || exit 1; pwd
printf 'Registro fictício da aula 03\n' > documentos/a.txt
ls -l documentos; cat documentos/a.txt; cat "$lab/documentos/a.txt"
cp documentos/a.txt documentos/b.txt; mv documentos/b.txt documentos/c.txt; ls -l documentos; rm -- documentos/c.txt; ls -l documentos
obs 'Os dois cat leram o mesmo arquivo por caminhos diferentes. cp copia; mv move ou renomeia; rm remove. Só removemos uma cópia criada aqui.' 'Como localizar a.txt a partir de outra pasta?'
step '4. Permissões Linux' 'r=4 (ler), w=2 (escrever), x=1 (executar ou atravessar diretório). O trio representa proprietário, grupo e outros.' 'chmod 600 documentos/a.txt; chmod 660 documentos/a.txt; chmod 770 documentos; ls -ld'
chmod 600 documentos/a.txt; ls -l documentos/a.txt
chmod 660 documentos/a.txt; ls -l documentos/a.txt
chmod 770 documentos; ls -ld documentos
obs '600: só proprietário lê/escreve. 660: proprietário e grupo leem/escrevem. 770 na pasta permite ao dono/grupo listar, modificar e atravessar conforme demais permissões. Não estamos concedendo acesso real a um grupo novo.' 'Por que x é importante em um diretório?'
cd / || exit 1
echo 'FIXAÇÃO: diferencie VM, partição, sistema de arquivos e caminho. A pasta temporária será removida.'
