public class Corrida {
 static int contador;
 static synchronized void seguro(){contador++;}
 static void teste(boolean sync) throws InterruptedException {
  contador=0;
  Runnable r=()->{for(int i=0;i<100000;i++){if(sync) seguro(); else contador++;}};
  Thread a=new Thread(r), b=new Thread(r); a.start();b.start();a.join();b.join();
  System.out.println((sync?"Sincronizado":"Sem proteção")+": "+contador+" / 200000");
 }
 public static void main(String[] args) throws InterruptedException {teste(false);teste(true);if(contador!=200000)throw new AssertionError();}
}
