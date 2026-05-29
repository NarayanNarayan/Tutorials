/*
 * RetryWithBackoff Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Retry failed operations with increasing delays to avoid overwhelming systems.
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
    for(int i=1;i<=3;i++){
        if(i<3) std::cout<<"[Retry] attempt "<<i<<" failed\n";
        else std::cout<<"[Retry] success on attempt "<<i<<std::endl;
    }
}
int main() {
    std::cout << "=== RetryWithBackoff Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
