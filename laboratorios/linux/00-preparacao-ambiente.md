# Preparação do ambiente Ubuntu
Abra o terminal da VM (Ctrl+Alt+T). Antes de instalar, verifique `df -h /` e o espaço do disco físico no hospedeiro. Em caso de falha de E/S, resolva-a antes de continuar.

```bash
sudo apt update
sudo apt install git htop btop tree sysstat stress-ng strace lsof build-essential python3 python3-venv python3-pip openjdk-25-jdk nodejs npm gdb curl wget unzip
```
Em Ubuntu 24.04, se o OpenJDK 25 não estiver disponível, use `sudo apt install openjdk-21-jdk`. O JDK contém o compilador `javac`; JRE sozinho não é suficiente. Oracle JDK é opcional. Instale VS Code pelo pacote oficial em https://code.visualstudio.com/download.

```bash
mkdir -p ~/Aulas/git
cd ~/Aulas/git
git clone https://github.com/jeffbm/sistemas-operacionais-ufbra.git
cd sistemas-operacionais-ufbra
bash scripts/verificar-ambiente.sh
code .
```
Se o repositório já estiver clonado, use `git status` e `git pull --ff-only origin main` na pasta existente, sem executar clone novamente. Não trabalhe como root; use sudo apenas para administração autorizada.

## Validar os primeiros programas (na raiz do repositório)
```bash
gcc -Wall src/c/ola.c -o /tmp/ola-so
/tmp/ola-so
python3 src/python/ola.py
javac -d /tmp src/java/Ola.java
java -cp /tmp Ola
```
Saída esperada: mensagem de ambiente funcionando (conforme cada programa). Registre versão do SO e resultados, sem informações privadas. Consulte o [manual ilustrado](../../doc/arquivos/Manual_VirtualBox.pdf).

## Persistência
Antes de encerrar: `history -a`, `sync`, `exit`; desligue pelo menu do Ubuntu. O Bash pode perder comandos ainda não gravados se houver corte abrupto. Não publique históricos completos, senhas ou tokens.
