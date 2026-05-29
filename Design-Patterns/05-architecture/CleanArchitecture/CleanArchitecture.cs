/*
 * CleanArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Dependency rule: source code dependencies point inward toward entities.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class OrderEntity { public int Id; public OrderEntity(int id)=>Id=id; }
class OrderGateway { public void Save(OrderEntity o)=>Console.WriteLine($"[Gateway] persisted {o.Id}"); }
class PlaceOrderUseCase { readonly OrderGateway gw; public PlaceOrderUseCase(OrderGateway g)=>gw=g;
    public void Execute(int id){ Console.WriteLine($"[UseCase] place {id}"); gw.Save(new OrderEntity(id)); } }
static void Run(){ new PlaceOrderUseCase(new OrderGateway()).Execute(5); }
Console.WriteLine("=== CleanArchitecture Demo ===");
Run();
Console.WriteLine("=== Done ===");
