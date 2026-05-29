/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
#include <iostream>
#include <string>
#include <vector>
struct OrderBacklog{
    std::vector<std::string> ids;
    void add(std::string id){ ids.push_back(std::move(id)); }
    auto begin() const { return ids.begin(); }
    auto end() const { return ids.end(); }
};
int main(){ std::cout<<"=== Iterator Demo ===\n"; OrderBacklog b; b.add("A-101"); b.add("A-102"); b.add("A-103"); for (const auto& id: b) std::cout<<"Dispatch "<<id<<"\n"; std::cout<<"=== Done ===\n"; }
