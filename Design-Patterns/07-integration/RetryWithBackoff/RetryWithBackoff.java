/*
 * RetryWithBackoff Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Retry failed operations with increasing delays to avoid overwhelming systems.
 */
public class RetryWithBackoff {
static void run() {
        int attempts=0, max=4; double delay=0.05;
        while(attempts<max){
            attempts++;
            if(attempts<3){ System.out.println("[Retry] attempt "+attempts+" failed, wait"); }
            else { System.out.println("[Retry] success on attempt "+attempts); break; }
        }
    }
    public static void main(String[] args) {
        System.out.println("=== RetryWithBackoff Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
