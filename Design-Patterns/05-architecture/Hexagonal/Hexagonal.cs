/*
 * Hexagonal Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate core application logic from external systems via ports and adapters.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
interface IUserPort { string Find(int id); }
class InMemoryAdapter : IUserPort { public string Find(int id){ Console.WriteLine($"[Adapter] find {id}"); return "Ada"; } }
class ApiService { readonly IUserPort port; public ApiService(IUserPort p)=>port=p; public void Handle(int id)=>Console.WriteLine($"[API] user={port.Find(id)}"); }
static void Run(){ new ApiService(new InMemoryAdapter()).Handle(1); }
Console.WriteLine("=== Hexagonal Demo ===");
Run();
Console.WriteLine("=== Done ===");
