/*
 * IdentityMap Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Ensure each object loads only once per session by keeping a map of IDs to instances.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class IdentityMap {
    static readonly Dictionary<string,object> Cache = new();
    public static object Get(string key, Func<object> loader){
        if(!Cache.ContainsKey(key)){ Cache[key]=loader(); Console.WriteLine("[IdentityMap] loaded"); }
        else Console.WriteLine("[IdentityMap] cache hit");
        return Cache[key];
    }
}
static void Run(){
    object a=IdentityMap.Get("User:1",()=>new{id=1});
    object b=IdentityMap.Get("User:1",()=>new{id=1});
    Console.WriteLine($"Same instance: {ReferenceEquals(a,b)}");
}
Console.WriteLine("=== IdentityMap Demo ===");
Run();
Console.WriteLine("=== Done ===");
