/*
 * InversionOfControl Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Framework controls flow and calls application code via hooks/callbacks.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[IoC] framework starting");
    Console.WriteLine("[Plugin] audit hook");
}
Console.WriteLine("=== InversionOfControl Demo ===");
Run();
Console.WriteLine("=== Done ===");
