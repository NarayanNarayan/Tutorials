/**
 * Demonstrates Abstraction in Java
 * 
 * Abstraction: Hiding implementation details, showing only essential features
 * 
 * Achieved through:
 * 1. Abstract classes
 * 2. Abstract methods
 * 3. Interfaces (covered in Interfaces.java)
 * 
 * Key concepts:
 * - abstract keyword
 * - Abstract classes cannot be instantiated
 * - Abstract methods must be implemented by subclasses
 * - Abstract classes can have concrete methods
 */
public class Abstraction {
    
    public static void main(String[] args) {
        System.out.println("=== Abstraction Examples ===\n");
        
        demonstrateAbstractClass();
        demonstrateAbstractMethods();
        demonstrateConcreteMethodsInAbstractClass();
        demonstrateAbstractClassVsInterface();
    }
    
    private static void demonstrateAbstractClass() {
        System.out.println("--- Abstract Class ---");
        
        // Cannot instantiate abstract class
        // Shape shape = new Shape(); // ERROR: Cannot instantiate abstract class
        
        // Can create concrete subclasses
        Circle circle = new Circle(5.0);
        Rectangle rectangle = new Rectangle(4.0, 6.0);
        Triangle triangle = new Triangle(3.0, 4.0, 5.0);
        
        // Use abstract class reference
        Shape[] shapes = {circle, rectangle, triangle};
        
        for (Shape shape : shapes) {
            shape.display();
            System.out.println("Area: " + shape.calculateArea());
            System.out.println("Perimeter: " + shape.calculatePerimeter());
            System.out.println();
        }
    }
    
    private static void demonstrateAbstractMethods() {
        System.out.println("--- Abstract Methods ---");
        
        Animal dog = new Dog("Buddy");
        Animal cat = new Cat("Whiskers");
        
        dog.makeSound(); // Each implements differently
        cat.makeSound();
        
        dog.sleep(); // Concrete method from abstract class
        cat.sleep();
        
        System.out.println();
    }
    
    private static void demonstrateConcreteMethodsInAbstractClass() {
        System.out.println("--- Concrete Methods in Abstract Class ---");
        
        Vehicle car = new Car("Toyota", "Camry");
        Vehicle motorcycle = new Motorcycle("Honda", "CBR");
        
        car.start(); // Concrete method
        car.accelerate(); // Abstract method - implemented differently
        car.stop(); // Concrete method
        
        System.out.println();
        
        motorcycle.start();
        motorcycle.accelerate(); // Different implementation
        motorcycle.stop();
        
        System.out.println();
    }
    
    private static void demonstrateAbstractClassVsInterface() {
        System.out.println("--- Abstract Class vs Interface ---");
        
        System.out.println("Abstract Class:");
        System.out.println("- Can have instance variables");
        System.out.println("- Can have constructors");
        System.out.println("- Can have concrete methods");
        System.out.println("- Can have abstract methods");
        System.out.println("- Single inheritance");
        
        System.out.println("\nInterface:");
        System.out.println("- Only constants (public static final)");
        System.out.println("- No constructors");
        System.out.println("- Can have default/static methods (Java 8+)");
        System.out.println("- Multiple inheritance");
        
        System.out.println();
    }
}

/**
 * Abstract class - cannot be instantiated
 */
abstract class Shape {
    protected String color;
    
    // Constructor - abstract classes can have constructors
    public Shape(String color) {
        this.color = color;
    }
    
    // Abstract method - must be implemented by subclasses
    public abstract double calculateArea();
    
    // Abstract method
    public abstract double calculatePerimeter();
    
    // Concrete method - can be used by all subclasses
    public void display() {
        System.out.println("Shape color: " + color);
    }
    
    // Concrete method
    public String getColor() {
        return color;
    }
    
    public void setColor(String color) {
        this.color = color;
    }
}

/**
 * Concrete class extending abstract class
 * Must implement all abstract methods
 */
class Circle extends Shape {
    private double radius;
    
