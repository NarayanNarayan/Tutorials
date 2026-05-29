/**
 * Demonstrates Container Adaptors in C++
 *
 * Topics:
 * - std::stack (LIFO)
 * - std::queue (FIFO)
 * - std::priority_queue (heap-based)
 */

#include <iostream>
#include <queue>
#include <stack>
#include <string>
#include <vector>

static void demonstrateStack() {
    std::cout << "--- std::stack ---\n";

    std::stack<int> stk;
    for (int i = 1; i <= 5; ++i) stk.push(i);

    std::cout << "Pop order (LIFO): ";
    while (!stk.empty()) {
        std::cout << stk.top() << ' ';
        stk.pop();
    }
    std::cout << '\n';
}

static void demonstrateQueue() {
    std::cout << "\n--- std::queue ---\n";

    std::queue<std::string> q;
    q.push("first");
    q.push("second");
    q.push("third");

    std::cout << "Dequeue order (FIFO): ";
    while (!q.empty()) {
        std::cout << q.front() << ' ';
        q.pop();
    }
    std::cout << '\n';
}

static void demonstratePriorityQueue() {
    std::cout << "\n--- std::priority_queue ---\n";

    std::priority_queue<int> maxHeap;
    for (int v : {3, 1, 4, 1, 5, 9, 2, 6}) maxHeap.push(v);

    std::cout << "Max heap pop order: ";
    while (!maxHeap.empty()) {
        std::cout << maxHeap.top() << ' ';
        maxHeap.pop();
    }
    std::cout << '\n';

    // Min heap with custom comparator
    std::priority_queue<int, std::vector<int>, std::greater<int>> minHeap;
    for (int v : {3, 1, 4, 1, 5}) minHeap.push(v);

    std::cout << "Min heap pop order: ";
    while (!minHeap.empty()) {
        std::cout << minHeap.top() << ' ';
        minHeap.pop();
    }
    std::cout << '\n';
}

static void demonstrateUseCases() {
    std::cout << "\n--- Use Cases ---\n";
    std::cout << "stack:          undo/redo, DFS, expression evaluation\n";
    std::cout << "queue:          BFS, task scheduling, buffering\n";
    std::cout << "priority_queue: Dijkstra, top-K elements, event scheduling\n";
}

int main() {
    std::cout << "=== Container Adaptors ===\n\n";
    demonstrateStack();
    demonstrateQueue();
    demonstratePriorityQueue();
    demonstrateUseCases();
    return 0;
}
