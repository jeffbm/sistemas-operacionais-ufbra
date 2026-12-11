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
Write-Host 'UFBRA | Aula 01 - Fundamentos dos sistemas operacionais'
Step '1. Qual é o sistema operacional?' 'O SO organiza os recursos. O Windows inclui o núcleo NT, serviços e interfaces.' 'Get-CimInstance Win32_OperatingSystem'
Try-Read { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber | Format-List }
Obs 'Caption identifica o produto; Version e BuildNumber identificam a versão/build. Não são a versão do PowerShell.' 'Qual a função do núcleo?'
Step '2. Terminal e shell' 'O terminal exibe entrada e saída. PowerShell interpreta comandos; a interface gráfica oferece janelas e ícones.' 'Write-Host; Get-Location; $PSVersionTable.PSVersion'
Write-Host 'Olá, turma!'; Get-Location; $PSVersionTable.PSVersion
Obs 'Get-Location mostra o diretório atual; PSVersion é a versão do shell.' 'É possível usar o SO sem interface gráfica?'
Step '3. Programas em execução' 'Processo é uma instância de um programa. PID identifica um processo naquele momento.' 'Get-Process'
Get-Process | Select-Object -First 15 Id,ProcessName | Format-Table
Obs 'Id é o PID; ProcessName é o nome. A lista muda enquanto o sistema funciona.' 'Por que há processos mesmo sem abrir aplicativos?'
Step '4. O SO fornece serviços' 'Programas pedem ao sistema informações como horário e identidade; não precisam acessar diretamente o hardware.' 'Get-Date; whoami; Get-CimInstance Win32_OperatingSystem'
Get-Date; whoami; Try-Read { Get-CimInstance Win32_OperatingSystem | Select-Object LastBootUpTime | Format-List }
Obs 'O sistema oferece relógio, identidade e informações de inicialização.' 'Que outros serviços o SO oferece a um navegador?'
Write-Host 'FIXAÇÃO: explique SO, kernel, terminal, shell e processo.'
