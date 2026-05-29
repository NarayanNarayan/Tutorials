/*
 * MVP Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View is passive; Presenter handles all UI logic and updates the View.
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
    struct PassiveView { void show(const std::string& m){ std::cout<<"[View] "<<m<<std::endl; } };
    struct LoginPresenter { PassiveView* v; void login(const std::string& u,const std::string& p){
        v->show(u=="ada"&&p=="secret"?"OK":"Invalid"); } };
    PassiveView view; LoginPresenter p{&view}; p.login("ada","secret");
}
int main() {
    std::cout << "=== MVP Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
