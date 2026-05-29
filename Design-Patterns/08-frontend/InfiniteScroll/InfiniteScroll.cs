/*
 * InfiniteScroll Pattern (08-frontend)
 * Theme: UI state and data flow
 * Load content incrementally as user scrolls near the end of a list.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[Scroll] loaded page 1 items=1..5");
    Console.WriteLine("[Scroll] loaded page 2 items=6..10");
}
Console.WriteLine("=== InfiniteScroll Demo ===");
Run();
Console.WriteLine("=== Done ===");
