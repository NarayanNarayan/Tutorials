/*
 * ContainerPresentational Pattern (08-frontend)
 * Theme: UI state and data flow
 * Split components into smart (data/logic) and dumb (render-only) parts.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[Container] fetched users");
    Console.WriteLine("[Presentational] users=Ada,Lin");
}
Console.WriteLine("=== ContainerPresentational Demo ===");
Run();
Console.WriteLine("=== Done ===");
