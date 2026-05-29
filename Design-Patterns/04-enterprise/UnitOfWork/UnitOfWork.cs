/*
 * UnitOfWork Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Track changes to objects during a business transaction and commit atomically.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class User { public int Id; public string Name; public User(int id,string n){Id=id;Name=n;} }
class UnitOfWork {
    readonly List<User> nw=new(), dr=new();
    public void RegisterNew(User u){ nw.Add(u); Console.WriteLine($"[UoW] new {u.Id}"); }
    public void RegisterDirty(User u){ dr.Add(u); Console.WriteLine($"[UoW] dirty {u.Id}"); }
    public void Commit(){ Console.WriteLine($"[UoW] commit {nw.Count} new, {dr.Count} dirty"); nw.Clear(); dr.Clear(); }
}
static void Run(){ var uow=new UnitOfWork(); var u=new User(1,"Ada"); uow.RegisterNew(u); u.Name="Augusta"; uow.RegisterDirty(u); uow.Commit(); }
Console.WriteLine("=== UnitOfWork Demo ===");
Run();
Console.WriteLine("=== Done ===");
