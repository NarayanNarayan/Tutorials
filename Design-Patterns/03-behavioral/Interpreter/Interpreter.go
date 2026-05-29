/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
package main
import "fmt"
type Expr interface{ Eval(tags map[string]bool) bool }
type Token struct{ token string }; func (t Token) Eval(tags map[string]bool) bool { return tags[t.token] }
type AndExpr struct{ left, right Expr }; func (a AndExpr) Eval(tags map[string]bool) bool { return a.left.Eval(tags) && a.right.Eval(tags) }
func main(){ fmt.Println("=== Interpreter Demo ==="); rule := AndExpr{left: Token{token: "paid"}, right: Token{token: "vip"}}; tags := map[string]bool{"paid": true, "vip": true, "priority": true}; fmt.Printf("Rule matched: %v\n", rule.Eval(tags)); fmt.Println("=== Done ===") }
