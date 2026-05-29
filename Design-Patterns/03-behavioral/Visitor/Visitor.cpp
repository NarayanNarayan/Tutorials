/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct CreatedEvent; struct ShippedEvent;
struct EventVisitor{ virtual ~EventVisitor()=default; virtual void visit(const CreatedEvent& e)=0; virtual void visit(const ShippedEvent& e)=0; };
struct EventNode{ virtual ~EventNode()=default; virtual void accept(EventVisitor& v) const=0; };
struct CreatedEvent: EventNode{ std::string id; explicit CreatedEvent(std::string id):id(std::move(id)){} void accept(EventVisitor& v) const override { v.visit(*this); } };
struct ShippedEvent: EventNode{ std::string id; explicit ShippedEvent(std::string id):id(std::move(id)){} void accept(EventVisitor& v) const override { v.visit(*this); } };
struct LogVisitor: EventVisitor{ void visit(const CreatedEvent& e) override { std::cout<<"[log] created "<<e.id<<"\n"; } void visit(const ShippedEvent& e) override { std::cout<<"[log] shipped "<<e.id<<"\n"; } };
int main(){ std::cout<<"=== Visitor Demo ===\n"; std::vector<std::shared_ptr<EventNode>> nodes{std::make_shared<CreatedEvent>("A-300"), std::make_shared<ShippedEvent>("A-300")}; LogVisitor log; for (auto& n: nodes) n->accept(log); std::cout<<"=== Done ===\n"; }
