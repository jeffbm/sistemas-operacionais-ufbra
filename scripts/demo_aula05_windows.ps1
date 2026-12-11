$ErrorActionPreference = 'Stop'
function Section($s) { Write-Host "`n============================================================" -ForegroundColor Cyan; Write-Host $s -ForegroundColor Cyan }
function Pause-Demo { [void](Read-Host 'Pressione ENTER para continuar') }
$workers = @()
function Measure-Workers {
    $before = @($workers | ForEach-Object { $_.Refresh(); $_.TotalProcessorTime.TotalSeconds })
    $clock = [Diagnostics.Stopwatch]::StartNew()
    Start-Sleep -Seconds 3
    $elapsed = $clock.Elapsed.TotalSeconds
    for ($i=0; $i -lt $workers.Count; $i++) {
        $w=$workers[$i]; $w.Refresh()
        [pscustomobject]@{ PID=$w.Id; Prioridade=$w.PriorityClass; 'CPU % (1 CPU)'=[math]::Round(100*($w.TotalProcessorTime.TotalSeconds-$before[$i])/$elapsed,1) }
    }
}
function Stop-Workers { foreach($w in $workers) { try { if(-not $w.HasExited) { $w.Kill(); [void]$w.WaitForExit(2000) } } catch {} } }
function Sim($rows, [string]$alg, [int]$quantum=2) {
    $n=$rows.Count; $rem=@($rows | ForEach-Object { [int]$_.B }); $first=@( -1 )*$n; $end=@( -1 )*$n
    $t=0; $cur=-1; $used=0; $queue=New-Object 'System.Collections.Generic.Queue[int]'; $seen=@{}; $timeline=New-Object 'System.Collections.Generic.List[object]'
    while (($rem | Measure-Object -Sum).Sum -gt 0) {
        $ready=@(0..($n-1) | Where-Object { $rem[$_] -gt 0 -and $rows[$_].A -le $t })
        if($alg -eq 'RR') {
            foreach($i in ($ready | Sort-Object @{Expression={$rows[$_].A}}, @{Expression={$_}})) { if(-not $seen.ContainsKey($i)) { $queue.Enqueue($i); $seen[$i]=$true } }
            if($cur -ge 0 -and ($rem[$cur] -eq 0 -or $used -ge $quantum)) { if($rem[$cur] -gt 0){$queue.Enqueue($cur)}; $cur=-1 }
            if($cur -lt 0 -and $queue.Count -gt 0){$cur=$queue.Dequeue(); $used=0}
        } elseif($alg -eq 'SRTF' -or $cur -lt 0 -or $rem[$cur] -eq 0) {
            $cur=-1
            if($ready.Count -gt 0) {
                $ordered=@($ready | Sort-Object @{Expression={ $idx=$_; switch($alg){ 'SRTF' {$rem[$idx]; break} 'SJF' {$rows[$idx].B; break} 'PRIORIDADE' {$rows[$idx].P; break} default {0} } }}, @{Expression={$rows[$_].A}}, @{Expression={$_}})
                $cur=[int]$ordered[0]
            }
        }
        $label='IDLE'; if($cur -ge 0){$label=$rows[$cur].Name}
        if($timeline.Count -gt 0 -and $timeline[$timeline.Count-1].Name -eq $label){$timeline[$timeline.Count-1].End=$t+1} else { $timeline.Add([pscustomobject]@{Name=$label;Start=$t;End=$t+1}) }
        if($cur -ge 0){if($first[$cur] -lt 0){$first[$cur]=$t}; $rem[$cur]--; $used++; if($rem[$cur] -eq 0){$end[$cur]=$t+1}}
        $t++
    }
    $metrics=@(for($i=0;$i -lt $n;$i++){ [pscustomobject]@{Proc=$rows[$i].Name;A=$rows[$i].A;B=$rows[$i].B;Prio=$rows[$i].P;F=$first[$i];C=$end[$i];Espera=$end[$i]-$rows[$i].A-$rows[$i].B;Retorno=$end[$i]-$rows[$i].A;Resposta=$first[$i]-$rows[$i].A} })
    Write-Host ('Gantt: '+ (($timeline | ForEach-Object { '{0} [{1}-{2}]' -f $_.Name,$_.Start,$_.End }) -join ' | '))
    $metrics | Format-Table -AutoSize | Out-Host
    $avg=[pscustomobject]@{Algoritmo=$alg;Espera=($metrics.Espera | Measure-Object -Average).Average;Retorno=($metrics.Retorno | Measure-Object -Average).Average;Resposta=($metrics.Resposta | Measure-Object -Average).Average}
    Write-Host ('Medias: espera {0:F2} | retorno {1:F2} | resposta {2:F2}' -f $avg.Espera,$avg.Retorno,$avg.Resposta)
    return $avg
}
function Row($name,$a,$b,$p){[pscustomobject]@{Name=$name;A=$a;B=$b;P=$p}}
try {
Write-Host 'CONCEITO: Núcleo físico é uma unidade de processamento; CPU lógica é o recurso disponível ao escalonador.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-CimInstance Win32_Processor'
    Section '01 | CPU e nucleos'; Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors | Format-Table -AutoSize; Pause-Demo
Write-Host 'COMO INTERPRETAR: Compare NumberOfCores e NumberOfLogicalProcessors.' -ForegroundColor Green
Write-Host 'CONCEITO: Um processo é um programa em execução. Get-Process consulta os programas ativos.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-Process'
    Section '02 | Processos reais'; Get-Process | Sort-Object CPU -Descending | Select-Object -First 15 Id,ProcessName,CPU,PriorityClass | Format-Table -AutoSize; Write-Host 'CPU nesta tabela = segundos acumulados, nao percentual instantaneo.'; Pause-Demo
Write-Host 'COMO INTERPRETAR: Id é o PID; CPU é tempo acumulado em segundos, não porcentagem; PriorityClass é a classe de prioridade.' -ForegroundColor Green
Write-Host 'CONCEITO: Dois processos de teste disputam uma única CPU lógica; ProcessorAffinity restringe onde podem executar.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Start-Process; ProcessorAffinity; Measure-Workers'
    Section '03 | Concorrencia em uma CPU logica'
    $mask=[Diagnostics.Process]::GetCurrentProcess().ProcessorAffinity.ToInt64(); $bit=1L; while(($mask -band $bit) -eq 0){$bit=$bit -shl 1}
    $code='$end=[DateTime]::UtcNow.AddMinutes(5); while([DateTime]::UtcNow -lt $end){ [void][Math]::Sqrt(12345) }'
    $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($code))
    foreach($i in 1..2){$w=Start-Process -FilePath "$PSHOME\powershell.exe" -ArgumentList @('-NoProfile','-EncodedCommand',$encoded) -WindowStyle Hidden -PassThru; $workers+= $w; $w.ProcessorAffinity=[IntPtr]$bit; $w.PriorityClass='Normal'}
    Write-Host ('P1={0} | P2={1} | mascara CPU={2}' -f $workers[0].Id,$workers[1].Id,$bit); Measure-Workers | Format-Table -AutoSize; Pause-Demo
