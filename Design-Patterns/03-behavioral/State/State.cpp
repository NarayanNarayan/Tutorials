/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
#include <iostream>
#include <memory>
struct OrderContext;
struct OrderState{ virtual ~OrderState()=default; virtual void next(OrderContext& c)=0; virtual const char* name() const=0; };
struct OrderContext{ std::shared_ptr<OrderState> state; OrderContext(); void advance(); };
struct Created: OrderState{ void next(OrderContext& c) override; const char* name() const override { return "Created"; } };
struct Paid: OrderState{ void next(OrderContext& c) override; const char* name() const override { return "Paid"; } };
struct Shipped: OrderState{ void next(OrderContext&) override { std::cout<<"Already final state\n"; } const char* name() const override { return "Shipped"; } };
OrderContext::OrderContext() : state(std::make_shared<Created>()) {}
void OrderContext::advance(){ std::cout<<"State: "<<state->name()<<"\n"; state->next(*this); }
void Created::next(OrderContext& c){ c.state = std::make_shared<Paid>(); }
void Paid::next(OrderContext& c){ c.state = std::make_shared<Shipped>(); }
int main(){ std::cout<<"=== State Demo ===\n"; OrderContext o; o.advance(); o.advance(); o.advance(); std::cout<<"=== Done ===\n"; }
