/*
 * MVC Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate user interaction (Controller), presentation (View), and data (Model).
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class OrderModel { public double Total; public void Add(double v)=>Total+=v; }
class OrderView { public void Render(double t)=>Console.WriteLine($"[View] total=${t}"); }
class OrderController { readonly OrderModel m; readonly OrderView v;
    public OrderController(OrderModel m,OrderView v){this.m=m;this.v=v;}
    public void AddItem(double x){ m.Add(x); v.Render(m.Total);} }
static void Run(){ new OrderController(new OrderModel(),new OrderView()).AddItem(25); }
Console.WriteLine("=== MVC Demo ===");
Run();
Console.WriteLine("=== Done ===");
