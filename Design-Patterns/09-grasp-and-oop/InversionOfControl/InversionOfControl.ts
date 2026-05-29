/*
 * InversionOfControl Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Framework controls flow and calls application code via hooks/callbacks.
 */
class Framework {
  constructor() { this.plugins = []; }
  register(p) { this.plugins.push(p); }
  run() { console.log("[IoC] framework starting"); this.plugins.forEach(p => p.onStart()); }
}
class AuditPlugin { onStart() { console.log("[Plugin] audit hook"); } }
function run(): void { const fw = new Framework(); fw.register(new AuditPlugin()); fw.run(); }
function main() {
  console.log("=== InversionOfControl Demo ===");
  run();
  console.log("=== Done ===");
}
main();
