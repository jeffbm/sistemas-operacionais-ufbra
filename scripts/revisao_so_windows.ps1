# UFBRA — revisão das oito aulas. Windows PowerShell 5.1.
# Cada função corresponde a uma aula. Use -Auto para eliminar pausas.
param([switch]$Auto)
$ErrorActionPreference='Stop'
$lab=Join-Path ([IO.Path]::GetTempPath()) ('ufbra-revisao-'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $lab | Out-Null
function Say([string]$Message) { Write-Host $Message }
function Pause-Class { if (-not $Auto) { [void](Read-Host 'ENTER para continuar') } }
function Run([string]$Label,[scriptblock]$Action) { Say "COMANDO: $Label"; try { & $Action | Out-Host } catch { Say ('Consulta indisponível: '+$_.Exception.Message) } }

# Aula 01: conceito, evidência e fixação.
function Aula1 {
 Say '================================================================='
 Say 'AULA 01 — Fundamentos — quem manda nessa bagunça?'
 Say 'CONCEITO: O SO é o gerente; o kernel é seu núcleo. A aplicação pede serviços por chamadas de sistema. O driver comunica-se com o dispositivo. O shell interpreta comandos e a GUI oferece janelas. Modo usuário limita privilégios; modo kernel permite operações protegidas. Lote agrupa trabalhos; multiprogramação alterna tarefas; multicore permite paralelismo. Tempo real exige previsibilidade de prazos.'
 Pause-Class
 Run 'Get-CimInstance Win32_OperatingSystem' { Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber | Format-List }
Run 'Get-Location' { Get-Location }
Say 'Observe: versão do Windows e diretório atual são informações diferentes.' 
 Say 'PERGUNTA: Terminal, Bash e kernel são a mesma coisa?'
 Pause-Class
 Say 'RESPOSTA: Não. Terminal é a interface de entrada/saída; Bash é um shell; kernel gerencia recursos.'
 Pause-Class
}

# Aula 02: conceito, evidência e fixação.
function Aula2 {
 Say '================================================================='
 Say 'AULA 02 — Arquitetura — o cozinheiro, a bancada e o armário'
 Say 'CONCEITO: CPU executa instruções; registradores e cache aceleram acessos; RAM guarda dados ativos; SSD guarda dados persistentes. DMA transfere dados entre dispositivo e RAM após configuração pela CPU. Uma interrupção pode avisar a conclusão; exceção está ligada à instrução. Linux: núcleo monolítico modular; microkernel: serviços fora do núcleo; Windows NT: arquitetura híbrida.'
 Pause-Class
 Run 'Get-CimInstance Win32_Processor' { Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors | Format-List }
Run 'Get-CimInstance Win32_OperatingSystem' { Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory | Format-List }
Say 'Os valores de memória CIM estão em KiB; CPU lógica não equivale necessariamente a núcleo físico.' 
 Say 'PERGUNTA: CPU ocupada significa computador defeituoso?'
 Pause-Class
 Say 'RESPOSTA: Não. Observe duração da carga, resposta da aplicação e outros recursos.'
 Pause-Class
}

# Aula 03: conceito, evidência e fixação.
function Aula3 {
 Say '================================================================='
 Say 'AULA 03 — Virtualização e arquivos — um PC dentro do PC'
 Say 'CONCEITO: Hipervisor tipo 1 opera sobre hardware; tipo 2 usa um SO hospedeiro, como VirtualBox. O convidado vê recursos virtuais. NAT facilita acesso de saída e reduz exposição direta. FAT32 limita arquivo a menos de 4 GiB; exFAT serve a mídias removíveis; NTFS usa ACL; ext4 usa permissões POSIX e journaling. Caminho absoluto parte da raiz; relativo parte da pasta atual.'
 Pause-Class
 Run 'Get-CimInstance Win32_LogicalDisk' { Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,FileSystem,Size,FreeSpace | Format-Table }
$dir=Join-Path $lab 'pasta'; New-Item -ItemType Directory -Path $dir -Force | Out-Null
$f=Join-Path $dir 'nota.txt'; Set-Content -LiteralPath $f -Value 'Registro fictício'
Run 'Copy-Item nota.txt copia.txt' { Copy-Item -LiteralPath $f -Destination (Join-Path $dir 'copia.txt') }
Run 'Get-ChildItem' { Get-ChildItem -LiteralPath $dir | Select-Object Name,Length | Format-Table }
Run 'Get-Acl (consulta)' { Get-Acl -LiteralPath $f | Select-Object Owner,AccessToString | Format-List }
Say 'ACL lista direitos no Windows. Exemplo Linux: chmod 750 = rwxr-x---. Não modificamos ACLs.' 
 Say 'PERGUNTA: Uma pasta 750 permite que o grupo crie arquivos?'
 Pause-Class
 Say 'RESPOSTA: Não. 7=rwx, 5=r-x, 0=---. Em diretório, x permite travessia; criar arquivos requer w e x. ACL do Windows não equivale diretamente ao chmod.'
 Pause-Class
}

# Aula 04: conceito, evidência e fixação.
function Aula4 {
 Say '================================================================='
 Say 'AULA 04 — Processos — esperando não é estar morto'
 Say 'CONCEITO: Programa é código armazenado; processo é uma instância em execução. PID identifica; PPID indica o pai no Linux. PCB representa informações de controle, contexto e recursos. Estados: novo, pronto, executando, bloqueado e terminado. Troca de contexto salva/restaura estado e custa tempo. Concorrência é progresso intercalado; paralelismo é execução simultânea.'
 Pause-Class
 $child=Start-Process -FilePath "$PSHOME\powershell.exe" -ArgumentList '-NoProfile -Command "Start-Sleep -Seconds 15"' -WindowStyle Hidden -PassThru
try {
 Run 'Get-Process -Id PID' { Get-Process -Id $child.Id | Select-Object Id,ProcessName,CPU | Format-Table }
 Run 'Threads do processo de teste' { (Get-Process -Id $child.Id).Threads | Select-Object -First 5 Id,ThreadState | Format-Table }
 Say 'Windows escalona threads; o estado exibido é uma amostra, não todo o histórico.'
} finally { if (-not $child.HasExited) { $child.Kill(); $child.WaitForExit() }; $child.Dispose() }
 Say 'PERGUNTA: Terminou a leitura do disco. Para onde vai o processo bloqueado?'
 Pause-Class
 Say 'RESPOSTA: Para pronto; receber CPU depende do escalonador. Suspensão manual não é o mesmo que espera por E/S.'
 Pause-Class
}

# Aula 05: conceito, evidência e fixação.
function Aula5 {
 Say '================================================================='
 Say 'AULA 05 — Escalonamento — a fila do café'
 Say 'CONCEITO: Escalonador escolhe; dispatcher realiza a troca. FCFS: chegada; SJF: menor duração entre prontos; SRTF: menor restante, preemptivo; RR: fatias de tempo; prioridade: preferência (pode causar espera indefinida; aging ajuda). Retorno=conclusão-chegada; espera=retorno-duração; resposta=primeiro início-chegada. Modelo: uma CPU, sem E/S ou custo de troca.'
 Pause-Class
 Say 'SIMULAÇÃO: os números abaixo representam unidades de tempo, não segundos reais.'
Say 'RR com quantum 3: A 0-3 | B 3-5 | C 5-8 | A 8-11 | C 11-12.'
Say 'A: conclusão 11, espera 5, resposta 0; B: 5, 3, 3; C: 12, 8, 5.'
Say 'Espera média = 16/3 = 5,33. Quantum muito pequeno aumenta trocas reais.'
Say 'SRTF: X chega em 0 e dura 7; Y chega em 3 e dura 2. X 0-3 | Y 3-5 | X 5-9.' 
 Say 'PERGUNTA: A=6, B=2, C=4, chegada zero. Qual fila reduz a espera média?'
 Pause-Class
 Say 'RESPOSTA: FCFS: A 0-6, B 6-8, C 8-12; espera (0+6+8)/3=4,67. SJF: B 0-2, C 2-6, A 6-12; espera (0+2+6)/3=2,67. Menor média não garante justiça.'
 Pause-Class
}

# Aula 06: conceito, evidência e fixação.
function Aula6 {
 Say '================================================================='
 Say 'AULA 06 — Threads — dois funcionários, uma planilha'
 Say 'CONCEITO: Threads compartilham memória do processo, mas têm pilha e contexto próprios. start inicia execução concorrente; join aguarda término. contador++ envolve ler, somar, gravar. Mutex protege seção crítica; semáforo limita acessos simultâneos. Deadlock envolve espera circular; impor ordem de aquisição ajuda a prevenir. Pthreads e OpenMP são recursos para programação concorrente/paralela.'
 Pause-Class
 Say 'SIMULAÇÃO de interleaving (não é um teste de threads reais):'
$contador=0; $a=$contador; $b=$contador; $contador=$a+1; Say "A grava $contador"; $contador=$b+1; Say "B grava $contador (deveria ser 2)"
$contador=0; $contador++; $contador++; Say "Modelo de seção crítica serializada: resultado $contador."
Say 'Em Java, synchronized pode proteger a operação; em C, mutex. Semáforo de 4 vagas permite até 4 acessos.' 
 Say 'PERGUNTA: Duas threads leem 0 e gravam 1. Por que não resulta em 2?'
 Pause-Class
 Say 'RESPOSTA: Uma atualização foi perdida. Proteger leitura, cálculo e escrita juntos evita essa corrida.'
 Pause-Class
}

# Aula 07: conceito, evidência e fixação.
function Aula7 {
 Say '================================================================='
 Say 'AULA 07 — Memória — a bancada tem endereço'
 Say 'CONCEITO: Cada processo tem espaço virtual. Página virtual mapeia quadro físico. MMU traduz; TLB guarda traduções recentes. TLB miss pode ser resolvido pela tabela; page fault exige tratamento e nem sempre envolve disco. Swap auxilia, mas não é RAM. Thrashing é movimentação excessiva de páginas. FIFO retira a mais antiga na fila; LRU a menos recentemente usada.'
 Pause-Class
 Run 'Get-CimInstance Win32_OperatingSystem' { Get-CimInstance Win32_OperatingSystem | Select-Object TotalVisibleMemorySize,FreePhysicalMemory | Format-List }
Say 'CIM informa KiB. No Gerenciador de Tarefas, Desempenho > Memória, observe disponível e comprometida; não são medidas idênticas.'
Say 'SIMULAÇÃO: referências 2 4 6 2 8 6 4; 3 quadros vazios.'
Say 'FIFO: F F F A F A A (4 falhas); LRU: F F F A F A F (5 falhas). F=falha, A=acerto.' 
 Say 'PERGUNTA: Página de 4096 bytes; endereço virtual 4200; página 1 no quadro 3. Qual endereço físico?'
 Pause-Class
 Say 'RESPOSTA: Página=4200 div 4096=1; deslocamento=104; físico=3*4096+104=12392. Se página válida não residente, ocorre page fault.'
 Pause-Class
}

# Aula 08: conceito, evidência e fixação.
function Aula8 {
 Say '================================================================='
 Say 'AULA 08 — Diagnóstico — reiniciar e rezar?'
 Say 'CONCEITO: Primeiro sintoma e horário, depois evidências, hipótese, teste reversível e verificação. CPU, RAM, espaço em disco, atividade de E/S e rede são medidas diferentes. Serviço é função gerenciada; processo é instância em execução. Logs registram eventos. Menor privilégio, atualizações, backup e hash ajudam na segurança. Hash igual indica conteúdo igual com altíssima confiança, não garante origem autêntica.'
 Pause-Class
 Run 'Get-Process (CPU acumulada em segundos)' { Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Id,ProcessName,CPU | Format-Table }
Run 'Get-Service' { Get-Service | Select-Object -First 8 Name,Status | Format-Table }
Run 'Get-CimInstance Win32_LogicalDisk' { Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,FreeSpace,Size | Format-Table }
Say 'CPU acumulada não é porcentagem instantânea; consulte o Gerenciador de Tarefas para atividade atual.'
$a=Join-Path $lab 'original.txt'; $b=Join-Path $lab 'backup.txt'; Set-Content -LiteralPath $a -Value 'Dado fictício'; Copy-Item -LiteralPath $a -Destination $b
Run 'Get-FileHash (SHA256) original e cópia' { Get-FileHash -LiteralPath @($a,$b) | Format-List Hash,Path }
Add-Content -LiteralPath $b -Value 'Alteração'
Run 'Get-FileHash após alteração' { Get-FileHash -LiteralPath @($a,$b) | Format-List Hash,Path }
Copy-Item -LiteralPath $a -Destination $b -Force
Run 'Get-FileHash após restauração' { Get-FileHash -LiteralPath @($a,$b) | Format-List Hash,Path }
Say 'Hashes iguais após restaurar. Não alteramos serviços nem arquivos pessoais.' 
 Say 'PERGUNTA: CPU 92%, RAM disponível 5 GiB, disco ativo 20%, lentidão numa chamada. O que investigar?'
 Pause-Class
 Say 'RESPOSTA: Identificar atividade de CPU por processo durante o sintoma e verificar rede; não concluir causa só por uma amostra. Disco ativo não é espaço ocupado.'
 Pause-Class
}

function All-Classes { foreach ($i in 1..8) { & "Aula$i" } }
try {
 if ($Auto) { All-Classes } else {
  while ($true) {
   Say 'UFBRA | REVISÃO FINAL | 16/12/2026'
   Say '1 Fundamentos | 2 Arquitetura | 3 Arquivos e VM | 4 Processos'
   Say '5 Escalonamento | 6 Threads | 7 Memória | 8 Diagnóstico'
   Say 'T Todas as aulas | 0 Sair'
   $op=Read-Host 'Escolha'
   if ($op -eq '0') { break }
   if ($op -match '^[1-8]$') { & "Aula$op" } elseif ($op -eq 'T') { All-Classes } else { Say 'Escolha inválida.' }
  }
 }
 Say 'Fim. Explique com suas palavras, mostre cálculos e justifique.'
} finally { Remove-Item -LiteralPath $lab -Recurse -Force -ErrorAction SilentlyContinue }
