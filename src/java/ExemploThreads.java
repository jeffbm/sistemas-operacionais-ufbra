public class ExemploThreads {
 public static void main(String[] args) throws InterruptedException {
  Thread a=new Thread(()->{for(int i=1;i<=5;i++) System.out.println("A: "+i);});
  Thread b=new Thread(()->{for(int i=1;i<=5;i++) System.out.println("B: "+i);});
  a.start(); b.start(); a.join(); b.join(); System.out.println("Fim");
 }
}
