/**
 * Demonstrates Encapsulation in Java
 * 
 * Encapsulation: Bundling data and methods together, hiding internal details
 * 
 * Key concepts:
 * - Access modifiers (private, protected, public, default)
 * - Getters and setters
 * - Data validation
 * - Information hiding
 */
public class Encapsulation {
    
    public static void main(String[] args) {
        System.out.println("=== Encapsulation Examples ===\n");
        
        demonstrateBasicEncapsulation();
        demonstrateAccessModifiers();
        demonstrateDataValidation();
        demonstrateReadOnlyWriteOnly();
    }
    
    private static void demonstrateBasicEncapsulation() {
        System.out.println("--- Basic Encapsulation ---");
        
        // Using encapsulated class
        BankAccount account = new BankAccount("123456", "John Doe", 1000.0);
        
        System.out.println("Account Number: " + account.getAccountNumber());
        System.out.println("Account Holder: " + account.getAccountHolder());
        System.out.println("Balance: $" + account.getBalance());
        
        // Cannot directly access private fields
        // account.balance = 5000; // ERROR: balance is private
        
        // Must use public methods
        account.deposit(500);
        System.out.println("After deposit: $" + account.getBalance());
        
        account.withdraw(200);
        System.out.println("After withdrawal: $" + account.getBalance());
        
        System.out.println();
    }
    
    private static void demonstrateAccessModifiers() {
        System.out.println("--- Access Modifiers ---");
        
        Student student = new Student();
        
        // Public - accessible from anywhere
        student.publicField = "Public";
        System.out.println("Public field: " + student.publicField);
        
        // Protected - accessible in package and subclasses
        // student.protectedField = "Protected"; // Accessible in same package
        
        // Default (package-private) - accessible in same package
        // student.defaultField = "Default"; // Accessible in same package
        
        // Private - only accessible within class
        // student.privateField = "Private"; // ERROR
        
        // Use public methods to access private fields
        student.setName("Alice");
        student.setAge(20);
        System.out.println("Student: " + student.getName() + ", Age: " + student.getAge());
        
        System.out.println();
    }
    
    private static void demonstrateDataValidation() {
        System.out.println("--- Data Validation ---");
        
        Person person = new Person();
        
        // Valid data
        person.setAge(25);
        person.setEmail("john@example.com");
        System.out.println("Valid data set successfully");
        
        // Invalid data - validation prevents setting
        person.setAge(-5); // Will be rejected
        person.setEmail("invalid-email"); // Will be rejected
        
        System.out.println("Age: " + person.getAge() + " (invalid value rejected)");
        System.out.println("Email: " + person.getEmail() + " (invalid value rejected)");
        
        System.out.println();
    }
    
    private static void demonstrateReadOnlyWriteOnly() {
        System.out.println("--- Read-Only and Write-Only Properties ---");
        
        // Read-only example
        ReadOnlyExample readOnly = new ReadOnlyExample("Immutable Value");
        System.out.println("Read-only value: " + readOnly.getValue());
        // readOnly.setValue("New"); // ERROR: No setter
        
        // Write-only example (less common)
        WriteOnlyExample writeOnly = new WriteOnlyExample();
        writeOnly.setSecret("Secret Password");
        // System.out.println(writeOnly.getSecret()); // ERROR: No getter
        
        System.out.println();
    }
}

/**
 * Example: Bank Account with encapsulation
 */
class BankAccount {
    // Private fields - cannot be accessed directly
    private String accountNumber;
    private String accountHolder;
    private double balance;
    
    // Constructor
    public BankAccount(String accountNumber, String accountHolder, double initialBalance) {
        this.accountNumber = accountNumber;
        this.accountHolder = accountHolder;
        if (initialBalance >= 0) {
            this.balance = initialBalance;
        } else {
            this.balance = 0;
        }
    }
    
    // Getters - provide read access
    public String getAccountNumber() {
        return accountNumber;
    }
    
