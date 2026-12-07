# Laboratório 1 — reconhecimento
uname -r; cat /etc/os-release; ps -e; pwd
# Laboratório 2 — recursos
lscpu; free -h; lsblk; top (q para sair). Opcional em VM: stress-ng --cpu 1 --timeout 15s. Observe antes/durante/depois.
# Laboratório 3 — arquivos
mkdir -p ~/lab-so/comercial
cd ~/lab-so/comercial
printf "teste\n" > registro.txt
cp registro.txt copia.txt
chmod 770 .
chmod 660 registro.txt copia.txt
ls -ld .; ls -l; lsblk -f; df -hT; du -sh ~/lab-so
Não use sudo ou altere arquivos do sistema. Registre resultados e interprete.
