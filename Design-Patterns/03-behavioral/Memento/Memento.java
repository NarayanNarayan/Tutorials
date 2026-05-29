/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
class OrderDraft {
    private String note = "";
    static class Snapshot { final String note; Snapshot(String n){ note=n; } }
    Snapshot save(){ return new Snapshot(note); }
    void restore(Snapshot s){ note = s.note; }
    void setNote(String n){ note = n; }
    String note(){ return note; }
}
public class Memento { public static void main(String[] args){ System.out.println("=== Memento Demo ==="); OrderDraft draft = new OrderDraft(); draft.setNote("Packed"); OrderDraft.Snapshot v1 = draft.save(); draft.setNote("Packed + gift wrap"); System.out.println("Current: " + draft.note()); draft.restore(v1); System.out.println("Restored: " + draft.note()); System.out.println("=== Done ==="); } }
