/*
 * Reactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Demultiplex events synchronously and dispatch to handlers (reactive event loop).
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[Reactor] demux read");
    Console.WriteLine("[Handler] socket readable");
}
Console.WriteLine("=== Reactor Demo ===");
Run();
Console.WriteLine("=== Done ===");
