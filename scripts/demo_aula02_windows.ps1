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
Write-Host 'UFBRA | Aula 02 - Arquitetura e componentes'
Step '1. CPU e núcleos' 'A CPU executa instruções. Núcleos e CPUs lógicas permitem distribuir trabalho; registradores e cache ajudam a reduzir acessos mais lentos.' 'Get-CimInstance Win32_Processor'
Try-Read { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors | Format-List }
Obs 'Núcleos e processadores lógicos não são necessariamente iguais. A VM vê os recursos atribuídos a ela.' 'Quatro CPUs lógicas garantem quatro vezes o desempenho?'
Step '2. RAM e disco' 'RAM é a bancada de trabalho volátil; disco é armazenamento persistente. O SO administra os dois.' 'Get-CimInstance Win32_OperatingSystem; Get-CimInstance Win32_LogicalDisk'
Try-Read { Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory | Format-List }
Try-Read { Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,FileSystem,Size,FreeSpace | Format-Table }
Obs 'A memória CIM está em KiB; os tamanhos do disco em bytes. Veja também Desempenho no Gerenciador de Tarefas.' 'RAM e SSD têm a mesma função?'
Step '3. Drivers e entrada/saída' 'Drivers permitem ao SO dialogar com dispositivos. DMA permite transferências sem que a CPU copie cada unidade.' 'Get-CimInstance Win32_PnPEntity; modelo de DMA'
Try-Read { Get-CimInstance Win32_PnPEntity | Select-Object -First 8 Name,Status | Format-Table }
Write-Host 'MODELO DIDÁTICO (não é medição DMA): CPU prepara buffer; controlador transfere dados; dispositivo sinaliza conclusão.'
Obs 'A consulta enumera dispositivos reconhecidos, não mede DMA. O esquema representa o conceito.' 'Por que DMA reduz trabalho da CPU?'
Step '4. Carga limitada de CPU' 'Vamos comparar espera e cálculo por poucos segundos. A carga termina sozinha e não altera o sistema.' 'Start-Job; Start-Sleep; Get-Process (CPU acumulada)'
$jobs=@(); try {
 $jobs+=Start-Job { Start-Sleep -Seconds 8 }
 $jobs+=Start-Job { $sw=[Diagnostics.Stopwatch]::StartNew(); while($sw.Elapsed.TotalSeconds -lt 4){ [void][Math]::Sqrt(12345) } }
 Start-Sleep -Seconds 2
 Get-Process -Name powershell -ErrorAction SilentlyContinue | Select-Object Id,CPU,WorkingSet64 | Format-Table
 $jobs | Select-Object Id,State | Format-Table
 Wait-Job -Job $jobs -Timeout 12 | Out-Null
} finally { $jobs | Stop-Job -ErrorAction SilentlyContinue; $jobs | Remove-Job -Force -ErrorAction SilentlyContinue }
Obs 'CPU em Get-Process é tempo acumulado em segundos, não percentual instantâneo. O Gerenciador de Tarefas permite observar atividade atual; os jobs têm custo de inicialização.' 'CPU alta durante cálculo é necessariamente defeito?'
Write-Host 'FIXAÇÃO: explique CPU, RAM, driver, E/S, DMA e interrupção.'
