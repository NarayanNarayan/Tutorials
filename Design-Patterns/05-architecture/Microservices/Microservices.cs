/*
 * Microservices Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Structure an application as a collection of loosely coupled, independently deployable services.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class OrdersService { public static object Create(int id)=>new{orderId=id,status="created"}; }
static class InventoryService { public static object Reserve(string sku)=>new{sku,reserved=true}; }
static void Run(){
    Console.WriteLine("[HTTP] POST /orders"); Console.WriteLine(OrdersService.Create(1));
    Console.WriteLine("[HTTP] POST /inventory"); Console.WriteLine(InventoryService.Reserve("WIDGET"));
}
Console.WriteLine("=== Microservices Demo ===");
Run();
Console.WriteLine("=== Done ===");
