# LAB07 — Memória e desempenho (Ubuntu)
Objetivo: relacionar memória disponível, swap e atividade do sistema.

```bash
free -h
vmstat 1 5
top
```
Saia de `top` com `q`. Observe `available` e swap; em `vmstat`, observe `si` (swap in) e `so` (swap out). Ignore a primeira linha de `vmstat` ao comparar amostras instantâneas, pois ela resume o período desde a inicialização. Abra um aplicativo leve e compare novamente. Não provoque exaustão de RAM.

Registre duas medições e interprete os dados. Resolva também a sequência FIFO/LRU do EX07 em papel. TLB miss e page fault são eventos distintos.
