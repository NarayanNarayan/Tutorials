/*
 * AntiCorruptionLayer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Translate between legacy/external models and your domain model.
 */
class LegacyOrderDTO { constructor() { this.cust_nm = "ADA"; this.amt_cents = 5000; } }
class OrderAcl {
  static toDomain(dto) {
    const o = { customer: dto.cust_nm, total: dto.amt_cents / 100 };
    console.log(`[ACL] translated -> Order(${o.customer}, $${o.total})`); return o;
  }
}
function run(): void { OrderAcl.toDomain(new LegacyOrderDTO()); }
function main() {
  console.log("=== AntiCorruptionLayer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
