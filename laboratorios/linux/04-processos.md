# LAB04 — processos Linux
Em terminal comum, execute apenas sobre o processo criado por você:
```bash
sleep 120 &
p=$!
ps -o pid,ppid,stat,ni,comm -p "$p"
kill -STOP "$p"
ps -o pid,ppid,stat,comm -p "$p"
kill -CONT "$p"
ps -o pid,ppid,stat,comm -p "$p"
kill -TERM "$p"
wait "$p"
```
Registre PID, PPID e estados. T indica suspensão; S indica espera interrompível. Não confunda estados Linux com o modelo clássico. Para Oficina Prime em execução: `pgrep -a node`, `ss -lntp`, `lsof -p PID` (substitua PID, apenas observação).
