/*
 * DomainModel Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Use rich domain objects combining data and behavior reflecting business rules.
 */
class Line { constructor(price, qty) { this.price=price; this.qty=qty; } }
class Order {
  constructor(id, lines) { this.id=id; this.lines=lines; }
  calculateTotal() {
    const sub = this.lines.reduce((s,l)=>s+l.price*l.qty,0);
    const tax = sub*0.08, total = sub+tax;
    console.log(`[DomainModel] order ${this.id} total=${total.toFixed(2)}`); return total;
  }
}
function run(): void { new Order(7,[new Line(10,2),new Line(5,1)]).calculateTotal(); }
function main() {
  console.log("=== DomainModel Demo ===");
  run();
  console.log("=== Done ===");
}
main();