Write-Host 'COMO INTERPRETAR: CPU % (1 CPU) mede o avanço durante três segundos. Compare os PIDs; ambos podem progredir.' -ForegroundColor Green
Write-Host 'CONCEITO: Suspendemos somente threads do processo de teste P1 pela API do Windows.' -ForegroundColor Yellow
Write-Host 'COMANDOS: API SuspendThread e ResumeThread'
    Section '04 | Suspensao e retomada de threads'
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class DemoThreads {
 [DllImport("kernel32.dll", SetLastError=true)] public static extern IntPtr OpenThread(uint access, bool inherit, uint id);
 [DllImport("kernel32.dll", SetLastError=true)] public static extern uint SuspendThread(IntPtr h);
 [DllImport("kernel32.dll", SetLastError=true)] public static extern uint ResumeThread(IntPtr h);
 [DllImport("kernel32.dll")] public static extern bool CloseHandle(IntPtr h);
}
'@
    $handles=@()
    try {
        $workers[0].Refresh(); foreach($thread in $workers[0].Threads){$h=[DemoThreads]::OpenThread(2,$false,[uint32]$thread.Id); if($h -ne [IntPtr]::Zero){if([DemoThreads]::SuspendThread($h) -ne [uint32]::MaxValue){$handles+=$h}else{[void][DemoThreads]::CloseHandle($h)}}}
        Write-Host "Threads suspensas de P1: $($handles.Count). Suspensao nao equivale a espera por E/S."; Measure-Workers | Format-Table -AutoSize; Pause-Demo
    } finally {foreach($h in $handles){[void][DemoThreads]::ResumeThread($h); [void][DemoThreads]::CloseHandle($h)}}
    Write-Host 'P1 retomado'; Measure-Workers | Format-Table -AutoSize; Pause-Demo