    public String getAccountHolder() {
        return accountHolder;
    }
    
    public double getBalance() {
        return balance;
    }
    
    // Setters with validation - provide controlled write access
    public void setAccountHolder(String accountHolder) {
        if (accountHolder != null && !accountHolder.trim().isEmpty()) {
            this.accountHolder = accountHolder;
        }
    }
    
    // Business methods - encapsulate operations
    public void deposit(double amount) {
        if (amount > 0) {
            balance += amount;
            System.out.println("Deposited: $" + amount);
        } else {
            System.out.println("Invalid deposit amount");
        }
    }
    
    public void withdraw(double amount) {
        if (amount > 0 && amount <= balance) {
            balance -= amount;
            System.out.println("Withdrawn: $" + amount);
        } else {
            System.out.println("Invalid withdrawal amount or insufficient funds");
        }
    }
    
    // Private helper method - internal implementation detail
    private void logTransaction(String type, double amount) {
        System.out.println("Transaction: " + type + " $" + amount);
    }
}

/**
 * Example demonstrating access modifiers
 */
class Student {
    // Public - accessible from anywhere
    public String publicField;
    
    // Protected - accessible in package and subclasses
    protected String protectedField;
    
    // Default (package-private) - accessible in same package
    String defaultField;
    
    // Private - only accessible within this class
    private String privateField;
    private String name;
    private int age;
    
    // Getters
    public String getName() {
        return name;
    }
    
    public int getAge() {
        return age;
    }
    
    // Setters
    public void setName(String name) {
        this.name = name;
    }
    
    public void setAge(int age) {
        this.age = age;
    }
}

/**
 * Example with data validation
 */
class Person {
    private String name;
    private int age;
    private String email;
    
    public String getName() {
        return name;
    }
    
    public void setName(String name) {
        if (name != null && name.trim().length() > 0) {
            this.name = name;
        }
    }
    
    public int getAge() {
        return age;
    }
    
    public void setAge(int age) {
        if (age >= 0 && age <= 150) {
            this.age = age;
        } else {
            System.out.println("Invalid age: " + age);
        }
    }
    
    public String getEmail() {
        return email;
    }
    
    public void setEmail(String email) {
        if (email != null && email.contains("@") && email.contains(".")) {
            this.email = email;
        } else {
            System.out.println("Invalid email: " + email);
        }
    }
}

/**
 * Read-only property example
 */
class ReadOnlyExample {
    private final String value; // final makes it immutable
    
    public ReadOnlyExample(String value) {
        this.value = value;
    }
    
    // Only getter, no setter
    public String getValue() {
        return value;
    }
}

/**
 * Write-only property example (rare use case)
 */
class WriteOnlyExample {
    private String secret;
    
    // Only setter, no getter
    public void setSecret(String secret) {
        this.secret = secret;
        // Process secret without exposing it
        System.out.println("Secret has been set and processed");
    }
}

/**
 * Example: Temperature converter with encapsulation
 */
class Temperature {
    private double celsius;
    
    public Temperature(double celsius) {
        this.celsius = celsius;
    }
    
    public double getCelsius() {
        return celsius;
    }
    
    public void setCelsius(double celsius) {
        this.celsius = celsius;
    }
    
    // Encapsulated conversion logic
    public double getFahrenheit() {
        return (celsius * 9/5) + 32;
    }
    
    public double getKelvin() {
        return celsius + 273.15;
    }
}

/**
 * Key Points:
 * 
 * 1. Encapsulation bundles data and methods together
 * 2. Private fields prevent direct access
 * 3. Getters provide read access
 * 4. Setters provide controlled write access with validation
 * 5. Business logic is encapsulated in methods
 * 6. Internal implementation can be changed without affecting clients
 * 7. Access modifiers control visibility:
 *    - private: Only within class
 *    - default: Within package
 *    - protected: Within package and subclasses
 *    - public: Everywhere
 */

