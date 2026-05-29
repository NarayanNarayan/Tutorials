/*
 * DependencyInjection Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Supply dependencies from outside rather than creating them inside a class.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
interface ILogger { void Info(string m); }
class ConsoleLogger : ILogger { public void Info(string m)=>Console.WriteLine($"[Logger] {m}"); }
class OrderService { readonly ILogger logger; public OrderService(ILogger l)=>logger=l;
    public void Place(int id)=>logger.Info($"placed order {id}"); }
static void Run(){ new OrderService(new ConsoleLogger()).Place(42); }
Console.WriteLine("=== DependencyInjection Demo ===");
Run();
Console.WriteLine("=== Done ===");
