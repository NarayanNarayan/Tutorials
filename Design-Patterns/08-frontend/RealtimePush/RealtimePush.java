/*
 * RealtimePush Pattern (08-frontend)
 * Theme: UI state and data flow
 * Server pushes updates to clients without polling.
 */
public class RealtimePush {
static class EventStream {
        static void push(java.util.Map<String,Object> e){
            System.out.println("[Stream] push "+e);
            System.out.println("[Client] SSE received "+e.get("type"));
        }
    }
    static void run(){
        java.util.Map<String,Object> e=new java.util.HashMap<>();
        e.put("type","price_update"); e.put("value",42.5);
        EventStream.push(e);
    }
    public static void main(String[] args) {
        System.out.println("=== RealtimePush Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
