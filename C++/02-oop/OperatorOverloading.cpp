/**
 * Demonstrates Operator Overloading in C++
 *
 * Topics:
 * - Overloading arithmetic, comparison, stream operators
 * - Member vs non-member operators
 * - Rule of thumb: symmetric operators as free functions
 * - Spaceship operator <=>
 */

#include <compare>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

class Complex {
public:
    Complex(double real = 0, double imag = 0) : real_(real), imag_(imag) {}

    // Member operators
    Complex& operator+=(const Complex& other) {
        real_ += other.real_;
        imag_ += other.imag_;
        return *this;
    }

    Complex& operator-=(const Complex& other) {
        real_ -= other.real_;
        imag_ -= other.imag_;
        return *this;
    }

    double real() const { return real_; }
    double imag() const { return imag_; }

    // C++20: auto-generated == from <=>
    auto operator<=>(const Complex&) const = default;

    friend Complex operator+(Complex lhs, const Complex& rhs) {
        lhs += rhs;
        return lhs;
    }

    friend Complex operator-(Complex lhs, const Complex& rhs) {
        lhs -= rhs;
        return lhs;
    }

    friend std::ostream& operator<<(std::ostream& os, const Complex& c) {
        os << c.real_;
        if (c.imag_ >= 0) os << '+';
        os << c.imag_ << 'i';
        return os;
    }

private:
    double real_, imag_;
};

class Fraction {
public:
    Fraction(int num, int den) : num_(num), den_(den) {
        if (den == 0) throw std::invalid_argument("Denominator cannot be zero");
    }

    double value() const { return static_cast<double>(num_) / den_; }

    auto operator<=>(const Fraction& other) const {
        return value() <=> other.value();
    }

    bool operator==(const Fraction& other) const = default;

    friend std::ostream& operator<<(std::ostream& os, const Fraction& f) {
        return os << f.num_ << '/' << f.den_;
    }

private:
    int num_, den_;
};

static void demonstrateArithmeticOperators() {
    std::cout << "--- Arithmetic Operators ---\n";

    Complex a{1, 2};
    Complex b{3, 4};
    Complex c = a + b;
    Complex d = a - b;

    std::cout << "a = " << a << ", b = " << b << '\n';
    std::cout << "a + b = " << c << '\n';
    std::cout << "a - b = " << d << '\n';

    a += b;
    std::cout << "a += b: " << a << '\n';
}

static void demonstrateComparisonOperators() {
    std::cout << "\n--- Comparison Operators ---\n";

    Fraction f1{1, 2};
    Fraction f2{2, 4};
    Fraction f3{3, 4};

    std::cout << f1 << " == " << f2 << ": " << (f1 == f2) << '\n';
    std::cout << f1 << " < " << f3 << ": " << (f1 < f3) << '\n';
}

static void demonstrateStreamOperators() {
    std::cout << "\n--- Stream Operators ---\n";
    Complex z{3, -4};
    std::cout << "Complex: " << z << '\n';
    std::cout << "Fraction: " << Fraction{22, 7} << '\n';
}

static void demonstrateSubscriptOperator() {
    std::cout << "\n--- Subscript Operator ---\n";

    class Matrix {
    public:
        Matrix(int rows, int cols) : data_(rows * cols, 0), cols_(cols) {}
        int& operator()(int row, int col) { return data_[row * cols_ + col]; }
        int operator()(int row, int col) const { return data_[row * cols_ + col]; }
    private:
        std::vector<int> data_;
        int cols_;
    };

    Matrix m{2, 3};
    m(0, 0) = 1;
    m(1, 2) = 5;
    std::cout << "m(0,0)=" << m(0, 0) << ", m(1,2)=" << m(1, 2) << '\n';
}

int main() {
    std::cout << "=== Operator Overloading ===\n\n";
    demonstrateArithmeticOperators();
    demonstrateComparisonOperators();
    demonstrateStreamOperators();
    demonstrateSubscriptOperator();
    return 0;
}
