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
Write-Host 'UFBRA | Aula 03 - Virtualização e sistemas de arquivos'
Step '1. Hospedeiro e convidado' 'Uma VM é como um computador dentro de outro. VirtualBox é hipervisor tipo 2; o convidado tem seu próprio SO.' 'Get-CimInstance Win32_ComputerSystem'
Try-Read { Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model,HypervisorPresent | Format-List }
Obs 'HypervisorPresent pode indicar Hyper-V ou segurança baseada em virtualização, inclusive no host; não prova que o Windows é convidado.' 'Qual é o hospedeiro e qual é o convidado no laboratório?'
Step '2. Discos e sistemas de arquivos' 'Partições dividem discos; sistemas de arquivos organizam nomes e dados. NTFS, ext4, FAT32 e exFAT são exemplos.' 'Get-CimInstance Win32_LogicalDisk; Get-Partition (se disponível)'
Try-Read { Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Select-Object DeviceID,FileSystem,Size,FreeSpace | Format-Table }
if(Get-Command Get-Partition -ErrorAction SilentlyContinue){ Try-Read { Get-Partition | Select-Object DiskNumber,PartitionNumber,DriveLetter,Size | Format-Table } }
Obs 'DeviceID indica a unidade; FileSystem indica o formato do volume. Consultar não formata nem modifica o disco.' 'Partição e sistema de arquivos são a mesma coisa?'
$lab=Join-Path ([IO.Path]::GetTempPath()) ('ufbra03-'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $lab | Out-Null
Push-Location $lab
try {
 Step '3. Caminhos e arquivos' 'Caminho absoluto identifica a localização completa; relativo depende da pasta atual. Usaremos uma pasta temporária exclusiva.' 'New-Item; Get-Location; Set-Content; Get-Content; Copy-Item; Move-Item; Remove-Item'
 New-Item -ItemType Directory -Path documentos | Out-Null
 Get-Location; Set-Content -Path documentos/a.txt -Value 'Registro fictício da aula 03' -Encoding UTF8
 Get-ChildItem documentos; Get-Content documentos/a.txt; Get-Content (Join-Path $lab 'documentos/a.txt')
 Copy-Item documentos/a.txt documentos/b.txt; Move-Item documentos/b.txt documentos/c.txt; Get-ChildItem documentos
 Remove-Item -LiteralPath documentos/c.txt; Get-ChildItem documentos
 Obs 'Os dois Get-Content leram o mesmo arquivo por caminhos diferentes. Apenas a cópia criada aqui foi removida.' 'Como localizar a.txt a partir de outra pasta?'
 Step '4. Permissões' 'No Windows, NTFS usa ACLs: listas de controle de acesso. Linux usa permissões r/w/x e também pode usar ACLs. Não existe equivalência numérica direta com chmod.' 'Get-Acl documentos/a.txt; modelo Linux 600, 660, 770'
 Try-Read { Get-Acl documentos/a.txt | Format-List Owner,AccessToString }
 Write-Host 'MODELO LINUX: 600 = rw-------; 660 = rw-rw----; 770 = rwxrwx--- (diretório: x permite atravessar).'
 Obs 'A ACL real mostra identidade e direitos, possivelmente herdados. O modelo Linux é ilustrativo. Nenhuma ACL foi alterada.' 'Por que o princípio do menor privilégio importa?'
} finally { Pop-Location; Remove-Item -LiteralPath $lab -Recurse -Force }
Write-Host 'FIXAÇÃO: diferencie VM, partição, sistema de arquivos e caminho.'
