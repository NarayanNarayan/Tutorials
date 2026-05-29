/*
 * NullObject Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Use a no-op object instead of null checks.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
interface ILogger { void Info(string m); }
class ConsoleLogger : ILogger { public void Info(string m)=>Console.WriteLine($"[Logger] {m}"); }
class NullLogger : ILogger { public void Info(string m){} }
static void Greet(ILogger l,string n){ l.Info($"hello {n}"); Console.WriteLine($"[App] greeted {n}"); }
static void Run(){ Greet(new NullLogger(),"Ada"); Greet(new ConsoleLogger(),"Lin"); }
Console.WriteLine("=== NullObject Demo ===");
Run();
Console.WriteLine("=== Done ===");
