/*
 * LeaderFollowers Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Leader thread accepts work; follower threads process it to reduce contention.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    Console.WriteLine("[Leader] accepted conn-1");
    Console.WriteLine("[Follower] processing conn-1");
}
Console.WriteLine("=== LeaderFollowers Demo ===");
Run();
Console.WriteLine("=== Done ===");
