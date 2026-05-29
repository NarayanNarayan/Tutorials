/*
 * EventSourcing Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Persist state as a sequence of events rather than current snapshot only.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class Account {
    public static double Rebuild(IEnumerable<(string kind,double amt)> events){
        double bal=0; foreach(var (k,a) in events) bal+=k=="Deposited"?a:-a;
        Console.WriteLine($"[EventSourcing] balance={bal}"); return bal; }
}
static void Run(){
    var log=new[]{("Deposited",100.0),("Withdrawn",30.0)};
    foreach(var e in log) Console.WriteLine($"[Store] append {e.kind}");
    Account.Rebuild(log);
}
Console.WriteLine("=== EventSourcing Demo ===");
Run();
Console.WriteLine("=== Done ===");
