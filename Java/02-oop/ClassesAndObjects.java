/**
 * Demonstrates Classes and Objects in Java
 * 
 * Class: Blueprint for creating objects
 * Object: Instance of a class
 * 
 * Key concepts:
 * - Class declaration
 * - Instance variables (fields)
 * - Methods
 * - Constructors
 * - Object creation
 * - this keyword
 */
public class ClassesAndObjects {
    
    // Instance variables (fields)
    private String name;
    private int age;
    private String email;
    
    // Default constructor (no-args)
    public ClassesAndObjects() {
        this.name = "Unknown";
        this.age = 0;
        this.email = "unknown@example.com";
    }
    
    // Parameterized constructor
    public ClassesAndObjects(String name, int age, String email) {
        this.name = name; // 'this' refers to current object
        this.age = age;
        this.email = email;
    }
    
    // Constructor chaining
    public ClassesAndObjects(String name) {
        this(name, 0, "unknown@example.com"); // Calls another constructor
    }
    
    // Getter methods
    public String getName() {
        return name;
    }
    
    public int getAge() {
        return age;
    }
    
    public String getEmail() {
        return email;
    }
    
    // Setter methods
    public void setName(String name) {
        this.name = name;
    }
    
    public void setAge(int age) {
        if (age >= 0) { // Validation
            this.age = age;
        }
    }
    
    public void setEmail(String email) {
        this.email = email;
    }
    
    // Instance method
    public void displayInfo() {
        System.out.println("Name: " + name);
        System.out.println("Age: " + age);
        System.out.println("Email: " + email);
    }
    
    // Method with return value
    public boolean isAdult() {
        return age >= 18;
    }
    
    // Method with parameters
    public void updateInfo(String newName, int newAge) {
        this.name = newName;
        if (newAge >= 0) {
            this.age = newAge;
        }
    }
    
    // toString method (inherited from Object class, overridden here)
    @Override
    public String toString() {
        return "ClassesAndObjects{name='" + name + "', age=" + age + 
               ", email='" + email + "'}";
    }
    
    // equals method (inherited from Object class, overridden here)
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        
        ClassesAndObjects that = (ClassesAndObjects) obj;
        return age == that.age &&
               name.equals(that.name) &&
               email.equals(that.email);
    }
    
    // hashCode method (should be overridden when equals is overridden)
    @Override
    public int hashCode() {
        return name.hashCode() * 31 + age * 31 + email.hashCode();
    }
    
    public static void main(String[] args) {
        System.out.println("=== Classes and Objects Examples ===\n");
        
        // Creating objects using different constructors
        System.out.println("--- Creating Objects ---");
        
        // Using default constructor
        ClassesAndObjects obj1 = new ClassesAndObjects();
        System.out.println("Object 1 (default):");
        obj1.displayInfo();
        
        // Using parameterized constructor
        ClassesAndObjects obj2 = new ClassesAndObjects("John Doe", 25, "john@example.com");
        System.out.println("\nObject 2 (parameterized):");
        obj2.displayInfo();
        
        // Using constructor with one parameter
        ClassesAndObjects obj3 = new ClassesAndObjects("Jane Smith");
        System.out.println("\nObject 3 (chained constructor):");
        obj3.displayInfo();
        
        // Modifying object state
        System.out.println("\n--- Modifying Object State ---");
        obj3.setAge(30);
        obj3.setEmail("jane@example.com");
        obj3.displayInfo();
        
        // Using methods
        System.out.println("\n--- Using Methods ---");
        System.out.println("Is obj2 an adult? " + obj2.isAdult());
        System.out.println("Is obj1 an adult? " + obj1.isAdult());
        
        // toString method
        System.out.println("\n--- toString Method ---");
        System.out.println(obj2.toString());
        System.out.println(obj2); // toString is called automatically
        
        // equals method
        System.out.println("\n--- equals Method ---");
        ClassesAndObjects obj4 = new ClassesAndObjects("John Doe", 25, "john@example.com");
        System.out.println("obj2 equals obj4? " + obj2.equals(obj4));
        System.out.println("obj2 == obj4? " + (obj2 == obj4)); // Different references
        
        // Object references
        System.out.println("\n--- Object References ---");
        ClassesAndObjects obj5 = obj2; // Both reference same object
        obj5.setName("Modified Name");
        System.out.println("obj2 name after modifying obj5: " + obj2.getName());
    }
}

/**
 * Example: Car class demonstrating class structure
 */
class Car {
    // Instance variables
    private String brand;
    private String model;
    private int year;
    private double price;
    private boolean isRunning;
    
    // Constructor
    public Car(String brand, String model, int year, double price) {
        this.brand = brand;
        this.model = model;
        this.year = year;
        this.price = price;
        this.isRunning = false;
    }
    
    // Methods
    public void start() {
        if (!isRunning) {
            isRunning = true;
            System.out.println(brand + " " + model + " started");
        } else {
            System.out.println("Car is already running");
        }
    }
    
    public void stop() {
        if (isRunning) {
            isRunning = false;
            System.out.println(brand + " " + model + " stopped");
        } else {
            System.out.println("Car is already stopped");
        }
    }
    
    public void accelerate() {
        if (isRunning) {
            System.out.println(brand + " " + model + " is accelerating");
        } else {
            System.out.println("Start the car first");
        }
    }
    
    // Getters
    public String getBrand() { return brand; }
    public String getModel() { return model; }
    public int getYear() { return year; }
    public double getPrice() { return price; }
    public boolean isRunning() { return isRunning; }
    
    @Override
    public String toString() {
        return year + " " + brand + " " + model + " - $" + price;
    }
    
    public static void main(String[] args) {
        Car myCar = new Car("Toyota", "Camry", 2023, 30000.0);
        System.out.println(myCar);
        myCar.start();
        myCar.accelerate();
        myCar.stop();
    }
}

/**
 * Key Points:
 * 
 * 1. Class is a template, object is an instance
 * 2. Objects are created using 'new' keyword
 * 3. Constructor initializes object state
 * 4. 'this' refers to current object instance
 * 5. Instance variables store object state
 * 6. Methods define object behavior
 * 7. Objects are passed by reference in Java
 * 8. Every class implicitly extends Object class
 */

