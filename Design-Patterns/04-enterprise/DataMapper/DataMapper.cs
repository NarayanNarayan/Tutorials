/*
 * DataMapper Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Move data between domain objects and database while keeping them independent.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class User { public int Id; public string Name; public User(int id,string n){Id=id;Name=n;} }
static class UserMapper {
    static readonly Dictionary<int,string[]> Db = new(){{1,new[]{"Ada","Lovelace"}}};
    public static User? ToDomain(int id){ if(!Db.TryGetValue(id,out var r)) return null;
        var u=new User(id,string.Join(" ",r)); Console.WriteLine($"[Mapper] to_domain({id})"); return u; }
    public static void Insert(User u){ Db[u.Id]=u.Name.Split(' '); Console.WriteLine($"[Mapper] insert({u.Id})"); }
}
static void Run(){ var u=UserMapper.ToDomain(1); if(u!=null) UserMapper.Insert(u); }
Console.WriteLine("=== DataMapper Demo ===");
Run();
Console.WriteLine("=== Done ===");
