# Aula 6
## Objetivos
- Diferenciar processo e thread
- Explicar concorrência, paralelismo e sincronização
- Executar exemplos em Java, Pthreads e OpenMP
## Processos versus threads
- Processos possuem espaços de endereçamento próprios
- Threads do mesmo processo compartilham código, dados e heap
- Cada thread possui pilha e contexto próprios
## Concorrência e paralelismo
- Concorrência: progresso intercalado ou sobreposto
- Paralelismo: execução simultânea em núcleos distintos
- Mais threads não garantem ganho de desempenho
## Modelo clássico e mapeamentos
- Threads de usuário e de kernel
- Mapeamentos muitos-para-um, um-para-um, muitos-para-muitos
- O mapeamento depende da implementação
## Ciclo de execução Java
- Thread.start inicia uma nova thread
- run é o corpo de execução; chamada direta não cria thread
- join aguarda conclusão
## Pipeline de tarefas
- Leitura, processamento e gravação podem se sobrepor
- Filas sincronizadas coordenam o fluxo de dados
- Ganho depende do gargalo e das dependências
## Condição de corrida
- Resultado depende da ordem de acessos concorrentes
- contador++ envolve leitura, cálculo e escrita
- Atualizações podem ser perdidas
## Seção crítica e mutex
- Seção crítica acessa estado compartilhado
- Exclusão mútua impede acessos incompatíveis simultâneos
- synchronized em Java protege com o mesmo monitor
## Semáforos
- Contador de permissões controla acesso a recursos
- Acquire espera disponibilidade; release devolve permissão
- Semáforo binário pode coordenar exclusão; não equivale sempre a mutex
## Deadlock
- Exclusão mútua, posse e espera, não preempção e espera circular
- Duas tarefas podem aguardar recursos uma da outra
- Ordem consistente de aquisição ajuda a prevenir
## Java: experimento
- javac ExemploThreads.java Corrida.java
- java ExemploThreads; java Corrida
- Compare contador esperado e observado
## Pthreads
- API POSIX para criação e sincronização de threads
- pthread_create e pthread_join
- gcc -pthread pthreads.c -o pthreads
## OpenMP
- Diretivas de compilação para paralelizar regiões
- parallel for e reduction somam resultados parciais
- gcc -fopenmp openmp.c -o openmp
## Desempenho e limites
- Criação e sincronização têm custo
- Partes sequenciais limitam ganho
- Compartilhamento e contenção podem reduzir desempenho
## Fixação e EX06
- Execute programas e registre evidências
- Explique por que a ordem pode variar
- Compare corrida e sincronização; entrega 13/12
