/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
type Snapshot = { note: string };
class OrderDraft {
  private note = "";
  save(): Snapshot { return { note: this.note }; }
  restore(s: Snapshot): void { this.note = s.note; }
  setNote(note: string): void { this.note = note; }
  getNote(): string { return this.note; }
}
function main(): void { console.log("=== Memento Demo ==="); const draft = new OrderDraft(); draft.setNote("Packed"); const v1 = draft.save(); draft.setNote("Packed + gift wrap"); console.log("Current:", draft.getNote()); draft.restore(v1); console.log("Restored:", draft.getNote()); console.log("=== Done ==="); }
main();
