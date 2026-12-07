# LAB08 — Administração e diagnóstico (Windows)
Abra Gerenciador de Tarefas e Monitor de Recursos. No PowerShell, inspecione:
```powershell
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5
Get-Service | Select-Object -First 10
Get-Volume
Get-WinEvent -LogName System -MaxEvents 10
```
CPU no Get-Process é tempo acumulado, não percentual instantâneo. Se algum log estiver restrito, registre a limitação. Não encerre processos alheios nem desabilite serviços. No seu diretório de laboratório, consulte a ACL de um arquivo próprio com Get-Acl. Apresente hipótese e evidência, proponha correção reversível. Não publique dados pessoais.
