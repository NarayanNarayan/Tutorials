/*
 * StranglerFig Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Incrementally replace legacy system by routing traffic to new implementation.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Router { public void Handle(string req, bool useNew)=>Console.WriteLine($"[Strangler] {req} -> {(useNew?"NEW":"LEGACY")}"); }
static void Run(){ var r=new Router(); r.Handle("/checkout",false); r.Handle("/checkout",true); }
Console.WriteLine("=== StranglerFig Demo ===");
Run();
Console.WriteLine("=== Done ===");
