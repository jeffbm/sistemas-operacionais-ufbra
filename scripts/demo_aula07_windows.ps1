$ErrorActionPreference='Stop'
function Step($s){ Read-Host "`n$s - ENTER" | Out-Null }
Write-Host 'UFBRA | Aula 07 - Memoria'
Write-Host 'CONCEITO: RAM é a bancada de trabalho; memória comprometida é o compromisso de memória virtual do sistema.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-CimInstance Win32_OperatingSystem; contadores de memória'
Step '1. RAM e memoria disponivel (CIM em KiB; Task Manager para committed)'
Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory | Format-List
Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory | Select-Object AvailableMBytes,CommittedBytes,CommitLimit,PagesInputPersec,PagesOutputPersec | Format-List
Write-Host 'COMO INTERPRETAR: AvailableMBytes estima RAM disponível; CommittedBytes e CommitLimit medem compromisso e limite. PagesInput/OutputPersec não são exclusivamente swap.' -ForegroundColor Green
Write-Host 'CONCEITO: Working set é memória residente; memória privada é memória comprometida privadamente pelo processo.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-Process'
Step '2. Processos: working set e memoria privada (bytes)'
Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 8 Id,ProcessName,WorkingSet64,PrivateMemorySize64 | Format-Table
Write-Host 'COMO INTERPRETAR: Compare os valores em bytes. Não some working sets como total de RAM: páginas podem ser compartilhadas.' -ForegroundColor Green
Write-Host 'CONCEITO: Modelo de páginas de 4096 bytes. Divisão inteira dá página; resto dá deslocamento. MMU traduz e TLB guarda traduções recentes.' -ForegroundColor Yellow
Write-Host 'COMANDOS: PowerShell: simulação de paginação'
Step '3. Traducao de endereco e substituicao (modelo didatico)'
$va=4500; $size=4096; $page=[math]::Floor($va/$size); $offset=$va%$size; $table=@{0=2;1=5;3=1}; $pa=$table[[int]$page]*$size+$offset
Write-Host '4500 = 1 x 4096 + 404; página 1 está no quadro 5; físico = 5 x 4096 + 404.'
Write-Host "VA=$va pagina=$page deslocamento=$offset PA=$pa"
Write-Host 'Pagina 2 ausente: page fault. TLB miss nao implica page fault.'
foreach($policy in 'FIFO','LRU'){
 $frames=New-Object 'System.Collections.Generic.List[int]'; $faults=0; Write-Host $policy
 foreach($p in 1,2,3,1,4,2){$hit=$frames.Contains($p); if(!$hit){$faults++;if($frames.Count -eq 3){$frames.RemoveAt(0)};$frames.Add($p)}elseif($policy -eq 'LRU'){[void]$frames.Remove($p);$frames.Add($p)}; Write-Host "$p : $($frames -join ',') hit=$hit"}; Write-Host "Falhas: $faults"
}
Write-Host 'COMO INTERPRETAR: FIFO elimina a mais antiga; LRU a menos recentemente usada. Falha significa página não residente neste modelo.' -ForegroundColor Green
Write-Host 'CONCEITO: Vamos tocar 16 MiB sem tentar esgotar a RAM.' -ForegroundColor Yellow
Write-Host 'COMANDOS: PowerShell: vetor de 16 MiB'
Step '4. Alocacao limitada de 16 MiB'
$p=Get-Process -Id $PID; Write-Host "Working set antes: $($p.WorkingSet64) bytes"
$a=New-Object byte[] (16*1024*1024); for($i=0;$i -lt $a.Length;$i+=4096){$a[$i]=1}; $p.Refresh(); Write-Host "Working set depois: $($p.WorkingSet64) bytes"; $a=$null
Write-Host 'A variacao nao precisa ser exatamente 16 MiB; o processo termina ao fechar o script.'
Write-Host 'COMO INTERPRETAR: A variação de working set pode não ser exatamente 16 MiB; liberar a referência não garante redução imediata.' -ForegroundColor Green
