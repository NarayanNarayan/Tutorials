/**
 * Demonstrates Inheritance in Java
 * 
 * Inheritance allows:
 * - Code reuse
 * - Creating hierarchical relationships
 * - Method overriding
 * - Polymorphism
 * 
 * Key concepts:
 * - extends keyword
 * - super keyword
 * - Method overriding
 * - Constructor chaining
 * - Access modifiers in inheritance
 */
public class Inheritance {
    
    public static void main(String[] args) {
        System.out.println("=== Inheritance Examples ===\n");
        
        demonstrateBasicInheritance();
        demonstrateMethodOverriding();
        demonstrateConstructorChaining();
        demonstrateAccessModifiers();
        demonstrateMultiLevelInheritance();
    }
    
    private static void demonstrateBasicInheritance() {
        System.out.println("--- Basic Inheritance ---");
        
        // Parent class object
        Animal animal = new Animal("Generic Animal");
        animal.eat();
        animal.sleep();
        
        // Child class object
        Dog dog = new Dog("Buddy", "Golden Retriever");
        dog.eat(); // Inherited method
        dog.sleep(); // Inherited method
        dog.bark(); // Own method
        
        System.out.println();
    }
    
    private static void demonstrateMethodOverriding() {
        System.out.println("--- Method Overriding ---");
        
        Animal animal = new Animal("Animal");
        Dog dog = new Dog("Max", "Labrador");
        Cat cat = new Cat("Whiskers", "Persian");
        
        animal.makeSound();
        dog.makeSound(); // Overridden method
        cat.makeSound(); // Overridden method
        
        System.out.println();
    }
    
    private static void demonstrateConstructorChaining() {
        System.out.println("--- Constructor Chaining ---");
        
        Dog dog = new Dog("Rex", "German Shepherd");
        System.out.println("Dog created: " + dog.getName() + ", Breed: " + dog.getBreed());
        
        System.out.println();
    }
    
    private static void demonstrateAccessModifiers() {
        System.out.println("--- Access Modifiers in Inheritance ---");
        
        Dog dog = new Dog("Lucky", "Beagle");
        // dog.privateField; // ERROR: Cannot access private field
        System.out.println("Public field: " + dog.publicField);
        System.out.println("Protected field: " + dog.getProtectedField());
        
        System.out.println();
    }
    
    private static void demonstrateMultiLevelInheritance() {
        System.out.println("--- Multi-level Inheritance ---");
        
        Puppy puppy = new Puppy("Tiny", "Poodle", 2);
        puppy.eat(); // From Animal
        puppy.sleep(); // From Animal
        puppy.bark(); // From Dog
        puppy.play(); // From Puppy
        
        System.out.println();
    }
}

/**
 * Parent class (Superclass)
 */
class Animal {
    protected String name; // Protected: accessible in subclasses
    
    public Animal(String name) {
        this.name = name;
        System.out.println("Animal constructor called");
    }
    
    public void eat() {
        System.out.println(name + " is eating");
    }
    
    public void sleep() {
        System.out.println(name + " is sleeping");
    }
    
    public void makeSound() {
        System.out.println(name + " makes a sound");
    }
    
    public String getName() {
        return name;
    }
}

/**
 * Child class (Subclass) - Single Inheritance
 */
class Dog extends Animal {
    private String breed;
    public String publicField = "Public field in Dog";
    private String privateField = "Private field";
    
    public Dog(String name, String breed) {
        super(name); // Call parent constructor - must be first statement
        this.breed = breed;
        System.out.println("Dog constructor called");
    }
    
    // Method overriding - same signature as parent
    @Override
    public void makeSound() {
        System.out.println(name + " barks: Woof! Woof!");
    }
    
    // Own method - not in parent
    public void bark() {
        System.out.println(name + " is barking");
    }
    
    public String getBreed() {
        return breed;
    }
    
    // Accessing protected field from parent
    public String getProtectedField() {
        return "Protected field accessible: " + name;
    }
    
    // Cannot override - parent method is final
    // @Override
    // public void eat() { } // ERROR if eat() is final in Animal
}

/**
 * Another child class
 */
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
    
    // Own method
    public void scratch() {
        System.out.println(name + " is scratching");
    }
    
    public String getBreed() {
        return breed;
    }
}

/**
 * Multi-level inheritance
 */
class Puppy extends Dog {
    private int age;
    
    public Puppy(String name, String breed, int age) {
        super(name, breed); // Call Dog constructor
        this.age = age;
        System.out.println("Puppy constructor called");
    }
    
    public void play() {
        System.out.println(name + " (age " + age + ") is playing");
    }
    
    @Override
    public void bark() {
        System.out.println(name + " barks softly: Yip! Yip!");
    }
}

/**
 * Example: Shape hierarchy
 */
class Shape {
    protected String color;
    
    public Shape(String color) {
        this.color = color;
    }
    
    public double calculateArea() {
        return 0; // Default implementation
    }
    
    public void display() {
        System.out.println("Shape color: " + color);
    }
}

class Circle extends Shape {
    private double radius;
    
    public Circle(String color, double radius) {
        super(color);
        this.radius = radius;
    }
    
    @Override
    public double calculateArea() {
        return Math.PI * radius * radius;
    }
    
    @Override
    public void display() {
        System.out.println("Circle - Color: " + color + ", Radius: " + radius);
    }
}

class Rectangle extends Shape {
    private double width;
    private double height;
    
    public Rectangle(String color, double width, double height) {
        super(color);
        this.width = width;
        this.height = height;
    }
    
    @Override
    public double calculateArea() {
        return width * height;
    }
    
    @Override
    public void display() {
        System.out.println("Rectangle - Color: " + color + 
                         ", Width: " + width + ", Height: " + height);
    }
}

/**
 * Key Points:
 * 
 * 1. Java supports single inheritance (one parent class)
 * 2. Use 'extends' keyword to inherit
 * 3. 'super' refers to parent class
 * 4. Constructor must call parent constructor first
 * 5. Protected members are accessible in subclasses
 * 6. Method overriding requires @Override annotation
 * 7. final classes cannot be extended
 * 8. final methods cannot be overridden
 * 9. All classes inherit from Object class
 */

