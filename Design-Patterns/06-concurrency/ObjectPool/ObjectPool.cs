/*
 * ObjectPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse expensive objects instead of creating and destroying them repeatedly.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Connection { public int Id; public Connection(int id){ Id=id; Console.WriteLine($"[Pool] created {id}"); } }
class ObjectPool { readonly Stack<Connection> free=new();
    public ObjectPool(int n){ for(int i=1;i<=n;i++) free.Push(new Connection(i)); }
    public Connection Acquire(){ var c=free.Pop(); Console.WriteLine($"[Pool] acquire {c.Id}"); return c; }
    public void Release(Connection c){ free.Push(c); Console.WriteLine($"[Pool] release {c.Id}"); } }
static void Run(){ var p=new ObjectPool(2); var c=p.Acquire(); p.Release(c); p.Acquire(); }
Console.WriteLine("=== ObjectPool Demo ===");
Run();
Console.WriteLine("=== Done ===");
