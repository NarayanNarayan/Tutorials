/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct OrderService { void place(const std::string& id){ std::cout<<"Placed order "<<id<<"\n"; } void cancel(const std::string& id){ std::cout<<"Cancelled order "<<id<<"\n"; } };
struct CommandAction { virtual ~CommandAction()=default; virtual void execute()=0; };
struct PlaceOrder: CommandAction{ OrderService& s; std::string id; PlaceOrder(OrderService& s, std::string id):s(s),id(std::move(id)){} void execute() override { s.place(id); } };
struct CancelOrder: CommandAction{ OrderService& s; std::string id; CancelOrder(OrderService& s, std::string id):s(s),id(std::move(id)){} void execute() override { s.cancel(id); } };
int main(){ std::cout<<"=== Command Demo ===\n"; OrderService s; std::vector<std::unique_ptr<CommandAction>> q; q.push_back(std::make_unique<PlaceOrder>(s,"A-100")); q.push_back(std::make_unique<CancelOrder>(s,"A-099")); for (auto& c: q) c->execute(); std::cout<<"=== Done ===\n"; }
