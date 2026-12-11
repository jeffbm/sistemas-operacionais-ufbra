#include <pthread.h>
#include <stdio.h>
static int total=0;
static pthread_mutex_t lock=PTHREAD_MUTEX_INITIALIZER;
void *work(void *unused){(void)unused;for(int i=0;i<100000;i++){pthread_mutex_lock(&lock);total++;pthread_mutex_unlock(&lock);}return NULL;}
int main(void){pthread_t a,b;if(pthread_create(&a,NULL,work,NULL))return 1;if(pthread_create(&b,NULL,work,NULL)){pthread_join(a,NULL);return 1;}pthread_join(a,NULL);pthread_join(b,NULL);printf("Pthreads + mutex: esperado 200000, obtido %d\n",total);pthread_mutex_destroy(&lock);return total!=200000;}
