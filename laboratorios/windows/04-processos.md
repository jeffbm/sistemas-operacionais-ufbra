# LAB04 — PowerShell
```powershell
$p = Start-Process powershell.exe -ArgumentList '-NoProfile','-Command','Start-Sleep -Seconds 120' -PassThru
Get-Process -Id $p.Id
Get-CimInstance Win32_Process -Filter "ProcessId=$($p.Id)" | Select-Object ProcessId,ParentProcessId,Name
Stop-Process -Id $p.Id
```
Registre PID e PPID. Não encerre processos alheios. Compare com o Gerenciador de Tarefas.
