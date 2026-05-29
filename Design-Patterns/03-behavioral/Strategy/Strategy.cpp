/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
#include <iostream>
#include <memory>
struct DiscountStrategy{ virtual ~DiscountStrategy()=default; virtual double apply(double total) const=0; };
struct NoDiscount: DiscountStrategy{ double apply(double total) const override { return total; } };
struct VipDiscount: DiscountStrategy{ double apply(double total) const override { return total*0.9; } };
struct OrderCalculator{ std::shared_ptr<DiscountStrategy> strategy; explicit OrderCalculator(std::shared_ptr<DiscountStrategy> s):strategy(std::move(s)){} void set(std::shared_ptr<DiscountStrategy> s){ strategy=std::move(s); } double checkout(double total) const { return strategy->apply(total); } };
int main(){ std::cout<<"=== Strategy Demo ===\n"; OrderCalculator c(std::make_shared<NoDiscount>()); std::cout<<"Regular: "<<c.checkout(200)<<"\n"; c.set(std::make_shared<VipDiscount>()); std::cout<<"VIP: "<<c.checkout(200)<<"\n=== Done ===\n"; }
