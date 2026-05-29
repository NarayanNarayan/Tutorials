/*
 * ActiveRecord Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that wraps a database row and carries both data and access methods.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class User {
    static readonly Dictionary<int,string> Table = new(){{1,"Ada"}};
    public int Id; public string Name;
    public User(int id,string name){Id=id;Name=name;}
    public void Save(){ Table[Id]=Name; Console.WriteLine($"[ActiveRecord] save id={Id}"); }
    public static User? Find(int id){ if(!Table.TryGetValue(id,out var n)) return null; Console.WriteLine($"[ActiveRecord] find({id})"); return new User(id,n); }
}
static void Run(){ new User(2,"Lin").Save(); User.Find(2); }
Console.WriteLine("=== ActiveRecord Demo ===");
Run();
Console.WriteLine("=== Done ===");
