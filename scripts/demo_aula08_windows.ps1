$ErrorActionPreference='Stop'
function Step($s){Read-Host "`n$s - ENTER" | Out-Null}
$lab=Join-Path ([IO.Path]::GetTempPath()) ('ufbra-'+[guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $lab | Out-Null
try {
 Write-Host 'UFBRA | Aula 08 - Diagnostico'; Get-Date
Write-Host 'CONCEITO: Colete evidências antes de reiniciar. CPU, memória e disco são hipóteses diferentes.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-CimInstance; Get-Process'
 Step '1. CPU, RAM, disco, processos'
 Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" | Select-Object Name,PercentProcessorTime
 Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory
 Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,Size,FreeSpace
 Get-Process | Sort-Object CPU -Descending | Select-Object -First 8 Id,ProcessName,CPU,WorkingSet64 | Format-Table
 Write-Host 'CPU de Get-Process = segundos acumulados, nao porcentagem.'
Write-Host 'COMO INTERPRETAR: PercentProcessorTime é uso de CPU; FreePhysicalMemory está em KiB; Size e FreeSpace em bytes; CPU de Get-Process é tempo acumulado.' -ForegroundColor Green
Write-Host 'CONCEITO: whoami mostra grupos; Get-Acl mostra quem tem acesso ao arquivo fictício.' -ForegroundColor Yellow
Write-Host 'COMANDOS: whoami /groups; Get-Acl'
 Step '2. Identidade e ACL: somente arquivo ficticio'
 whoami /groups; $f=Join-Path $lab 'registro.txt'; Set-Content -LiteralPath $f -Value 'registro didatico'; Get-Acl -LiteralPath $f | Format-List Owner,AccessToString
 Write-Host 'ACL do Windows nao equivale diretamente a chmod 660. Nenhuma ACL real foi modificada.'
Write-Host 'COMO INTERPRETAR: ACL lista regras de acesso; não corresponde diretamente aos três dígitos chmod.' -ForegroundColor Green
Write-Host 'CONCEITO: Serviços executam tarefas em segundo plano; eventos registram ocorrências.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-Service; Get-WinEvent'
 Step '3. Servicos e eventos: consulta'
 Get-Service | Select-Object -First 10 Name,Status | Format-Table
 try{Get-WinEvent -LogName System -MaxEvents 10 | Select-Object TimeCreated,Id,LevelDisplayName,ProviderName | Format-Table}catch{Write-Warning 'Log indisponivel ou acesso restrito.'}
Write-Host 'COMO INTERPRETAR: Status indica estado, não saúde completa. Compare horário e origem de eventos; acesso pode ser restrito.' -ForegroundColor Green
Write-Host 'CONCEITO: Copy-Item copia um arquivo fictício; SHA256 gera uma impressão digital do conteúdo.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Copy-Item; Get-FileHash'
 Step '4. Backup e integridade'
 $copy=Join-Path $lab 'copia.txt'; Copy-Item -LiteralPath $f -Destination $copy; Get-FileHash -LiteralPath $f,$copy -Algorithm SHA256 | Format-Table
Write-Host 'COMO INTERPRETAR: Hashes iguais dão forte evidência de conteúdo igual, mas não provam que todo backup é recuperável.' -ForegroundColor Green
Write-Host 'CONCEITO: Node pode hospedar uma aplicação web; porta em escuta recebe conexões.' -ForegroundColor Yellow
Write-Host 'COMANDOS: Get-Process; Get-NetTCPConnection'
 Step '5. Oficina Prime: processos Node e portas locais em escuta'
 Get-Process -Name node -ErrorAction SilentlyContinue | Select-Object Id,ProcessName
 try{Get-NetTCPConnection -State Listen | Select-Object -First 15 LocalAddress,LocalPort,OwningProcess | Format-Table}catch{Write-Warning 'Consulta indisponivel.'}
Write-Host 'COMO INTERPRETAR: Uma porta aberta não garante saúde da aplicação. Não iniciamos nem encerramos serviços.' -ForegroundColor Green
Write-Host 'CONCEITO: Cenário inventado: qual recurso investigar primeiro?' -ForegroundColor Yellow
Write-Host 'COMANDOS: nenhum: estudo de caso fictício'
 Step '6. Caso ficticio: CPU 8%, RAM disponivel 3 GiB, disco 98%, falha de gravacao'
 Write-Host 'Hipotese: falta de espaco. Confirme volume e horario; nao apague arquivos do sistema.'
Write-Host 'COMO INTERPRETAR: Confirme volume, espaço, permissões e logs antes de modificar o sistema.' -ForegroundColor Green
}finally{Remove-Item -LiteralPath $lab -Recurse -Force}
