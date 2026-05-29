/*
 * Bulkhead Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate resources so failure in one pool does not exhaust all resources.
 */
public class Bulkhead {
static class Pool { String name; int limit, inUse;
        Pool(String n,int l){name=n;limit=l;}
        boolean acquire(){ if(inUse>=limit){ System.out.println("[Bulkhead] "+name+" full"); return false; }
            inUse++; System.out.println("[Bulkhead] "+name+" acquired"); return true; }
        void release(){ inUse--; } }
    static void run(){
        Pool critical=new Pool("critical",2), bulk=new Pool("bulk",1);
        critical.acquire(); critical.acquire(); critical.acquire();
        bulk.acquire();
    }
    public static void main(String[] args) {
        System.out.println("=== Bulkhead Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
