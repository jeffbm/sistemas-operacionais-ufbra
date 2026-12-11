import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.locks.ReentrantLock;
import java.io.*;
public class DemoThreads {
 static final BufferedReader in=new BufferedReader(new InputStreamReader(System.in));
 static int counter; static final Object mutex=new Object();
 static void pause(String s)throws Exception{System.out.println("\n"+s+" — ENTER para continuar");in.readLine();}
 static void pair(Runnable a,Runnable b)throws InterruptedException{Thread x=new Thread(a,"A"),y=new Thread(b,"B");x.start();y.start();x.join();y.join();}
 static void barrier(CyclicBarrier b){try{b.await(3,TimeUnit.SECONDS);}catch(Exception e){throw new RuntimeException(e);}}
 static void nap(long ms){try{Thread.sleep(ms);}catch(InterruptedException e){Thread.currentThread().interrupt();}}
 public static void main(String[] args)throws Exception{
 System.setOut(new PrintStream(System.out, true, "UTF-8"));
 System.out.println("UFBRA | Aula 06 — Threads | CPUs logicas: "+Runtime.getRuntime().availableProcessors());
 System.out.println("\nCONCEITO: Thread é um fluxo de execução dentro de um processo. run() é uma chamada comum; start() cria um fluxo concorrente; join() aguarda seu término.");
 pause("1. start, run e join");
  Runnable r=()->{for(int i=1;i<=4;i++){System.out.println(Thread.currentThread().getName()+" etapa "+i);nap(30);}}; r.run();pair(r,r);System.out.println("join: ambas terminaram");
 System.out.println("COMO INTERPRETAR: Observe main, A e B. A ordem de A e B pode mudar; concorrência não garante execução simultânea.");
 System.out.println("\nCONCEITO: Duas pessoas leem o mesmo saldo antes de atualizar. A barreira força ambas as threads a ler zero antes de gravar.");
 pause("2. Corrida: duas leituras antes das escritas");
 counter=0;CyclicBarrier b=new CyclicBarrier(2);Runnable race=()->{int v=counter;barrier(b);counter=v+1;};pair(race,race);System.out.println("Esperado 2; observado "+counter);
 System.out.println("COMO INTERPRETAR: As duas gravam 1: uma atualização se perde. O resultado correto seria 2.");
 System.out.println("\nCONCEITO: Uma seção crítica acessa dados compartilhados. synchronized permite que somente uma thread por vez entre usando o mesmo monitor.");
 pause("3. Secao critica: synchronized");
 counter=0;Runnable safe=()->{for(int i=0;i<100000;i++)synchronized(mutex){counter++;}};pair(safe,safe);System.out.println("Esperado 200000; observado "+counter);
 System.out.println("COMO INTERPRETAR: Cada thread soma 100000; o total correto é 200000.");
 System.out.println("\nCONCEITO: Imagine duas vagas em um estacionamento. O semáforo limita a entrada de quatro tarefas a duas simultâneas.");
 pause("4. Semaforo: duas vagas, quatro tarefas");
 Semaphore sem=new Semaphore(2);AtomicInteger active=new AtomicInteger();Thread[] ts=new Thread[4];for(int i=0;i<4;i++){ts[i]=new Thread(()->{boolean held=false;try{sem.acquire();held=true;System.out.println(Thread.currentThread().getName()+" entrou; ativos="+active.incrementAndGet());nap(150);active.decrementAndGet();}catch(InterruptedException e){Thread.currentThread().interrupt();}finally{if(held)sem.release();}},"T"+(i+1));ts[i].start();}for(Thread t:ts)t.join();
 System.out.println("COMO INTERPRETAR: Ativos nunca deve ultrapassar 2. A ordem pode variar.");
 System.out.println("\nCONCEITO: O produtor coloca itens na fila; o consumidor retira. A fila tem duas vagas e faz a tarefa esperar se necessário.");
 pause("5. Pipeline: produtor e consumidor, fila limitada");
 BlockingQueue<Integer> q=new ArrayBlockingQueue<>(2);pair(()->{try{for(int i=1;i<=4;i++){q.put(i);System.out.println("Produzido "+i);}q.put(-1);}catch(InterruptedException e){Thread.currentThread().interrupt();}},()->{try{int v;while((v=q.take())!=-1)System.out.println("Consumido "+v);}catch(InterruptedException e){Thread.currentThread().interrupt();}});
 System.out.println("COMO INTERPRETAR: Itens 1 a 4 são consumidos em ordem. Mensagens de produção podem aparecer depois da mensagem de consumo por causa do escalonamento.");
 System.out.println("\nCONCEITO: A segura L1 e espera L2; B segura L2 e espera L1. O limite de tempo impede espera indefinida.");
 pause("6. Espera circular com timeout (sem travar)");
 ReentrantLock l1=new ReentrantLock(),l2=new ReentrantLock();CyclicBarrier bb=new CyclicBarrier(2);pair(()->attempt(l1,l2,bb),()->attempt(l2,l1,bb));System.out.println("Ordem global L1 -> L2 evita ciclo");pair(()->ordered(l1,l2),()->ordered(l1,l2));System.out.println("COMO INTERPRETAR: Adquirir os locks sempre na mesma ordem impede esse ciclo de espera.");System.out.println("Fim: todas as threads concluídas.");}
 static void attempt(ReentrantLock a,ReentrantLock b,CyclicBarrier gate){a.lock();try{barrier(gate);boolean ok=b.tryLock(300,TimeUnit.MILLISECONDS);try{System.out.println(Thread.currentThread().getName()+": segundo lock="+ok);}finally{if(ok)b.unlock();}}catch(InterruptedException e){Thread.currentThread().interrupt();}finally{a.unlock();}}
 static void ordered(ReentrantLock a,ReentrantLock b){a.lock();try{b.lock();try{System.out.println(Thread.currentThread().getName()+" obteve ambos");}finally{b.unlock();}}finally{a.unlock();}}
}
