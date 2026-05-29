/*
 * ClaimsBasedIdentity Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Represent identity and permissions as a set of claims rather than roles only.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    var claims=new Dictionary<string,string>{{"sub","user-1"},{"role","admin"}};
    bool admin=claims["role"]=="admin";
    Console.WriteLine($"[Claims] sub={claims["sub"]} admin={admin}");
}
Console.WriteLine("=== ClaimsBasedIdentity Demo ===");
Run();
Console.WriteLine("=== Done ===");
