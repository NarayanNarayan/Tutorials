/**
 * Demonstrates Polymorphism in Java
 * 
 * Polymorphism: "One interface, multiple implementations"
 * 
 * Types:
 * 1. Runtime Polymorphism (Dynamic Binding) - Method overriding
 * 2. Compile-time Polymorphism (Static Binding) - Method overloading
 * 
 * Key concepts:
 * - Method overriding
 * - Method overloading
 * - Upcasting and downcasting
 * - instanceof operator
 */
public class Polymorphism {
    
    public static void main(String[] args) {
        System.out.println("=== Polymorphism Examples ===\n");
        
        demonstrateRuntimePolymorphism();
        demonstrateCompileTimePolymorphism();
        demonstrateUpcasting();
        demonstrateDowncasting();
        demonstrateInstanceof();
    }
    
    /**
     * Runtime Polymorphism - Method Overriding
     * Decision made at runtime based on actual object type
     */
    private static void demonstrateRuntimePolymorphism() {
        System.out.println("--- Runtime Polymorphism (Method Overriding) ---");
        
        // Parent reference, child objects
        Animal animal1 = new Animal("Generic");
        Animal animal2 = new Dog("Buddy", "Labrador");
        Animal animal3 = new Cat("Whiskers", "Persian");
        Animal animal4 = new Bird("Tweety", "Canary");
        
        // Same method call, different behaviors
        animal1.makeSound(); // Animal's makeSound
        animal2.makeSound(); // Dog's makeSound (overridden)
        animal3.makeSound(); // Cat's makeSound (overridden)
        animal4.makeSound(); // Bird's makeSound (overridden)
        
        System.out.println();
    }
    
    /**
     * Compile-time Polymorphism - Method Overloading
     * Decision made at compile time based on method signature
     */
    private static void demonstrateCompileTimePolymorphism() {
        System.out.println("--- Compile-time Polymorphism (Method Overloading) ---");
        
        Calculator calc = new Calculator();
        
        // Different method calls based on parameters
        System.out.println("add(5, 3) = " + calc.add(5, 3));
        System.out.println("add(5.5, 3.2) = " + calc.add(5.5, 3.2));
        System.out.println("add(5, 3, 2) = " + calc.add(5, 3, 2));
        System.out.println("add(\"Hello\", \" World\") = " + calc.add("Hello", " World"));
        
        System.out.println();
    }
    
    /**
     * Upcasting: child reference assigned to parent type (implicit, safe)
     */
    private static void demonstrateUpcasting() {
        System.out.println("--- Upcasting ---");
        
        // Child object stored in parent reference (implicit upcast)
        Animal animal = new Dog("Max", "German Shepherd");
        animal.makeSound(); // Runtime: Dog's overridden makeSound()
        
        // Parent reference only exposes Animal API — not bark()
        // animal.bark(); // COMPILE ERROR: bark() is not in Animal
        
        Shape shape = new Circle(4.0);
        shape.draw(); // Runtime: Circle's draw()
        
        System.out.println();
    }
    
    /**
     * Downcasting: parent reference cast back to child type (explicit)
     */
    private static void demonstrateDowncasting() {
        System.out.println("--- Downcasting ---");
        
        // 1. Access child-only methods after upcast
        Animal pet = new Dog("Rex", "Bulldog");
        pet.makeSound();
        
        if (pet instanceof Dog) {
            Dog rex = (Dog) pet; // explicit downcast
            rex.bark();
        }
        
        // 2. Wrong runtime type — always check before casting
        Animal kitty = new Cat("Mittens", "Persian");
        if (kitty instanceof Dog) {
            ((Dog) kitty).bark(); // never runs for a Cat
        } else {
            System.out.println("Cannot cast Cat to Dog — different runtime type");
        }
        
        if (kitty instanceof Cat) {
            Cat mittens = (Cat) kitty;
            mittens.scratch();
        }
        
        // 3. Downcasting in a polymorphic collection
        Animal[] animals = {
            new Dog("Buddy", "Labrador"),
            new Cat("Whiskers", "Persian")
        };
        
        for (Animal a : animals) {
            if (a instanceof Dog dog) {
                dog.bark();
            } else if (a instanceof Cat cat) {
                cat.scratch();
            }
        }
        
        // 4. Shape hierarchy: parent ref → child type for subtype data
        Shape shape = new Circle(5.0);
        System.out.println("Generic area(): " + shape.area());
        
        if (shape instanceof Circle circle) {
            System.out.println("Radius after downcast: " + circle.getRadius());
            circle.draw();
        }
        
        // Unsafe without check: ClassCastException at runtime
        // Shape squareRef = new Square(3.0);
        // Circle bad = (Circle) squareRef; // throws ClassCastException
        
        System.out.println();
    }
    
