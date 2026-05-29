/*
 * Proactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Initiate async I/O and notify completion handlers when done.
 */
public class Proactor {
static class Proactor {
        static void asyncRead(java.util.function.Consumer<String> cb){
            System.out.println("[Proactor] async read started");
            cb.accept("payload");
        }
    }
    static void run(){
        Proactor.asyncRead(d->System.out.println("[Handler] read complete: "+d));
    }
    public static void main(String[] args) {
        System.out.println("=== Proactor Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
