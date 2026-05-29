/**
 * Demonstrates Class Templates in C++
 */

#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

template<typename T>
class Stack {
public:
    void push(const T& value) { data_.push_back(value); }
    void push(T&& value) { data_.push_back(std::move(value)); }

    T pop() {
        if (data_.empty()) throw std::underflow_error("Stack is empty");
        T top = std::move(data_.back());
        data_.pop_back();
        return top;
    }

    [[nodiscard]] bool empty() const { return data_.empty(); }
    [[nodiscard]] std::size_t size() const { return data_.size(); }

private:
    std::vector<T> data_;
};

template<typename Key, typename Value>
class Pair {
public:
    Pair(Key key, Value value) : key_(std::move(key)), value_(std::move(value)) {}
    const Key& key() const { return key_; }
    const Value& value() const { return value_; }

private:
    Key key_;
    Value value_;
};

static void demonstrateStack() {
    std::cout << "--- Template Stack ---\n";
    Stack<int> intStack;
    intStack.push(1);
    intStack.push(2);
    intStack.push(3);
    while (!intStack.empty()) {
        std::cout << intStack.pop() << ' ';
    }
    std::cout << '\n';

    Stack<std::string> strStack;
    strStack.push("Hello");
    strStack.push("World");
    std::cout << strStack.pop() << ' ' << strStack.pop() << '\n';
}

static void demonstratePair() {
    std::cout << "\n--- Template Pair ---\n";
    Pair<std::string, int> p{"Alice", 30};
    std::cout << p.key() << ": " << p.value() << '\n';
}

static void demonstrateTemplateTemplate() {
    std::cout << "\n--- Template Template Parameter ---\n";
    std::cout << "template<template<typename> class Container, typename T>\n";
    std::cout << "Allows abstracting over container types (vector, list, deque)\n";
}

int main() {
    std::cout << "=== Class Templates ===\n\n";
    demonstrateStack();
    demonstratePair();
    demonstrateTemplateTemplate();
    return 0;
}
