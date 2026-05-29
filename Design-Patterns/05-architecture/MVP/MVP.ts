/*
 * MVP Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View is passive; Presenter handles all UI logic and updates the View.
 */
class PassiveView { show(m) { console.log(`[View] ${m}`); } }
class LoginPresenter {
  constructor(view) { this.view = view; }
  login(u, p) { this.view.show(u === "ada" && p === "secret" ? "OK" : "Invalid"); }
}
function run(): void { new LoginPresenter(new PassiveView()).login("ada", "secret"); }
function main() {
  console.log("=== MVP Demo ===");
  run();
  console.log("=== Done ===");
}
main();
