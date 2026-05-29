/*
 * HalfSyncHalfAsync Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Sync layer accepts requests; async layer processes them to simplify programming model.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[Sync] enqueue event-1");
    Console.WriteLine("[Async] handle event-1");
}
Console.WriteLine("=== HalfSyncHalfAsync Demo ===");
Run();
Console.WriteLine("=== Done ===");
