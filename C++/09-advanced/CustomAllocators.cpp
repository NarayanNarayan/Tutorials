/**
 * Demonstrates Custom Allocators in C++
 */

#include <cstdlib>
#include <iostream>
#include <memory>
#include <vector>

template<typename T>
class TrackingAllocator {
public:
    using value_type = T;

    TrackingAllocator() = default;

    template<typename U>
    TrackingAllocator(const TrackingAllocator<U>&) noexcept {}

    [[nodiscard]] T* allocate(std::size_t n) {
        std::size_t bytes = n * sizeof(T);
        totalAllocated += bytes;
        ++allocationCount;
        std::cout << "  Allocated " << bytes << " bytes (" << n << " objects)\n";
        return static_cast<T*>(std::malloc(bytes));
    }

    void deallocate(T* p, std::size_t n) noexcept {
        std::size_t bytes = n * sizeof(T);
        totalAllocated -= bytes;
        std::cout << "  Deallocated " << bytes << " bytes\n";
        std::free(p);
    }

    static std::size_t totalAllocated;
    static int allocationCount;
};

template<typename T>
std::size_t TrackingAllocator<T>::totalAllocated = 0;

template<typename T>
int TrackingAllocator<T>::allocationCount = 0;

template<typename T, typename U>
bool operator==(const TrackingAllocator<T>&, const TrackingAllocator<U>&) {
    return true;
}

static void demonstrateCustomAllocator() {
    std::cout << "--- Custom Allocator ---\n";

    {
        std::vector<int, TrackingAllocator<int>> vec;
        vec.reserve(10);
        for (int i = 0; i < 5; ++i) vec.push_back(i);
        std::cout << "  Vector size: " << vec.size() << '\n';
    }

    std::cout << "  Total allocations: " << TrackingAllocator<int>::allocationCount << '\n';
}

static void demonstrateAllocatorTraits() {
    std::cout << "\n--- std::allocator_traits ---\n";

    using Alloc = TrackingAllocator<double>;
    using Traits = std::allocator_traits<Alloc>;

    Alloc alloc;
    double* p = Traits::allocate(alloc, 5);
    Traits::construct(alloc, p, 3.14);
    std::cout << "  Constructed: " << *p << '\n';
    Traits::destroy(alloc, p);
    Traits::deallocate(alloc, p, 5);
}

static void demonstrateWhenToUse() {
    std::cout << "\n--- When to Use Custom Allocators ---\n";
    std::cout << "Memory pools for frequent alloc/dealloc\n";
    std::cout << "Shared memory or GPU memory regions\n";
    std::cout << "Alignment requirements\n";
    std::cout << "Debugging and tracking allocations\n";
}

int main() {
    std::cout << "=== Custom Allocators ===\n\n";
    demonstrateCustomAllocator();
    demonstrateAllocatorTraits();
    demonstrateWhenToUse();
    return 0;
}
