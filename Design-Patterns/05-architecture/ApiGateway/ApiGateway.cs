/*
 * ApiGateway Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Single entry point routing client requests to appropriate backend services.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class ApiGateway { public string Route(string path){
    var out=path.StartsWith("/users")?"users-service":path.StartsWith("/orders")?"orders-service":"404";
    Console.WriteLine($"[Gateway] {path} -> {out}"); return out; } }
static void Run(){ var gw=new ApiGateway(); gw.Route("/users/1"); gw.Route("/orders/5"); }
Console.WriteLine("=== ApiGateway Demo ===");
Run();
Console.WriteLine("=== Done ===");
