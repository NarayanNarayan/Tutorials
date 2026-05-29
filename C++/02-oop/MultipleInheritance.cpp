/**
 * Demonstrates Multiple Inheritance in C++
 *
 * Topics:
 * - Multiple base classes
 * - Diamond problem
 * - Virtual inheritance
 * - Ambiguity resolution
 */

#include <iostream>
#include <string>

// --- Diamond problem without virtual inheritance ---

class PoweredDevice {
public:
    PoweredDevice() { std::cout << "  PoweredDevice constructed\n"; }
    void powerOn() { std::cout << "  Device powered on\n"; }
};

class Scanner : public PoweredDevice {
public:
    Scanner() { std::cout << "  Scanner constructed\n"; }
    void scan() { std::cout << "  Scanning...\n"; }
};

class Printer : public PoweredDevice {
public:
    Printer() { std::cout << "  Printer constructed\n"; }
    void printDoc() { std::cout << "  Printing document...\n"; }
};

// Diamond: Copier inherits Scanner and Printer, both inherit PoweredDevice
class Copier : public Scanner, public Printer {
public:
    Copier() { std::cout << "  Copier constructed\n"; }

    // Must disambiguate PoweredDevice
    void start() {
        Scanner::powerOn();  // explicit scope resolution
        scan();
        printDoc();
    }
};

// --- Virtual inheritance solves diamond problem ---

class Device {
public:
    Device() { std::cout << "  Device (virtual base) constructed\n"; }
    int deviceId{0};
};

class Input : virtual public Device {
public:
    Input() { std::cout << "  Input constructed\n"; }
};

class Output : virtual public Device {
public:
    Output() { std::cout << "  Output constructed\n"; }
};

class IODevice : public Input, public Output {
public:
    IODevice() {
        deviceId = 42;  // single shared Device subobject
        std::cout << "  IODevice constructed, deviceId=" << deviceId << '\n';
    }
};

// --- Multiple interface inheritance ---

class Flyable {
public:
    virtual ~Flyable() = default;
    virtual void fly() const = 0;
};

class Swimmable {
public:
    virtual ~Swimmable() = default;
    virtual void swim() const = 0;
};

class Duck : public Flyable, public Swimmable {
public:
    void fly() const override { std::cout << "  Duck flying\n"; }
    void swim() const override { std::cout << "  Duck swimming\n"; }
};

static void demonstrateMultipleInheritance() {
    std::cout << "--- Multiple Inheritance ---\n";
    Copier copier;
    copier.start();
}

static void demonstrateVirtualInheritance() {
    std::cout << "\n--- Virtual Inheritance ---\n";
    IODevice io;
    std::cout << "Single Device subobject, id=" << io.deviceId << '\n';
}

static void demonstrateInterfaceInheritance() {
    std::cout << "\n--- Multiple Interface Inheritance ---\n";
    Duck duck;
    duck.fly();
    duck.swim();

    Flyable& flyer = duck;
    Swimmable& swimmer = duck;
    flyer.fly();
    swimmer.swim();
}

static void demonstrateDiamondProblem() {
    std::cout << "\n--- Diamond Problem ---\n";
    std::cout << "Without virtual inheritance: two PoweredDevice subobjects in Copier\n";
    std::cout << "With virtual inheritance: single shared base subobject\n";
}

int main() {
    std::cout << "=== Multiple Inheritance ===\n\n";
    demonstrateMultipleInheritance();
    demonstrateVirtualInheritance();
    demonstrateInterfaceInheritance();
    demonstrateDiamondProblem();
    return 0;
}
