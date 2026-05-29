/*
 * IdempotentConsumer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Process the same message multiple times without duplicate side effects.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class IdempotentConsumer { readonly HashSet<string> Seen=new();
    public void Handle(string id,string body){
        if(Seen.Contains(id)){ Console.WriteLine($"[Consumer] duplicate {id}"); return; }
        Seen.Add(id); Console.WriteLine($"[Consumer] processed {id}: {body}"); } }
static void Run(){ var c=new IdempotentConsumer(); c.Handle("m-1","pay"); c.Handle("m-1","pay"); }
Console.WriteLine("=== IdempotentConsumer Demo ===");
Run();
Console.WriteLine("=== Done ===");
