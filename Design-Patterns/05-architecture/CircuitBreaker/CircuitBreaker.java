/*
 * CircuitBreaker Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Prevent cascading failures by stopping calls to failing dependencies.
 */
public class CircuitBreaker {
static class CircuitBreaker {
        int failures=0, threshold=2; String state="CLOSED";
        String call(java.util.function.Supplier<String> fn){
            if(state.equals("OPEN")){ System.out.println("[CircuitBreaker] OPEN"); return "fallback"; }
            try{ String r=fn.get(); failures=0; System.out.println("[CircuitBreaker] success"); return r; }
            catch(Exception e){ failures++; if(failures>=threshold){ state="OPEN"; System.out.println("[CircuitBreaker] OPEN"); }
                throw e; }
        }
    }
    static void run(){
        CircuitBreaker cb=new CircuitBreaker();
        for(int i=0;i<3;i++) try{ cb.call(()->{ throw new RuntimeException("down"); }); } catch(Exception e){}
        cb.call(()->"fallback");
    }
    public static void main(String[] args) {
        System.out.println("=== CircuitBreaker Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
