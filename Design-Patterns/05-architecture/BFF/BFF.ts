/*
 * BFF Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Backend for Frontend — tailor API per client type (web, mobile, IoT).
 */
const Services = { user: id => ({ name: "Ada" }), orders: uid => [{ total: 50 }] };
class MobileBFF {
  dashboard(uid) {
    const agg = { userName: Services.user(uid).name, orderCount: 1, topOrder: 50 };
    console.log("[BFF] mobile dashboard", agg); return agg;
  }
}
function run(): void { new MobileBFF().dashboard(1); }
function main() {
  console.log("=== BFF Demo ===");
  run();
  console.log("=== Done ===");
}
main();
