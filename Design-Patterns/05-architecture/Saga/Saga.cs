/*
 * Saga Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Manage distributed transactions as a sequence of local transactions with compensations.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class OrderSaga {
    public void Run(){ try{ Reserve(); Charge(); } catch{ Console.WriteLine("[Saga] compensating"); Compensate(); } }
    void Reserve()=>Console.WriteLine("[Saga] reserve");
    void Charge()=>throw new Exception("declined");
    void Compensate()=>Console.WriteLine("[Saga] compensate: release");
}
static void Run(){ new OrderSaga().Run(); }
Console.WriteLine("=== Saga Demo ===");
Run();
Console.WriteLine("=== Done ===");
