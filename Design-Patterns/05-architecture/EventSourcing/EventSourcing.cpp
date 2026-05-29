/*
 * EventSourcing Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Persist state as a sequence of events rather than current snapshot only.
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
    std::vector<std::pair<std::string,double>> log{{"Deposited",100},{"Withdrawn",30}};
    double balance=0;
    for(auto& e: log){ std::cout<<"[Store] append "<<e.first<<std::endl;
        balance += e.first=="Deposited"?e.second:-e.second; }
    std::cout<<"[EventSourcing] balance="<<balance<<std::endl;
}
int main() {
    std::cout << "=== EventSourcing Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
