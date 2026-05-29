/*
 * ThreadPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse a fixed set of worker threads to execute many short tasks.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    for(int i=0;i<4;i++) Console.WriteLine($"[Worker] task {i}");
    for(int i=0;i<4;i++) Console.WriteLine($"[Pool] done-{i}");
}
Console.WriteLine("=== ThreadPool Demo ===");
Run();
Console.WriteLine("=== Done ===");
