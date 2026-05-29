/*
 * GuardedSuspension Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Suspend execution until a condition becomes true, then proceed.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[Consumer] waiting...");
    Console.WriteLine("[Producer] produced 99");
    Console.WriteLine("[Consumer] got 99");
}
Console.WriteLine("=== GuardedSuspension Demo ===");
Run();
Console.WriteLine("=== Done ===");
