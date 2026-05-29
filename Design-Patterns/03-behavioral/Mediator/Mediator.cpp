/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
#include <iostream>
#include <string>
struct OrderMediator{ void notify(const std::string& sender, const std::string& event) const { if (sender=="Payment" && event=="confirmed") std::cout<<"Notify Warehouse to pack\n"; if (sender=="Warehouse" && event=="packed") std::cout<<"Notify Customer via Email\n"; } };
struct PaymentService{ const OrderMediator& m; void confirm() const { std::cout<<"Payment confirmed\n"; m.notify("Payment","confirmed"); } };
struct WarehouseService{ const OrderMediator& m; void packed() const { std::cout<<"Warehouse packed order\n"; m.notify("Warehouse","packed"); } };
int main(){ std::cout<<"=== Mediator Demo ===\n"; OrderMediator m; PaymentService{m}.confirm(); WarehouseService{m}.packed(); std::cout<<"=== Done ===\n"; }
