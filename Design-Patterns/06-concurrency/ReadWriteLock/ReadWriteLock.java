/*
 * ReadWriteLock Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Allow multiple concurrent readers or one exclusive writer.
 */
public class ReadWriteLock {
static void run() throws Exception {
        final int[] data={0}; Object lock=new Object();
        Runnable reader=()->{ synchronized(lock){ System.out.println("[Reader] value="+data[0]); } };
        Runnable writer=()->{ synchronized(lock){ data[0]=42; System.out.println("[Writer] set 42"); } };
        new Thread(reader).start(); new Thread(reader).start(); new Thread(writer).start();
        Thread.sleep(50);
    }
    public static void main(String[] args) {
        System.out.println("=== ReadWriteLock Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