    /**
     * instanceof operator
     */
    private static void demonstrateInstanceof() {
        System.out.println("--- instanceof Operator ---");
        
        Animal[] animals = {
            new Dog("Rex", "Bulldog"),
            new Cat("Fluffy", "Siamese"),
            new Bird("Polly", "Parrot"),
            new Animal("Generic")
        };
        
        for (Animal animal : animals) {
            System.out.print(animal.getName() + " is ");
            
            if (animal instanceof Dog) {
                System.out.println("a Dog");
                ((Dog) animal).bark();
            } else if (animal instanceof Cat) {
                System.out.println("a Cat");
                ((Cat) animal).scratch();
            } else if (animal instanceof Bird) {
                System.out.println("a Bird");
                ((Bird) animal).fly();
            } else {
                System.out.println("a generic Animal");
            }
        }
        
        System.out.println();
    }
}

/**
 * Base class for runtime polymorphism example
 */
class Animal {
    protected String name;
    
    public Animal(String name) {
        this.name = name;
    }
    
    public void makeSound() {
        System.out.println(name + " makes a generic sound");
    }
    
    public String getName() {
        return name;
    }
}

class Dog extends Animal {
    private String breed;
    
    public Dog(String name, String breed) {
        super(name);
        this.breed = breed;
    }
    
    @Override
    public void makeSound() {
        System.out.println(name + " barks: Woof! Woof!");
    }
    
    public void bark() {
        System.out.println(name + " is barking");
    }
}

class Cat extends Animal {
    private String breed;
    
    public Cat(String name, String breed) {
        super(name);
        this.breed = breed;
    }
    
    @Override
    public void makeSound() {
        System.out.println(name + " meows: Meow! Meow!");
    }
    
    public void scratch() {
        System.out.println(name + " is scratching");
    }
}

class Bird extends Animal {
    private String species;
    
    public Bird(String name, String species) {
        super(name);
        this.species = species;
    }
    
    @Override
    public void makeSound() {
        System.out.println(name + " chirps: Tweet! Tweet!");
    }
    
    public void fly() {
        System.out.println(name + " is flying");
    }
}

/**
 * Class demonstrating compile-time polymorphism (method overloading)
 */
class Calculator {
    // Overloaded methods - same name, different parameters
    
    public int add(int a, int b) {
        System.out.println("Adding two integers");
        return a + b;
    }
    
    public double add(double a, double b) {
        System.out.println("Adding two doubles");
        return a + b;
    }
    
    public int add(int a, int b, int c) {
        System.out.println("Adding three integers");
        return a + b + c;
    }
    
    public String add(String a, String b) {
        System.out.println("Concatenating two strings");
        return a + b;
    }
    
    // Cannot overload based on return type alone
    // public double add(int a, int b) { } // ERROR
}

/**
 * Example: Shape polymorphism
 */
class Shape {
    public void draw() {
        System.out.println("Drawing a shape");
    }
    
    public double area() {
        return 0;
    }
}

class Circle extends Shape {
    private double radius;
    
    public Circle(double radius) {
        this.radius = radius;
    }
    
    @Override
    public void draw() {
        System.out.println("Drawing a circle with radius " + radius);
    }
    
    @Override
    public double area() {
        return Math.PI * radius * radius;
    }
    
    public double getRadius() {
        return radius;
    }
}

class Square extends Shape {
    private double side;
    
    public Square(double side) {
        this.side = side;
    }
    
    @Override
    public void draw() {
        System.out.println("Drawing a square with side " + side);
    }
    
    @Override
    public double area() {
        return side * side;
    }
}

/**
 * Key Points:
 * 
 * Runtime Polymorphism:
 * - Achieved through method overriding
 * - Decision made at runtime
 * - Requires inheritance
 * - Parent reference can hold child objects
 * 
 * Compile-time Polymorphism:
 * - Achieved through method overloading
 * - Decision made at compile time
 * - Same method name, different parameters
 * - Can be in same class or different classes
 * 
 * Upcasting:
 * - Child object assigned to parent reference
 * - Implicit and safe
 * - Can access overridden methods
 * 
 * Downcasting:
 * - Parent reference cast to child type: Child c = (Child) parentRef;
 * - Explicit cast; use instanceof (or pattern matching) first
 * - Needed to call methods/fields only on the child class
 * - Wrong runtime type causes ClassCastException
 */

