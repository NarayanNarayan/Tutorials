/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
sealed record Snapshot(string Note);
sealed class OrderDraft {
    public string Note { get; private set; } = "";
    public Snapshot Save() => new(Note);
    public void Restore(Snapshot snap) => Note = snap.Note;
    public void SetNote(string note) => Note = note;
}
Console.WriteLine("=== Memento Demo ===");
var draft = new OrderDraft(); draft.SetNote("Packed"); var v1 = draft.Save(); draft.SetNote("Packed + gift wrap");
Console.WriteLine($"Current: {draft.Note}");
draft.Restore(v1);
Console.WriteLine($"Restored: {draft.Note}");
Console.WriteLine("=== Done ===");
