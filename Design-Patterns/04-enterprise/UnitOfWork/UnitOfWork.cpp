/*
 * UnitOfWork Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Track changes to objects during a business transaction and commit atomically.
 */
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    struct User { int id; std::string name; };
    struct UnitOfWork { std::vector<User> nw, dr;
        void registerNew(const User& u){ nw.push_back(u); std::cout<<"[UoW] new "<<u.id<<"\n"; }
        void registerDirty(const User& u){ dr.push_back(u); std::cout<<"[UoW] dirty "<<u.id<<"\n"; }
        void commit(){ std::cout<<"[UoW] commit "<<nw.size()<<" new, "<<dr.size()<<" dirty\n"; nw.clear(); dr.clear(); }
    };
    UnitOfWork uow; User ada{1,"Ada"}; uow.registerNew(ada); ada.name="Augusta"; uow.registerDirty(ada); uow.commit();
}
int main() {
    std::cout << "=== UnitOfWork Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
