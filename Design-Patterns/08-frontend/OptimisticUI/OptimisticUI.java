/*
 * OptimisticUI Pattern (08-frontend)
 * Theme: UI state and data flow
 * Update UI immediately assuming success; rollback on failure.
 */
public class OptimisticUI {
static void run() {
        int likes=10, prev=likes; likes++; System.out.println("[UI] optimistic likes="+likes);
        likes=prev; System.out.println("[UI] rollback likes="+likes);
    }
    public static void main(String[] args) {
        System.out.println("=== OptimisticUI Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
