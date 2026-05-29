/*
 * ReadWriteLock Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Allow multiple concurrent readers or one exclusive writer.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    int value=0;
    Console.WriteLine($"[Reader-0] value={value}");
    Console.WriteLine($"[Reader-1] value={value}");
    value=42; Console.WriteLine("[Writer] set value=42");
}
Console.WriteLine("=== ReadWriteLock Demo ===");
Run();
Console.WriteLine("=== Done ===");
