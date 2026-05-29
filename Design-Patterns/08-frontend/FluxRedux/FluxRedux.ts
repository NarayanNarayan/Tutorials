/*
 * FluxRedux Pattern (08-frontend)
 * Theme: UI state and data flow
 * Unidirectional data flow: actions → reducer → new state → view.
 */
class Store {
  constructor() { this.state = { count: 0 }; }
  dispatch(action) {
    if (action === "INC") this.state.count++;
    console.log(`[Store] ${action} -> count=${this.state.count}`);
  }
}
function run(): void { const s = new Store(); s.dispatch("INC"); s.dispatch("INC"); }
function main() {
  console.log("=== FluxRedux Demo ===");
  run();
  console.log("=== Done ===");
}
main();
