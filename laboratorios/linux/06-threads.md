# LAB06 — threads
Na raiz do repositório:
```bash
cd src/java
javac ExemploThreads.java Corrida.java
java ExemploThreads
java Corrida
cd ../c
gcc -Wall -pthread pthreads.c -o /tmp/ufbra-pthreads
/tmp/ufbra-pthreads
gcc -Wall -fopenmp openmp.c -o /tmp/ufbra-openmp
/tmp/ufbra-openmp
```
Soma esperada 5050. Contador sincronizado 200000. Corrida não sincronizada pode ou não produzir perda. No Windows, os comandos Java funcionam no PowerShell; use Linux para os exemplos C. Compare as saídas e explique o mecanismo.
