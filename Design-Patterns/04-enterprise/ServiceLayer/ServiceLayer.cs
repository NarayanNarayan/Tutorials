/*
 * ServiceLayer Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Define an application's boundary and set of available operations as a layer of services.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class OrderRepo { public void Save(int id,double t)=>Console.WriteLine($"[Repo] saved order {id}"); }
class Order { public int Id; public double[] Items; public double Total()=>Items.Sum(); }
class OrderService { readonly OrderRepo repo; public OrderService(OrderRepo r)=>repo=r;
    public void Place(Order o){ var t=o.Total(); Console.WriteLine($"[ServiceLayer] place {o.Id}"); repo.Save(o.Id,t);} }
static void Run(){ new OrderService(new OrderRepo()).Place(new Order{Id=10,Items=new[]{9.5,4.0}}); }
Console.WriteLine("=== ServiceLayer Demo ===");
Run();
Console.WriteLine("=== Done ===");
