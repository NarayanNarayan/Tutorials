/*
 * Bulkhead Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate resources so failure in one pool does not exhaust all resources.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Pool { public string Name; public int Limit, InUse;
    public bool Acquire(){ if(InUse>=Limit){ Console.WriteLine($"[Bulkhead] {Name} full"); return false; }
        InUse++; Console.WriteLine($"[Bulkhead] {Name} acquired"); return true; } }
static void Run(){ var p=new Pool{Name="critical",Limit=2}; p.Acquire(); p.Acquire(); p.Acquire(); }
Console.WriteLine("=== Bulkhead Demo ===");
Run();
Console.WriteLine("=== Done ===");
