/*
 * ActorModel Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Encapsulate state behind actors that communicate only via asynchronous messages.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Actor { public string Name; public Queue<string> Mailbox=new();
    public void Send(string m)=>Mailbox.Enqueue(m);
    public void RunOnce()=>Console.WriteLine($"[{Name}] received {Mailbox.Dequeue()}"); }
static void Run(){ var a=new Actor{Name="Counter"}; a.Send("increment"); a.Send("get"); a.RunOnce(); a.RunOnce(); }
Console.WriteLine("=== ActorModel Demo ===");
Run();
Console.WriteLine("=== Done ===");
