/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
interface Expr { boolean eval(java.util.Set<String> tags); }
class Token implements Expr { private final String token; Token(String t){token=t;} public boolean eval(java.util.Set<String> tags){ return tags.contains(token); } }
class AndExpr implements Expr { private final Expr l,r; AndExpr(Expr l, Expr r){this.l=l; this.r=r;} public boolean eval(java.util.Set<String> tags){ return l.eval(tags) && r.eval(tags); } }
public class Interpreter { public static void main(String[] args){ System.out.println("=== Interpreter Demo ==="); Expr rule = new AndExpr(new Token("paid"), new Token("vip")); java.util.Set<String> orderTags = java.util.Set.of("paid", "vip", "priority"); System.out.println("Rule matched: " + rule.eval(orderTags)); System.out.println("=== Done ==="); } }
