/*
 * ActiveRecord Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that wraps a database row and carries both data and access methods.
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
    static std::map<int,std::string> ar_table{{1,"Ada"}};
    struct User { int id; std::string name;
        void save(){ ar_table[id]=name; std::cout<<"[ActiveRecord] save id="<<id<<"\n"; }
    };
    auto findUser=[&](int i){ auto it=ar_table.find(i); std::cout<<"[ActiveRecord] find("<<i<<")\n"; return it==ar_table.end()?std::optional<User>{}:std::optional<User>(User{i,it->second}); };
    User u{2,"Lin"}; u.save(); findUser(2);
}
int main() {
    std::cout << "=== ActiveRecord Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
