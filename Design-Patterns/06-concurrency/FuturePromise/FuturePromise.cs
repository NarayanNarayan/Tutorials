/*
 * FuturePromise Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Represent a result that will be available asynchronously.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static async Task RunAsync(){
    var t=Task.Run(()=>{ Console.WriteLine("[Async] computed"); return "data"; });
    Console.WriteLine($"[Promise] resolved: {await t}");
}
static void Run(){ RunAsync().GetAwaiter().GetResult(); }
Console.WriteLine("=== FuturePromise Demo ===");
Run();
Console.WriteLine("=== Done ===");
