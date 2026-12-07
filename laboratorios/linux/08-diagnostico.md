# LAB08 — Administração e diagnóstico (Ubuntu)
Em terminal comum, inspecione sem alterar serviços:

```bash
uptime
free -h
df -hT
systemctl --failed
journalctl -p warning -n 20 --no-pager
ps -eo pid,ppid,stat,comm --sort=-%cpu | head -n 10
```
Se o journal estiver restrito, registre essa limitação; não eleve privilégios sem autorização. Para observar um servidor de laboratório já em execução, use `pgrep -a node` e `ss -lntp`. Se não houver servidor, descreva a investigação proposta.

Crie um arquivo fictício no seu diretório de laboratório, não em arquivos do sistema:
```bash
mkdir -p ~/lab-so/diagnostico
cd ~/lab-so/diagnostico
printf 'registro de teste
' > registro.txt
chmod 660 registro.txt
ls -l registro.txt
```
Registre sintoma, hipótese, evidência, teste e conclusão. O histórico do Bash pode ser gravado com `history -a`; desligue corretamente. Não inclua dados privados nos registros entregues.
