/*
 * CQRS Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate read models (queries) from write models (commands).
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class CommandBus { public void Dispatch(string cmd, object data)=>Console.WriteLine($"[CommandBus] {cmd} {data}"); }
class QueryBus { public Dictionary<string,string> Ask(string q,string key){ Console.WriteLine($"[QueryBus] {q}"); return new(){{"name","Ada"}}; } }
static void Run(){ new CommandBus().Dispatch("CreateUser", new{id=1}); Console.WriteLine($"Result: {new QueryBus().Ask("GetUser","1")}"); }
Console.WriteLine("=== CQRS Demo ===");
Run();
Console.WriteLine("=== Done ===");
