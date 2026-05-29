/*
 * Outbox Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Reliably publish events by writing them to an outbox table in the same DB transaction.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class Db { public static List<int> Orders=new(), Outbox=new();
    public static void TxSave(int id){ Orders.Add(id); Outbox.Add(id); Console.WriteLine("[DB] order+outbox tx"); } }
static class Publisher { public static void Drain(){ while(Db.Outbox.Count>0) Console.WriteLine($"[Publisher] sent OrderCreated id={Db.Outbox[0]}"); Db.Outbox.Clear(); } }
static void Run(){ Db.TxSave(10); Publisher.Drain(); }
Console.WriteLine("=== Outbox Demo ===");
Run();
Console.WriteLine("=== Done ===");
