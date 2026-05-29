/**
 * Demonstrates File I/O in C++
 */

#include <fstream>
#include <iostream>
#include <sstream>
#include <string>

static void demonstrateOfstream() {
    std::cout << "--- Writing Files ---\n";

    const char* filename = "io_demo.txt";
    {
        std::ofstream out(filename);
        if (!out) {
            std::cerr << "Failed to open file for writing\n";
            return;
        }
        out << "Line 1: Hello, File!\n";
        out << "Line 2: C++ I/O demo\n";
        out << "Number: " << 42 << '\n';
    }
    std::cout << "Written to " << filename << '\n';
}

static void demonstrateIfstream() {
    std::cout << "\n--- Reading Files ---\n";

    std::ifstream in("io_demo.txt");
    if (!in) {
        std::cerr << "Failed to open file for reading\n";
        return;
    }

    std::string line;
    while (std::getline(in, line)) {
        std::cout << "  " << line << '\n';
    }
}

static void demonstrateStringStream() {
    std::cout << "\n--- stringstream ---\n";

    std::ostringstream oss;
    oss << "Value: " << 3.14 << ", count: " << 42;
    std::string result = oss.str();
    std::cout << "Built string: " << result << '\n';

    std::istringstream iss("100 200 300");
    int a, b, c;
    iss >> a >> b >> c;
    std::cout << "Parsed: " << a << ", " << b << ", " << c << '\n';
}

static void demonstrateBinaryIO() {
    std::cout << "\n--- Binary I/O ---\n";

    const char* filename = "binary_demo.dat";
    int data[] = {1, 2, 3, 4, 5};

    {
        std::ofstream out(filename, std::ios::binary);
        out.write(reinterpret_cast<const char*>(data), sizeof(data));
    }

    int readData[5] = {};
    {
        std::ifstream in(filename, std::ios::binary);
        in.read(reinterpret_cast<char*>(readData), sizeof(readData));
    }

    std::cout << "Read back: ";
    for (int v : readData) std::cout << v << ' ';
    std::cout << '\n';

    std::remove(filename);
}

static void cleanup() {
    std::remove("io_demo.txt");
}

int main() {
    std::cout << "=== File I/O ===\n\n";
    demonstrateOfstream();
    demonstrateIfstream();
    demonstrateStringStream();
    demonstrateBinaryIO();
    cleanup();
    return 0;
}
