/*
 * SecretsVault Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Centralize secret storage, access control, rotation, and audit.
 */
class FileVault {
  constructor() { this.secrets = { DB_PASSWORD: "local-dev-secret" }; }
  get(key) { console.log(`[Vault] read ${key}`); return this.secrets[key] || ""; }
}
function run(): void {
  const vault = new FileVault();
  const pwd = vault.get("DB_PASSWORD");
  console.log(`[App] connect with pwd len=${pwd.length}`);
}
function main() {
  console.log("=== SecretsVault Demo ===");
  run();
  console.log("=== Done ===");
}
main();
