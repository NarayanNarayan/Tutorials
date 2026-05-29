/*
 * TransactionScript Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Organize business logic as procedural scripts, one procedure per use case.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class ProcessOrderScript {
    public static void Run(int orderId, double amount){
        Console.WriteLine($"[TransactionScript] validate order {orderId}");
        Console.WriteLine($"[TransactionScript] charge ${amount}");
        Console.WriteLine("[TransactionScript] send confirmation");
    }
}
static void Run(){ ProcessOrderScript.Run(99, 120.50); }
Console.WriteLine("=== TransactionScript Demo ===");
Run();
Console.WriteLine("=== Done ===");
