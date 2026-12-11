#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
command -v java >/dev/null && command -v javac >/dev/null || { echo 'Instale previamente default-jdk.'; exit 1; }
echo "COMANDO: java DemoThreads.java — executa o exemplo Java de threads."
java -Dfile.encoding=UTF-8 DemoThreads.java
printf '\nComplemento opcional C (Pthreads/OpenMP)? [s/N] '; read -r answer || answer=n
if [[ "$answer" == s || "$answer" == S ]]; then
  command -v gcc >/dev/null || { echo 'GCC não disponível.'; exit 0; }
  lab=$(mktemp -d); trap 'rm -rf -- "$lab"' EXIT
  echo "Pthreads: biblioteca de threads em C; mutex protege o contador. Esperado: 200000."
  gcc -Wall -Wextra -pthread demo_pthreads.c -o "$lab/pthreads" && "$lab/pthreads"
  echo "OpenMP: distribui iterações de um laço; reduction soma resultados parciais. Esperado: 5000050000."
  gcc -Wall -Wextra -fopenmp demo_openmp.c -o "$lab/openmp" && "$lab/openmp"
fi
