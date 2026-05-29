/*
 * ContainerPresentational Pattern (08-frontend)
 * Theme: UI state and data flow
 * Split components into smart (data/logic) and dumb (render-only) parts.
 */
class UserList {
  constructor(props) { this.users = props.users; }
  render() { console.log(`[Presentational] users=${this.users}`); }
}
class UserListContainer {
  load() { console.log("[Container] fetched users"); return new UserList({ users: ["Ada", "Lin"] }); }
}
function run(): void { new UserListContainer().load().render(); }
function main() {
  console.log("=== ContainerPresentational Demo ===");
  run();
  console.log("=== Done ===");
}
main();
