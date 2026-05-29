/*
 * EventSourcing Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Persist state as a sequence of events rather than current snapshot only.
 */
public class EventSourcing {
static class Account { double balance; void apply(java.util.List<String[]> events){
        for(String[] e: events){ double amt=Double.parseDouble(e[1]);
            if(e[0].equals("Deposited")) balance+=amt; else balance-=amt; }
        System.out.printf("[EventSourcing] balance=%.2f%n",balance); } }
    static void run(){
        java.util.List<String[]> log=java.util.Arrays.asList(new String[]{"Deposited","100"},new String[]{"Withdrawn","30"});
        for(String[] e: log) System.out.println("[Store] append "+e[0]);
        new Account().apply(log);
    }
    public static void main(String[] args) {
        System.out.println("=== EventSourcing Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
