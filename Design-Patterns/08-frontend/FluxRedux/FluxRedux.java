/*
 * FluxRedux Pattern (08-frontend)
 * Theme: UI state and data flow
 * Unidirectional data flow: actions → reducer → new state → view.
 */
public class FluxRedux {
static class Store { int count=0;
        void dispatch(String a){ if(a.equals("INC")) count++; System.out.println("[Store] "+a+" -> count="+count); } }
    static void run(){ Store s=new Store(); s.dispatch("INC"); s.dispatch("INC"); }
    public static void main(String[] args) {
        System.out.println("=== FluxRedux Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
