param([switch]$Auto)
$ErrorActionPreference = 'Stop'
function Step($Title,$Concept,$Command){
 Write-Host "`n===== $Title =====" -ForegroundColor Cyan
 Write-Host "CONCEITO: $Concept" -ForegroundColor Yellow
 Write-Host "COMANDO: $Command"
 if (-not $Auto) { Read-Host 'Pressione ENTER para executar' | Out-Null }
}
function Obs($Meaning,$Question){ Write-Host "`nCOMO INTERPRETAR: $Meaning" -ForegroundColor Green; Write-Host "PERGUNTA: $Question" }
function Try-Read([scriptblock]$Action){ try { & $Action } catch { Write-Warning "Consulta indisponível: $($_.Exception.Message)" } }
Write-Host 'UFBRA | Aula 04 - Processos e estados de execução'
Step '1. Programa, processo e pai' 'Programa é receita; processo é a receita em execução. PID identifica a instância; ParentProcessId identifica o processo que a criou.' 'Get-CimInstance Win32_Process -Filter ProcessId'
Try-Read { Get-CimInstance Win32_Process -Filter "ProcessId=$PID" | Select-Object ProcessId,ParentProcessId,Name | Format-Table }
Obs 'PID pode ser reutilizado após término. O pai pode já ter terminado.' 'Duas execuções do mesmo programa têm o mesmo PID?'
Step '2. Duas instâncias e espera' 'Vamos criar dois processos PowerShell que aguardam um temporizador durante 60 segundos.' 'Start-Process powershell.exe -PassThru; Get-Process'
$children=@(); try {
 foreach($i in 1..2){ $children+=Start-Process -FilePath powershell.exe -ArgumentList '-NoProfile -NonInteractive -Command "Start-Sleep -Seconds 60"' -WindowStyle Hidden -PassThru }
 Start-Sleep -Milliseconds 700
 $children | Select-Object Id,ProcessName,CPU,HasExited | Format-Table
 Try-Read { foreach($child in $children){ Get-CimInstance Win32_Process -Filter "ProcessId=$($child.Id)" | Select-Object ProcessId,ParentProcessId,Name } }
 Obs 'Mesmo executável, PIDs diferentes. CPU é tempo acumulado; espera por temporizador não significa travamento.' 'O que pode tornar uma tarefa pronta novamente?'
 Step '3. Estados das threads' 'Windows escalona threads. Uma thread pode aguardar um evento ou estar pronta. Esta consulta observa estados, sem suspender processos de terceiros.' 'Get-Process; Threads; ThreadState'
 foreach($child in $children){ $child.Refresh(); if(-not $child.HasExited){ Try-Read { $child.Threads | Select-Object -First 8 Id,ThreadState | Format-Table } } }
 Write-Host 'MODELO DIDÁTICO: pronto -> execução -> espera -> pronto; suspensão administrativa é distinta da espera.'
 Obs 'Wait é um estado de thread, não de todo o processo; os estados mudam rapidamente. Não usamos uma API de suspensão nesta aula.' 'Por que uma thread em espera não necessariamente travou?'
 Step '4. Encerrar e verificar' 'Finalizar um processo libera recursos. Vamos finalizar somente os processos criados neste script.' 'Stop-Process -InputObject; HasExited'
 foreach($child in $children){ if(-not $child.HasExited){ Stop-Process -InputObject $child -ErrorAction SilentlyContinue; [void]$child.WaitForExit(3000) }; $child.Refresh(); Write-Host "PID $($child.Id) encerrado: $($child.HasExited)" }
 Obs 'True indica que o processo terminou. Não confunda término com suspensão.' 'O que acontece com o PID depois do término?'
} finally { foreach($child in $children){ if(-not $child.HasExited){ Stop-Process -InputObject $child -ErrorAction SilentlyContinue }; $child.Dispose() } }
Step '5. Mudança de contexto (modelo)' 'O SO salva e restaura estados de execução. Como pausar uma questão e anotar onde parou.' 'Write-Host (simulação, não medição do kernel)'
Write-Host 'P1 executa -> salva contexto P1 -> restaura P2 -> P2 executa -> salva contexto P2 -> restaura P1'
Obs 'Alternância em uma CPU é concorrência; em CPUs distintas pode haver paralelismo. O esquema não mede o custo real da troca.' 'Concorrência implica execução simultânea?'
Write-Host 'FIXAÇÃO: explique PID, PPID, pronto, executando, espera, suspensão e término.'
