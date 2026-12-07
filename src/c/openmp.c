#include <stdio.h>
int main(void){int soma=0;
#pragma omp parallel for reduction(+:soma)
 for(int i=1;i<=100;i++)soma+=i;
 printf("Soma: %d\n",soma);return soma!=5050;
}
