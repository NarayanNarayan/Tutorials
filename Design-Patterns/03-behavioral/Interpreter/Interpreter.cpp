/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
#include <iostream>
#include <memory>
#include <set>
#include <string>
struct Expr{ virtual ~Expr()=default; virtual bool eval(const std::set<std::string>& tags) const =0; };
struct Token: Expr{ std::string token; explicit Token(std::string t):token(std::move(t)){} bool eval(const std::set<std::string>& tags) const override { return tags.count(token) > 0; } };
struct AndExpr: Expr{ std::shared_ptr<Expr> l, r; AndExpr(std::shared_ptr<Expr> l, std::shared_ptr<Expr> r):l(std::move(l)),r(std::move(r)){} bool eval(const std::set<std::string>& tags) const override { return l->eval(tags) && r->eval(tags); } };
int main(){ std::cout<<"=== Interpreter Demo ===\n"; auto rule = std::make_shared<AndExpr>(std::make_shared<Token>("paid"), std::make_shared<Token>("vip")); std::set<std::string> tags{"paid","vip","priority"}; std::cout<<"Rule matched: "<<std::boolalpha<<rule->eval(tags)<<"\n=== Done ===\n"; }
