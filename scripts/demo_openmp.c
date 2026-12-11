#include <stdio.h>
#include <omp.h>
int main(void){long long sum=0;int n=100000;
#pragma omp parallel for reduction(+:sum) num_threads(2)
for(int i=1;i<=n;i++)sum+=i;
printf("OpenMP reduction: esperado 5000050000, obtido %lld\n",sum);return sum!=5000050000LL;}
