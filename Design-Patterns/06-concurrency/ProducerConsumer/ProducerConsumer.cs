/*
 * ProducerConsumer Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Decouple data production from consumption via a shared buffer.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    var q=new System.Collections.Generic.Queue<string>();
    for(int i=0;i<3;i++){ q.Enqueue($"task-{i}"); Console.WriteLine($"[Producer] task-{i}"); }
    while(q.Count>0) Console.WriteLine($"[Consumer] {q.Dequeue()}");
}
Console.WriteLine("=== ProducerConsumer Demo ===");
Run();
Console.WriteLine("=== Done ===");
