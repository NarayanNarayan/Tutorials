/*
 * MVVM Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View binds to ViewModel properties; ViewModel exposes Model state for UI.
 */
class MockView { bind(p, v) { console.log(`[View] bind ${p}=${v}`); } }
class LoginViewModel {
  constructor() { this.username = ""; this.isValid = false; }
  setUsername(v) { this.username = v; this.isValid = v.length >= 3; }
}
function run(): void {
  const vm = new LoginViewModel(); const view = new MockView();
  vm.setUsername("ada"); view.bind("username", vm.username); view.bind("isValid", vm.isValid);
}
function main() {
  console.log("=== MVVM Demo ===");
  run();
  console.log("=== Done ===");
}
main();
