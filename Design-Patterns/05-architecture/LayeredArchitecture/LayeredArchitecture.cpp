/*
 * LayeredArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Organize code into horizontal layers with strict dependency direction.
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
    struct DataLayer { std::string get(int i){ return "user-"+std::to_string(i);} };
    struct ServiceLayer { DataLayer* d; std::string greet(int i){ return "Hello, "+d->get(i);} };
    struct PresentationLayer { ServiceLayer* s; void show(int i){ std::cout<<"[Presentation] "<<s->greet(i)<<std::endl;} };
    DataLayer d; ServiceLayer s{&d}; PresentationLayer p{&s}; p.show(1);
}
int main() {
    std::cout << "=== LayeredArchitecture Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
