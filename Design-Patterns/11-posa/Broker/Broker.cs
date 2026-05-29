/*
 * Broker Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Decouple clients and servers by routing requests through an intermediary.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class EchoService { public string Handle(string m)=>$"echo:{m}"; }
class Broker { readonly Dictionary<string,EchoService> Services=new();
    public string Call(string n,string a){ Console.WriteLine($"[Broker] route -> {n}"); return Services[n].Handle(a); } }
static void Run(){
    var b=new Broker(); b.Services["echo"]=new EchoService();
    Console.WriteLine($"[Client] {b.Call("echo","hi")}");
}
Console.WriteLine("=== Broker Demo ===");
Run();
Console.WriteLine("=== Done ===");
