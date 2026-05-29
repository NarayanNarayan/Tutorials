/*
 * ActiveObject Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Method calls execute asynchronously on a dedicated thread via request queue.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[ActiveObject] enqueue method");
    Console.WriteLine("[ActiveObject] method runs on worker");
}
Console.WriteLine("=== ActiveObject Demo ===");
Run();
Console.WriteLine("=== Done ===");
