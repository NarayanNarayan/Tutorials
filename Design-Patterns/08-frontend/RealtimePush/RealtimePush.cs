/*
 * RealtimePush Pattern (08-frontend)
 * Theme: UI state and data flow
 * Server pushes updates to clients without polling.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    var e=new{type="price_update",value=42.5};
    Console.WriteLine($"[Stream] push {e}");
    Console.WriteLine("[Client] SSE received price_update");
}
Console.WriteLine("=== RealtimePush Demo ===");
Run();
Console.WriteLine("=== Done ===");
