#!/usr/bin/env bash
set -u
# Roteiro didático: explicar, prever, executar e interpretar.
# Os comandos de observação não alteram configurações do sistema.
explica(){ printf "\nCONCEITO: %s\n" "$1"; }
observa(){ printf "\nCOMO INTERPRETAR: %s\n" "$1"; }
pause(){ printf '\n%s — ENTER\n' "$1"; read -r _ || true; }
lab=$(mktemp -d); trap 'rm -rf -- "$lab"' EXIT; trap 'exit 130' INT; trap 'exit 143' TERM
printf 'UFBRA | Aula 08 — Diagnóstico\n'; date
explica 'Antes de reiniciar um computador lento, colete evidências. Cada comando abaixo mede um recurso diferente.'
printf '%s\n' 'COMANDOS: uptime; free -h; df -hT; ps; vmstat 1 3'
pause '1. Evidências: CPU, RAM, disco e processos'; uptime; free -h; df -hT; ps -eo pid,comm,pcpu,pmem --sort=-pcpu | head -n 10; vmstat 1 3
observa 'uptime: carga média (não percentual de CPU); free: memória disponível; df: espaço por volume; ps: uso de CPU histórico; vmstat: amostras. Uma leitura isolada não identifica a causa.'
explica 'id mostra usuário e grupos. Criamos um arquivo temporário e comparamos 600 e 660. Cada dígito representa dono, grupo e outros; r=4, w=2, x=1.'
printf '%s\n' 'COMANDOS: id; chmod 600 e 660; ls -l'
pause '2. Identidade e permissões de arquivo fictício'; id; printf 'registro didático\n' > "$lab/registro.txt"; chmod 600 "$lab/registro.txt"; ls -l "$lab/registro.txt"; chmod 660 "$lab/registro.txt"; ls -l "$lab/registro.txt"
observa '600 = rw-------; 660 = rw-rw----. O grupo ganhou leitura e escrita, não execução. Nenhum arquivo do sistema foi alterado.'
explica 'Serviço é um programa que atende funções do sistema. Logs registram eventos. Consultaremos falhas e avisos sem mudar serviços.'
printf '%s\n' 'COMANDOS: systemctl --failed; journalctl (metadados)'
pause '3. Serviços e metadados de eventos (somente consulta)'; systemctl --failed --no-pager || true; journalctl -p warning -n 10 --no-pager -o json 2>/dev/null | python3 -c 'import sys,json;[(lambda j:print(j.get("__REALTIME_TIMESTAMP"),j.get("PRIORITY"),j.get("SYSLOG_IDENTIFIER","?")))(json.loads(l)) for l in sys.stdin if l.strip()]' || true
observa 'Um aviso não prova a causa da lentidão. Compare horário e contexto. Se systemd ou logs não estiverem acessíveis, a consulta pode não retornar dados.'
explica 'Copiamos um arquivo fictício. SHA-256 calcula uma impressão digital do conteúdo.'
printf '%s\n' 'COMANDOS: cp; sha256sum; cmp; du'
pause '4. Backup e integridade'; cp "$lab/registro.txt" "$lab/copia.txt"; sha256sum "$lab/registro.txt" "$lab/copia.txt"; cmp -s "$lab/registro.txt" "$lab/copia.txt" && echo 'Conteúdo igual'; du -sh "$lab"
observa 'Hashes iguais indicam conteúdo igual com altíssima confiança; cmp verifica os bytes diretamente. Isso não testa uma estratégia completa de recuperação.'
explica 'Uma aplicação web pode ter um processo Node e uma porta TCP em escuta. Vamos apenas consultar.'
printf '%s\n' 'COMANDOS: pgrep -x node; ss -lnt'
pause '5. Oficina Prime: inspeção local (não inicia nem encerra servidor)'; pgrep -x node || true; ss -lnt | head -n 15
observa 'Uma porta em escuta não prova que a aplicação está saudável. Ausência de Node não é erro se o servidor não foi iniciado.'
explica 'Este cenário é inventado, não é uma medição do computador. Qual recurso você investigaria primeiro?'
printf '%s\n' 'COMANDOS: nenhum: estudo de caso fictício'
pause '6. Caso fictício: CPU 8%, RAM disponível 3 GiB, disco 98%, falha de gravação'; echo 'Hipótese: falta de espaço; confirme volume e horário. Não apague arquivos do sistema.'
echo 'Fim. Arquivos temporários serão removidos.'
observa 'Confirme o volume usado pela aplicação, espaço livre, permissões e logs antes de intervir.'
