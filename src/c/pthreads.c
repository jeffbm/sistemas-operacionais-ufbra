#include <pthread.h>
#include <stdio.h>
struct tarefa {int a,b,soma;};
void *somar(void *p){struct tarefa *t=p; for(int i=t->a;i<=t->b;i++)t->soma+=i;return NULL;}
int main(void){pthread_t a,b;struct tarefa x={1,50,0},y={51,100,0};if(pthread_create(&a,NULL,somar,&x))return 1;if(pthread_create(&b,NULL,somar,&y)){pthread_join(a,NULL);return 1;}pthread_join(a,NULL);pthread_join(b,NULL);printf("Soma: %d\n",x.soma+y.soma);return x.soma+y.soma!=5050;}
