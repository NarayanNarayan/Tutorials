/*
 * LazyLoad Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Delay loading of associated data until it is actually accessed.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class OrderLinesProxy {
    readonly int Oid; List<string>? Lines; bool Loaded;
    public OrderLinesProxy(int oid)=>Oid=oid;
    public List<string> GetLines(){
        if(!Loaded){ Lines=new(){"item-A","item-B"}; Loaded=true; Console.WriteLine($"[LazyLoad] loaded order {Oid}"); }
        return Lines!;
    }
}
static void Run(){ var p=new OrderLinesProxy(42); Console.WriteLine("[LazyLoad] proxy created"); Console.WriteLine($"Count: {p.GetLines().Count}"); }
Console.WriteLine("=== LazyLoad Demo ===");
Run();
Console.WriteLine("=== Done ===");
