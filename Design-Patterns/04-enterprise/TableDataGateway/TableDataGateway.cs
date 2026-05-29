/*
 * TableDataGateway Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that acts as a Gateway to a database table, holding CRUD SQL.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class UsersGateway {
    static readonly Dictionary<int,string> Rows = new();
    public static void Insert(int id,string n){ Rows[id]=n; Console.WriteLine($"[Gateway] INSERT {id}"); }
    public static string? Select(int id){ Console.WriteLine($"[Gateway] SELECT {id}"); Rows.TryGetValue(id,out var v); return v; }
    public static void Delete(int id){ Rows.Remove(id); Console.WriteLine($"[Gateway] DELETE {id}"); }
}
static void Run(){ UsersGateway.Insert(1,"Ada"); UsersGateway.Select(1); UsersGateway.Delete(1); }
Console.WriteLine("=== TableDataGateway Demo ===");
Run();
Console.WriteLine("=== Done ===");
