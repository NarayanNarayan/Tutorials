/**
 * Demonstrates Inheritance in C++
 *
 * Topics:
 * - Base and derived classes
 * - Access specifiers (public/protected/private inheritance)
 * - Method overriding with override/final
 * - Constructor initialization lists
 */

#include <iostream>
#include <string>

class Animal {
public:
    Animal(std::string name) : name_(std::move(name)) {
        std::cout << "  Animal ctor: " << name_ << '\n';
    }

    virtual ~Animal() { std::cout << "  Animal dtor: " << name_ << '\n'; }

    virtual void speak() const {
        std::cout << name_ << " makes a sound\n";
    }

    const std::string& name() const { return name_; }

protected:
    std::string name_;
};

class Dog : public Animal {
public:
    Dog(std::string name, std::string breed)
        : Animal(std::move(name)), breed_(std::move(breed)) {
        std::cout << "  Dog ctor: " << breed_ << '\n';
    }

    ~Dog() override { std::cout << "  Dog dtor: " << name_ << '\n'; }

    void speak() const override {
        std::cout << name_ << " barks! (breed: " << breed_ << ")\n";
    }

    void fetch() const {
        std::cout << name_ << " fetches the ball\n";
    }

private:
    std::string breed_;
};

class Cat : public Animal {
public:
    using Animal::Animal;

    void speak() const override {
        std::cout << name_ << " meows!\n";
    }
};

// Cannot inherit from final class
// class StrayCat : public Cat { };  // OK - Cat is not final

class GuardDog final : public Dog {
public:
    using Dog::Dog;

    void speak() const override {
        std::cout << name_ << " growls fiercely!\n";
    }
    // void speak() const override { }  // ERROR: cannot override final
};

static void demonstrateBasicInheritance() {
    std::cout << "--- Basic Inheritance ---\n";
    Dog buddy{"Buddy", "Labrador"};
    buddy.speak();
    buddy.fetch();
}

static void demonstrateOverriding() {
    std::cout << "\n--- Method Overriding ---\n";
    Cat whiskers{"Whiskers"};
    whiskers.speak();

    GuardDog rex{"Rex", "German Shepherd"};
    rex.speak();
}

static void demonstrateProtectedAccess() {
    std::cout << "\n--- protected Access ---\n";
    std::cout << "Derived classes access protected base members (name_)\n";
    Dog max{"Max", "Beagle"};
    std::cout << "Dog name via public getter: " << max.name() << '\n';
}

static void demonstrateInheritanceTypes() {
    std::cout << "\n--- Inheritance Access Modes ---\n";
    std::cout << "public inheritance:    is-a relationship (Dog is an Animal)\n";
    std::cout << "protected inheritance: rarely used\n";
    std::cout << "private inheritance:   implementation inheritance\n";
}

int main() {
    std::cout << "=== Inheritance ===\n\n";
    demonstrateBasicInheritance();
    demonstrateOverriding();
    demonstrateProtectedAccess();
    demonstrateInheritanceTypes();
    return 0;
}