Write-Host 'COMO INTERPRETAR: Observe a queda de CPU do P1; suspender não equivale a bloquear por E/S.' -ForegroundColor Green
Write-Host 'CONCEITO: BelowNormal reduz a preferência de P2 em relação a Normal.' -ForegroundColor Yellow
Write-Host 'COMANDOS: PriorityClass; Measure-Workers'
    Section '05 | Prioridades reais'; $workers[1].PriorityClass='BelowNormal'; Measure-Workers | Format-Table -AutoSize; Write-Host 'Prioridade influencia a preferencia do escalonador; nao garante proporcao fixa.'; Pause-Demo
Write-Host 'COMO INTERPRETAR: Compare as amostras; não existe proporção fixa garantida.' -ForegroundColor Green
} catch { Write-Warning "Demonstracao real interrompida: $_" } finally { Stop-Workers }
Section '06-10 | Simulacao didatica'
$base=@((Row P1 0 5 3),(Row P2 0 3 1),(Row P3 0 1 2)); $alt=@((Row P1 0 5 3),(Row P2 2 3 1),(Row P3 4 1 2)); $pre=@((Row P1 0 5 3),(Row P2 2 1 1))
Write-Host 'Modelo: P1=5, P2=3, P3=1 unidades; todos chegam em t=0. Gantt mostra intervalos de ocupação da CPU.'
Write-Host 'A=chegada B=duracao CPU F=primeiro inicio C=conclusao'; Write-Host 'Retorno=C-A | Espera=Retorno-B | Resposta=F-A'
$notes=[ordered]@{FCFS='Ordem de chegada';SJF='Menor duracao entre prontos, sem preempcao';SRTF='Menor tempo restante, com preempcao';RR='Fila circular, quantum=2';PRIORIDADE='Menor numero = maior prioridade, sem preempcao'}
$results=@(foreach($alg in $notes.Keys){Section "$alg | $($notes[$alg])"; Write-Host "PREVEJA: quem executa primeiro?"; Sim $base $alg; Write-Host "INTERPRETE: espera = tempo na fila; retorno = chegada até conclusão; resposta = chegada até primeiro uso."; Pause-Demo})
Section 'SRTF: preempcao'; $null=Sim $pre SRTF; Pause-Demo
Section 'LAB05: chegadas 0, 2, 4'; foreach($alg in 'SJF','SRTF'){Write-Host $alg; $null=Sim $alt $alg}; Pause-Demo
Section 'Round Robin: efeito do quantum'; foreach($q in 1,2,10){Write-Host "Quantum=$q"; $null=Sim $base RR $q}; Pause-Demo
Section '11 | Comparacao final'; $results | Format-Table Algoritmo,@{L='Espera';E={'{0:F2}' -f $_.Espera}},@{L='Retorno';E={'{0:F2}' -f $_.Retorno}},@{L='Resposta';E={'{0:F2}' -f $_.Resposta}} -AutoSize
Write-Host 'Modelo de uma CPU, sem E/S ou custo de troca de contexto. Nao representa o escalonador real do Windows.'; Pause-Demo
