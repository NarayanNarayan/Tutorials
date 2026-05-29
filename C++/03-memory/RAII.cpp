/**
 * Demonstrates RAII (Resource Acquisition Is Initialization)
 *
 * Topics:
 * - RAII pattern for automatic cleanup
 * - Custom RAII wrapper classes
 * - Rule of Five
 * - File handle wrapper example
 */

#include <algorithm>
#include <cstdio>
#include <functional>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

// RAII file wrapper
class FileHandle {
public:
    explicit FileHandle(const char* path, const char* mode)
        : file_(std::fopen(path, mode)) {
        if (!file_) throw std::runtime_error("Failed to open file");
        std::cout << "  File opened: " << path << '\n';
    }

    ~FileHandle() {
        if (file_) {
            std::fclose(file_);
            std::cout << "  File closed automatically\n";
        }
    }

    FileHandle(const FileHandle&) = delete;
    FileHandle& operator=(const FileHandle&) = delete;

    FileHandle(FileHandle&& other) noexcept : file_(other.file_) {
        other.file_ = nullptr;
    }

    FileHandle& operator=(FileHandle&& other) noexcept {
        if (this != &other) {
            if (file_) std::fclose(file_);
            file_ = other.file_;
            other.file_ = nullptr;
        }
        return *this;
    }

    void write(const std::string& text) {
        if (file_) std::fputs(text.c_str(), file_);
    }

private:
    std::FILE* file_;
};

// Rule of Five example: managing dynamic resource
class Buffer {
public:
    explicit Buffer(std::size_t size) : size_(size), data_(new int[size]()) {
        std::cout << "  Buffer allocated: " << size_ << " ints\n";
    }

    ~Buffer() {
        delete[] data_;
        std::cout << "  Buffer freed\n";
    }

    Buffer(const Buffer& other) : size_(other.size_), data_(new int[other.size_]) {
        std::copy(other.data_, other.data_ + size_, data_);
        std::cout << "  Buffer copy-constructed\n";
    }

    Buffer& operator=(const Buffer& other) {
        if (this != &other) {
            delete[] data_;
            size_ = other.size_;
            data_ = new int[size_];
            std::copy(other.data_, other.data_ + size_, data_);
        }
        return *this;
    }

    Buffer(Buffer&& other) noexcept : size_(other.size_), data_(other.data_) {
        other.data_ = nullptr;
        other.size_ = 0;
        std::cout << "  Buffer move-constructed\n";
    }

    Buffer& operator=(Buffer&& other) noexcept {
        if (this != &other) {
            delete[] data_;
            size_ = other.size_;
            data_ = other.data_;
            other.data_ = nullptr;
            other.size_ = 0;
        }
        return *this;
    }

    std::size_t size() const { return size_; }

private:
    std::size_t size_;
    int* data_;
};

class ScopeGuard {
public:
    explicit ScopeGuard(std::function<void()> cleanup) : cleanup_(std::move(cleanup)) {}
    ~ScopeGuard() { if (cleanup_) cleanup_(); }
    ScopeGuard(const ScopeGuard&) = delete;
    ScopeGuard& operator=(const ScopeGuard&) = delete;
private:
    std::function<void()> cleanup_;
};

static void demonstrateRAII() {
    std::cout << "--- RAII File Handle ---\n";
    {
        FileHandle file{"raii_demo.txt", "w"};
        file.write("RAII ensures cleanup\n");
    }  // destructor closes file automatically
    std::remove("raii_demo.txt");
}

static void demonstrateRuleOfFive() {
    std::cout << "\n--- Rule of Five ---\n";
    Buffer b1{10};
    Buffer b2 = b1;
    Buffer b3 = std::move(b1);
    std::cout << "b2 size: " << b2.size() << ", b3 size: " << b3.size() << '\n';
}

static void demonstrateScopeGuard() {
    std::cout << "\n--- Scope Guard ---\n";
    {
        int resource = 0;
        ScopeGuard guard{[&]() {
            std::cout << "  Cleanup: resource was " << resource << '\n';
        }};
        resource = 42;
        std::cout << "  Working with resource...\n";
    }  // guard runs cleanup
}

static void demonstrateRuleOfZero() {
    std::cout << "\n--- Rule of Zero (Preferred) ---\n";
    class Document {
    public:
        Document(std::string content) : content_(std::move(content)) {}
        const std::string& content() const { return content_; }
    private:
        std::string content_;  // std::string manages its own memory
    };

    Document doc{"Hello RAII"};
    Document copy = doc;  // compiler-generated members work correctly
    std::cout << "Content: " << copy.content() << '\n';
}

int main() {
    std::cout << "=== RAII ===\n\n";
    demonstrateRAII();
    demonstrateRuleOfFive();
    demonstrateScopeGuard();
    demonstrateRuleOfZero();
    return 0;
}
