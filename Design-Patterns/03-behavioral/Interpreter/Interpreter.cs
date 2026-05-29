/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
interface IExpr { bool Eval(HashSet<string> tags); }
sealed class TokenExpr(string token) : IExpr { public bool Eval(HashSet<string> tags) => tags.Contains(token); }
sealed class AndExpr(IExpr left, IExpr right) : IExpr { public bool Eval(HashSet<string> tags) => left.Eval(tags) && right.Eval(tags); }
Console.WriteLine("=== Interpreter Demo ===");
IExpr rule = new AndExpr(new TokenExpr("paid"), new TokenExpr("vip"));
var tags = new HashSet<string> { "paid", "vip", "priority" };
Console.WriteLine($"Rule matched: {rule.Eval(tags)}");
Console.WriteLine("=== Done ===");
