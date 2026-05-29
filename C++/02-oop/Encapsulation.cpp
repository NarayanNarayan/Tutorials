/**
 * Demonstrates Encapsulation in C++
 *
 * Topics:
 * - Access specifiers: public, private, protected
 * - Getters and setters
 * - Data validation
 * - Friend functions and classes
 */

#include <iostream>
#include <stdexcept>
#include <string>

class BankAccount {
public:
    BankAccount(std::string owner, double balance)
        : owner_(std::move(owner)) {
        if (balance < 0) throw std::invalid_argument("Balance cannot be negative");
        balance_ = balance;
    }

    const std::string& owner() const { return owner_; }
    double balance() const { return balance_; }

    void deposit(double amount) {
        if (amount <= 0) throw std::invalid_argument("Deposit must be positive");
        balance_ += amount;
    }

    bool withdraw(double amount) {
        if (amount <= 0) return false;
        if (amount > balance_) return false;
        balance_ -= amount;
        return true;
    }

    // Friend function: can access private members
    friend void printStatement(const BankAccount& account);

private:
    std::string owner_;
    double balance_;
};

void printStatement(const BankAccount& account) {
    std::cout << "Statement for " << account.owner_
              << ": $" << account.balance_ << '\n';
}

class Temperature {
public:
    void setCelsius(double c) {
        if (c < -273.15) throw std::out_of_range("Below absolute zero");
        celsius_ = c;
    }

    double celsius() const { return celsius_; }
    double fahrenheit() const { return celsius_ * 9.0 / 5.0 + 32.0; }

private:
    double celsius_{20.0};
};

class Engine;  // forward declaration

class Car {
    friend class Mechanic;  // friend class

public:
    Car(int horsepower) : horsepower_(horsepower) {}
private:
    int horsepower_;
};

class Mechanic {
public:
    void tune(Car& car) {
        car.horsepower_ += 50;  // friend access
        std::cout << "Tuned to " << car.horsepower_ << " HP\n";
    }
};

static void demonstrateAccessControl() {
    std::cout << "--- Access Control ---\n";

    BankAccount account{"Alice", 1000.0};
    account.deposit(500.0);
    std::cout << "Balance: $" << account.balance() << '\n';

    if (account.withdraw(200.0)) {
        std::cout << "Withdrawal successful, balance: $" << account.balance() << '\n';
    }

    printStatement(account);
}

static void demonstrateValidation() {
    std::cout << "\n--- Data Validation ---\n";

    Temperature temp;
    temp.setCelsius(25.0);
    std::cout << temp.celsius() << "°C = " << temp.fahrenheit() << "°F\n";

    try {
        temp.setCelsius(-300.0);
    } catch (const std::out_of_range& e) {
        std::cout << "Validation caught: " << e.what() << '\n';
    }
}

static void demonstrateFriend() {
    std::cout << "\n--- Friend Class ---\n";

    Car car{150};
    Mechanic mechanic;
    mechanic.tune(car);
}

static void demonstrateAccessLevels() {
    std::cout << "\n--- Access Specifiers ---\n";
    std::cout << "public:    accessible everywhere\n";
    std::cout << "protected: accessible in class and derived classes\n";
    std::cout << "private:   accessible only within the class\n";
}

int main() {
    std::cout << "=== Encapsulation ===\n\n";
    demonstrateAccessControl();
    demonstrateValidation();
    demonstrateFriend();
    demonstrateAccessLevels();
    return 0;
}
