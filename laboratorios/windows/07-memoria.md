# LAB07 — Memória e desempenho (Windows)
Abra Gerenciador de Tarefas → Desempenho → Memória. Observe memória disponível e comprometida. Execute no PowerShell:

```powershell
Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory
```
Os valores CIM são expressos em KiB. Compare antes/depois de abrir uma aplicação leve. Se tiver acesso ao Ubuntu, compare os indicadores, lembrando que VM e host possuem limites diferentes. Não force falta de memória.
