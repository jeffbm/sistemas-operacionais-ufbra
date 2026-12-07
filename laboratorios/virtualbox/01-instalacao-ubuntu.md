# VirtualBox — instalação do Ubuntu Desktop
Ambiente da disciplina: Ubuntu Desktop 26.04.1 LTS (x86_64), VirtualBox atualizado. Ubuntu 24.04 LTS também pode ser usado se já instalado e funcional.

1. Baixe o VirtualBox em https://www.virtualbox.org/wiki/Downloads e a ISO do Ubuntu em https://ubuntu.com/download/desktop. Em Windows, compare o SHA-256 da ISO com o arquivo de somas publicado para a versão (PowerShell: `Get-FileHash caminho-da-iso -Algorithm SHA256`).
2. Verifique a virtualização no Gerenciador de Tarefas do Windows. Em computador institucional, peça autorização para alterações de firmware.
3. No VirtualBox, crie uma nova VM, selecione a ISO, Ubuntu 64-bit e instalação manual (ignorar instalação não assistida). Não use a imagem de uma arquitetura diferente.
4. Configure 2 vCPU, 4 GB de RAM, disco VDI dinâmico de 40–60 GB, rede NAT, vídeo VMSVGA com 128 MB, aceleração 3D inicialmente desligada e Tablet USB. Em host com 8 GB feche outros aplicativos; com 4 GB use o laboratório institucional.
5. Inicie pela ISO e siga o instalador. Antes de selecionar apagar disco, confirme que está dentro da VM e que o destino é o disco virtual recém-criado, não um disco físico. Crie seu próprio usuário e senha. Não use credenciais do professor.
6. Reinicie, remova a ISO se solicitado e entre com seu usuário. Abra o terminal com Ctrl+Alt+T. Execute `cat /etc/os-release` e `uname -r`.
7. Consulte o [manual ilustrado atualizado](../../doc/arquivos/Manual_VirtualBox.pdf) e o [roteiro de preparação Linux](../linux/00-preparacao-ambiente.md).
8. Encerre o terminal com `history -a` e `exit`; desligue pelo menu do Ubuntu. Não use o desligamento forçado do hipervisor salvo quando indispensável. Crie snapshot após validar a instalação; snapshot não é backup.

Não use modo ponte sem autorização, não desative as proteções do host e não desconecte disco externo enquanto a VM estiver em uso. Em erro de I/O, confira espaço e saúde do disco hospedeiro antes de retomar a VM.
