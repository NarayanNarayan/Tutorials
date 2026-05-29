/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
interface Expr { eval(tags: Set<string>): boolean; }
class Token implements Expr { constructor(private token: string) {} eval(tags: Set<string>): boolean { return tags.has(this.token); } }
class AndExpr implements Expr { constructor(private left: Expr, private right: Expr) {} eval(tags: Set<string>): boolean { return this.left.eval(tags) && this.right.eval(tags); } }
function main(): void { console.log("=== Interpreter Demo ==="); const rule: Expr = new AndExpr(new Token("paid"), new Token("vip")); const tags = new Set<string>(["paid", "vip", "priority"]); console.log("Rule matched:", rule.eval(tags)); console.log("=== Done ==="); }
main();
