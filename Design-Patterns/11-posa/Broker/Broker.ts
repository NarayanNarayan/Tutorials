/*
 * Broker Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Decouple clients and servers by routing requests through an intermediary.
 */
class Broker {
  constructor() { this.services = {}; }
  register(name, svc) { this.services[name] = svc; }
  call(name, arg) { console.log(`[Broker] route -> ${name}`); return this.services[name].handle(arg); }
}
class EchoService { handle(msg) { return `echo:${msg}`; } }
function run(): void {
  const b = new Broker();
  b.register("echo", new EchoService());
  console.log(`[Client] ${b.call("echo", "hi")}`);
}
function main() {
  console.log("=== Broker Demo ===");
  run();
  console.log("=== Done ===");
}
main();
