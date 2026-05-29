/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
class Token { constructor(token) { this.token = token; } eval(tags) { return tags.has(this.token); } }
class AndExpr { constructor(left, right) { this.left = left; this.right = right; } eval(tags) { return this.left.eval(tags) && this.right.eval(tags); } }
function main() { console.log("=== Interpreter Demo ==="); const rule = new AndExpr(new Token("paid"), new Token("vip")); const tags = new Set(["paid", "vip", "priority"]); console.log("Rule matched:", rule.eval(tags)); console.log("=== Done ==="); }
main();
