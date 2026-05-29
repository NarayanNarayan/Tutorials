/*
 * CircuitBreaker Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Prevent cascading failures by stopping calls to failing dependencies.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class CircuitBreaker {
    int Failures; string State="CLOSED";
    public string Call(Func<string> fn){
        if(State=="OPEN"){ Console.WriteLine("[CircuitBreaker] OPEN"); return "fallback"; }
        try{ var r=fn(); Failures=0; Console.WriteLine("[CircuitBreaker] success"); return r; }
        catch{ Failures++; if(Failures>=2){ State="OPEN"; Console.WriteLine("[CircuitBreaker] OPEN"); } throw; }
    }
}
static void Run(){
    var cb=new CircuitBreaker();
    for(int i=0;i<3;i++) try{ cb.Call(()=>throw new Exception()); } catch{}
    cb.Call(()=>"fallback");
}
Console.WriteLine("=== CircuitBreaker Demo ===");
Run();
Console.WriteLine("=== Done ===");
