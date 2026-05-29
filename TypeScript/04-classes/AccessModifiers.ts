/**
 * Demonstrates Access Modifiers in TypeScript
 *
 * Key concepts:
 * - public (default)
 * - private — accessible only within the class
 * - protected — accessible in class and subclasses
 * - readonly — cannot be reassigned after initialization
 */

class BankAccount {
  public readonly accountNumber: string;
  private balance: number;
  protected owner: string;

  constructor(accountNumber: string, owner: string, initialBalance: number) {
    this.accountNumber = accountNumber;
    this.owner = owner;
    this.balance = initialBalance;
  }

  public deposit(amount: number): void {
    if (amount <= 0) throw new Error("Amount must be positive");
    this.balance += amount;
  }

  public getBalance(): number {
    return this.balance;
  }

  private validateAmount(amount: number): boolean {
    return amount > 0 && amount <= this.balance;
  }

  public withdraw(amount: number): boolean {
    if (!this.validateAmount(amount)) return false;
    this.balance -= amount;
    return true;
  }
}

class SavingsAccount extends BankAccount {
  constructor(accountNumber: string, owner: string, balance: number) {
    super(accountNumber, owner, balance);
  }

  getOwnerName(): string {
    return this.owner; // protected — accessible in subclass
  }
}

function demonstrateAccessModifiers(): void {
  console.log("--- Access Modifiers ---");

  const account = new BankAccount("ACC-001", "Alice", 1000);
  account.deposit(500);
  console.log(`Balance: $${account.getBalance()}`);
  console.log(`Withdraw $200: ${account.withdraw(200)}`);
  console.log(`Balance after withdraw: $${account.getBalance()}`);

  const savings = new SavingsAccount("SAV-001", "Bob", 5000);
  console.log(`Savings owner: ${savings.getOwnerName()}`);
  console.log();
}

function main(): void {
  console.log("=== Access Modifiers ===\n");
  demonstrateAccessModifiers();
}

main();
