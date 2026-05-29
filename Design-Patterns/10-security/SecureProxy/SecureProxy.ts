/*
 * SecureProxy Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Control access to sensitive operations through an authorization-checking proxy.
 */
class Document { read() { return "secret-content"; } }
class SecureProxy {
  constructor(doc, token) { this.doc = doc; this.token = token; }
  read() {
    if (this.token !== "valid") { console.log("[SecureProxy] denied"); return ""; }
    console.log("[SecureProxy] authorized"); return this.doc.read();
  }
}
function run(): void {
  const doc = new Document();
  console.log(new SecureProxy(doc, "bad").read());
  console.log(new SecureProxy(doc, "valid").read());
}
function main() {
  console.log("=== SecureProxy Demo ===");
  run();
  console.log("=== Done ===");
}
main();
