/*
 * LayeredArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Organize code into horizontal layers with strict dependency direction.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class DataLayer { public string GetUser(int i)=>$"user-{i}"; }
class ServiceLayer { readonly DataLayer data; public ServiceLayer(DataLayer d)=>data=d; public string Greet(int i)=>$"Hello, {data.GetUser(i)}"; }
class PresentationLayer { readonly ServiceLayer svc; public PresentationLayer(ServiceLayer s)=>svc=s; public void Show(int i)=>Console.WriteLine($"[Presentation] {svc.Greet(i)}"); }
static void Run(){ new PresentationLayer(new ServiceLayer(new DataLayer())).Show(1); }
Console.WriteLine("=== LayeredArchitecture Demo ===");
Run();
Console.WriteLine("=== Done ===");
