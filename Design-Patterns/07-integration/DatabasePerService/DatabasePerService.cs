/*
 * DatabasePerService Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Each microservice owns its private database; no direct cross-service DB access.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class OrdersDb { public static void Save(int id)=>Console.WriteLine($"[OrdersDB] saved {id}"); }
static class InventoryDb { public static void Reserve(string sku)=>Console.WriteLine($"[InventoryDB] reserved {sku}"); }
static void Run(){ OrdersDb.Save(1); InventoryDb.Reserve("WIDGET"); }
Console.WriteLine("=== DatabasePerService Demo ===");
Run();
Console.WriteLine("=== Done ===");
