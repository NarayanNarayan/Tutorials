/**
 * Demonstrates Move Semantics in C++
 *
 * Topics:
 * - lvalue vs rvalue references
 * - std::move and std::forward overview
 * - Move constructor and move assignment
 * - NRVO (Named Return Value Optimization)
 * - Moved-from state
 */

#include <iostream>
#include <string>
#include <utility>
#include <vector>

class MovableResource {
public:
    MovableResource(const std::string& data) : data_(data) {
        std::cout << "  Constructed: " << data_ << '\n';
    }

    MovableResource(const MovableResource& other) : data_(other.data_) {
        std::cout << "  Copy-constructed: " << data_ << '\n';
    }

    MovableResource(MovableResource&& other) noexcept : data_(std::move(other.data_)) {
        std::cout << "  Move-constructed: " << data_ << '\n';
    }

    MovableResource& operator=(const MovableResource& other) {
        if (this != &other) {
            data_ = other.data_;
            std::cout << "  Copy-assigned: " << data_ << '\n';
        }
        return *this;
    }

    MovableResource& operator=(MovableResource&& other) noexcept {
        if (this != &other) {
            data_ = std::move(other.data_);
            std::cout << "  Move-assigned: " << data_ << '\n';
        }
        return *this;
    }

    const std::string& data() const { return data_; }

private:
    std::string data_;
};

MovableResource createResource(const std::string& name) {
    MovableResource r{name};
    return r;  // NRVO or move — no copy
}

static void demonstrateLvalueRvalue() {
    std::cout << "--- lvalue vs rvalue ---\n";

    int x = 42;       // x is lvalue
    int& lref = x;    // lvalue reference
    int&& rref = 42;  // rvalue reference binds to temporary

    std::cout << "lref: " << lref << ", rref: " << rref << '\n';
    std::cout << "Literals, temporaries, and std::move results are rvalues\n";
}

static void demonstrateMoveConstructor() {
    std::cout << "\n--- Move Constructor ---\n";

    MovableResource a{"Resource-A"};
    MovableResource b = std::move(a);  // move, not copy

    std::cout << "b.data: " << b.data() << '\n';
    std::cout << "a.data after move (valid but unspecified): '" << a.data() << "'\n";
}

static void demonstrateMoveAssignment() {
    std::cout << "\n--- Move Assignment ---\n";

    MovableResource a{"Alpha"};
    MovableResource b{"Beta"};
    b = std::move(a);
    std::cout << "b after move-assign: " << b.data() << '\n';
}

static void demonstrateNRVO() {
    std::cout << "\n--- NRVO ---\n";

    auto resource = createResource("NRVO-Resource");
    std::cout << "Returned resource: " << resource.data() << '\n';
    std::cout << "Compiler may elide copy/move entirely (RVO/NRVO)\n";
}

static void demonstrateVectorMove() {
    std::cout << "\n--- Moving Containers ---\n";

    std::vector<int> v1 = {1, 2, 3, 4, 5};
    std::vector<int> v2 = std::move(v1);

    std::cout << "v1 size after move: " << v1.size() << '\n';
    std::cout << "v2 size: " << v2.size() << ", first: " << v2[0] << '\n';
}

static void demonstrateWhenToMove() {
    std::cout << "\n--- When to Use std::move ---\n";
    std::cout << "Move when source object won't be used again\n";
    std::cout << "Don't std::move into function params that take by value (redundant)\n";
    std::cout << "Return by value — compiler applies NRVO/move automatically\n";
}

int main() {
    std::cout << "=== Move Semantics ===\n\n";
    demonstrateLvalueRvalue();
    demonstrateMoveConstructor();
    demonstrateMoveAssignment();
    demonstrateNRVO();
    demonstrateVectorMove();
    demonstrateWhenToMove();
    return 0;
}
