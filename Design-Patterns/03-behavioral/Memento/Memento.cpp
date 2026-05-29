/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
#include <iostream>
#include <string>
struct Snapshot{ std::string note; };
struct OrderDraft{
    std::string note;
    Snapshot save() const { return Snapshot{note}; }
    void restore(const Snapshot& s){ note = s.note; }
};
int main(){ std::cout<<"=== Memento Demo ===\n"; OrderDraft d; d.note="Packed"; Snapshot v1=d.save(); d.note="Packed + gift wrap"; std::cout<<"Current: "<<d.note<<"\n"; d.restore(v1); std::cout<<"Restored: "<<d.note<<"\n=== Done ===\n"; }
