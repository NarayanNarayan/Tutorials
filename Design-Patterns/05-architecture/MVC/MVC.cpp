/*
 * MVC Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate user interaction (Controller), presentation (View), and data (Model).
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
    struct OrderModel { double total=0; void add(double v){ total+=v; } };
    struct OrderView { void render(double t){ std::cout<<"[View] total=$"<<t<<std::endl; } };
    struct OrderController { OrderModel* m; OrderView* v; void add(double x){ m->add(x); v->render(m->total);} };
    OrderModel m; OrderView v; OrderController c{&m,&v}; c.add(25);
}
int main() {
    std::cout << "=== MVC Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
