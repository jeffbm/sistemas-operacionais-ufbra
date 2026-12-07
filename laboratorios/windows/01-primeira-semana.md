# Laboratório 1
winver; Get-Process; Get-Location. Abra Gerenciador de Tarefas.
# Laboratório 2
Get-CimInstance Win32_Processor
Get-CimInstance Win32_OperatingSystem
Get-Volume
Compare CPU/RAM antes e depois de abrir um aplicativo leve.
# Laboratório 3
New-Item -ItemType Directory -Force "$HOME\lab-so\comercial"
Set-Location "$HOME\lab-so\comercial"
Set-Content registro.txt "teste"
Copy-Item registro.txt copia.txt
Get-ChildItem
Get-Acl registro.txt
Não altere ACLs de arquivos do sistema.
