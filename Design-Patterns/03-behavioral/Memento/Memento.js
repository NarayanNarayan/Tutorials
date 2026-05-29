/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
class OrderDraft {
  constructor() { this.note = ""; }
  save() { return { note: this.note }; }
  restore(snap) { this.note = snap.note; }
  setNote(note) { this.note = note; }
}
function main() { console.log("=== Memento Demo ==="); const draft = new OrderDraft(); draft.setNote("Packed"); const v1 = draft.save(); draft.setNote("Packed + gift wrap"); console.log("Current:", draft.note); draft.restore(v1); console.log("Restored:", draft.note); console.log("=== Done ==="); }
main();