    public Circle(double radius) {
        super("Red"); // Call abstract class constructor
        this.radius = radius;
    }
    
    @Override
    public double calculateArea() {
        return Math.PI * radius * radius;
    }
    
    @Override
    public double calculatePerimeter() {
        return 2 * Math.PI * radius;
    }
    
    @Override
    public void display() {
        System.out.println("Circle - Color: " + color + ", Radius: " + radius);
    }
}

class Rectangle extends Shape {
    private double width;
    private double height;
    
    public Rectangle(double width, double height) {
        super("Blue");
        this.width = width;
        this.height = height;
    }
    
    @Override
    public double calculateArea() {
        return width * height;
    }
    
    @Override
    public double calculatePerimeter() {
        return 2 * (width + height);
    }
    
    @Override
    public void display() {
        System.out.println("Rectangle - Color: " + color + 
                         ", Width: " + width + ", Height: " + height);
    }
}

class Triangle extends Shape {
    private double side1, side2, side3;
    
    public Triangle(double side1, double side2, double side3) {
        super("Green");
        this.side1 = side1;
        this.side2 = side2;
        this.side3 = side3;
    }
    
    @Override
    public double calculateArea() {
        // Heron's formula
        double s = (side1 + side2 + side3) / 2;
        return Math.sqrt(s * (s - side1) * (s - side2) * (s - side3));
    }
    
    @Override
    public double calculatePerimeter() {
        return side1 + side2 + side3;
    }
    
    @Override
    public void display() {
        System.out.println("Triangle - Color: " + color + 
                         ", Sides: " + side1 + ", " + side2 + ", " + side3);
    }
}

/**
 * Abstract class with abstract and concrete methods
 */
abstract class Animal {
    protected String name;
    
    public Animal(String name) {
        this.name = name;
    }
    
    // Abstract method - must be implemented
    public abstract void makeSound();
    
    // Concrete method - shared implementation
    public void sleep() {
        System.out.println(name + " is sleeping");
    }
    
    // Concrete method
    public void eat() {
        System.out.println(name + " is eating");
    }
    
    public String getName() {
        return name;
    }
}

class Dog extends Animal {
    public Dog(String name) {
        super(name);
    }
    
    @Override
    public void makeSound() {
        System.out.println(name + " barks: Woof! Woof!");
    }
}

class Cat extends Animal {
    public Cat(String name) {
        super(name);
    }
    
    @Override
    public void makeSound() {
        System.out.println(name + " meows: Meow! Meow!");
    }
}

/**
 * Abstract class example: Vehicle
 */
abstract class Vehicle {
    protected String brand;
    protected String model;
    
    public Vehicle(String brand, String model) {
        this.brand = brand;
        this.model = model;
    }
    
    // Concrete method
    public void start() {
        System.out.println(brand + " " + model + " started");
    }
    
    // Abstract method - each vehicle accelerates differently
    public abstract void accelerate();
    
    // Concrete method
    public void stop() {
        System.out.println(brand + " " + model + " stopped");
    }
    
    public String getBrand() {
        return brand;
    }
    
    public String getModel() {
        return model;
    }
}

class Car extends Vehicle {
    public Car(String brand, String model) {
        super(brand, model);
    }
    
    @Override
    public void accelerate() {
        System.out.println(brand + " " + model + " accelerates smoothly");
    }
}

class Motorcycle extends Vehicle {
    public Motorcycle(String brand, String model) {
        super(brand, model);
    }
    
    @Override
    public void accelerate() {
        System.out.println(brand + " " + model + " accelerates quickly");
    }
}

/**
 * Key Points:
 * 
 * 1. Abstract classes cannot be instantiated
 * 2. Abstract methods have no body, must be implemented by subclasses
 * 3. Abstract classes can have both abstract and concrete methods
 * 4. Abstract classes can have constructors, instance variables
 * 5. If a class has even one abstract method, the class must be abstract
 * 6. Concrete subclasses must implement all abstract methods
 * 7. Abstract classes provide partial implementation
 * 8. Use abstract classes when you want to share code among related classes
 */

