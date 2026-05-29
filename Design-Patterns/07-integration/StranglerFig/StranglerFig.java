/*
 * StranglerFig Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Incrementally replace legacy system by routing traffic to new implementation.
 */
public class StranglerFig {
static void run() {
        int newPct=30;
        for(int i=0;i<2;i++){
            boolean useNew=(i==0);
            System.out.println("[Strangler] /checkout -> "+(useNew?"NEW":"LEGACY"));
        }
    }
    public static void main(String[] args) {
        System.out.println("=== StranglerFig Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
