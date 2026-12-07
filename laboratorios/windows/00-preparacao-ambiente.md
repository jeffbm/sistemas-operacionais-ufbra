# Antes de começar
Windows 11 recomendado (Windows 10 apenas se ainda mantido/atualizado pela instituição). Verifique em Gerenciador de Tarefas > Desempenho > CPU se a virtualização está habilitada. Use x64 para a ISO Ubuntu amd64. ARM exige imagem/hipervisor compatíveis. Tenha preferencialmente 8 GB de RAM e 40–60 GB livres. Se a máquina tiver 4 GB, use laboratório institucional; não force a VM. Não desative proteções do Windows para instalar.
# Instalação no Windows
Baixe Git: https://git-scm.com/download/win (instalador x64; manter Git no PATH).
VS Code: https://code.visualstudio.com/download (User Installer x64; marcar Add to PATH).
Java JDK 25 LTS: https://www.oracle.com/java/technologies/downloads/ (Windows x64 installer; alternativa OpenJDK LTS). Verifique java e javac; configure JAVA_HOME para a pasta real do JDK e acrescente %JAVA_HOME%\bin ao PATH se necessário.
Python: https://www.python.org/downloads/windows/ (instalar versão estável; verificar py ou python).
Node.js LTS: https://nodejs.org/en/download (Windows x64 MSI; manter npm e PATH).
7-Zip: https://www.7-zip.org/ (x64).
VirtualBox: https://www.virtualbox.org/wiki/Downloads (Windows hosts; aceitar drivers oficiais; reiniciar se solicitado).
Feche e reabra PowerShell após instalações. Java, Python e Node são necessários gradualmente; Git, VS Code e VirtualBox são prioridade inicial.
# Instalar Ubuntu no VirtualBox
Consulte [o roteiro atualizado](../virtualbox/01-instalacao-ubuntu.md) e o [manual ilustrado](../../doc/arquivos/Manual_VirtualBox.pdf).
# Validar no PowerShell
 git --version
 code --version
 java -version
 javac -version
 py --version
 node -v
 npm.cmd -v
Se npm.ps1 for bloqueado, use npm.cmd; não altere a política de execução global. Se comando não encontrado, reabra o terminal e confira PATH.
# Clonar o material
 mkdir $HOME\Aulas
 cd $HOME\Aulas
 git clone https://github.com/jeffbm/sistemas-operacionais-ufbra.git
 cd sistemas-operacionais-ufbra
 code .
Se a pasta já existir, entre nela e use git pull --ff-only origin main. Repositório público dispensa login para leitura. Não enviar arquivos de respostas, senhas ou dados pessoais.
# Preparar o Ubuntu
Consulte [Preparação Linux](../linux/00-preparacao-ambiente.md).
C/C++ será executado no Ubuntu; não é necessário instalar GCC no Windows. Na raiz do repositório, valide Java com `javac src/java/Ola.java` e `java -cp src/java Ola`, e Python com `py src/python/ola.py`. Se usar PowerShell e o npm.ps1 estiver bloqueado, utilize npm.cmd. Não altere a política global.
# Problemas comuns
Confira a virtualização, RAM, espaço no disco físico e NAT. Não desative antivírus, firewall ou proteções do Windows. Desligue o Ubuntu pelo menu do convidado. Registre evidências sem dados privados.
