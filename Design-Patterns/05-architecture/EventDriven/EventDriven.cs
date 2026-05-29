/*
 * EventDriven Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Components communicate by producing and consuming events asynchronously.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class EventBus {
    static readonly Dictionary<string, List<Action<Dictionary<string,object>>>> Handlers = new();
    public static void Subscribe(string t, Action<Dictionary<string,object>> h){
        if(!Handlers.ContainsKey(t)) Handlers[t]=new(); Handlers[t].Add(h); }
    public static void Publish(string t, Dictionary<string,object> p){
        Console.WriteLine($"[Bus] publish {t}"); foreach(var h in Handlers.GetValueOrDefault(t,new())) h(p); }
}
static void Run(){
    EventBus.Subscribe("order.placed", _=>Console.WriteLine("[Billing] charge"));
    EventBus.Subscribe("order.placed", _=>Console.WriteLine("[Email] notify"));
    EventBus.Publish("order.placed", new(){{"id",7}});
}
Console.WriteLine("=== EventDriven Demo ===");
Run();
Console.WriteLine("=== Done ===");
