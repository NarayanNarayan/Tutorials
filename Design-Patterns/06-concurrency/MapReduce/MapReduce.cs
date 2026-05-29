/*
 * MapReduce Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Process large datasets by map (transform) and reduce (aggregate) phases.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    var words=new[]{"hello","world","hello","map"};
    Console.WriteLine($"[Map] emitted {words.Length} pairs");
    var counts=words.GroupBy(w=>w).ToDictionary(g=>g.Key,g=>g.Count());
    Console.WriteLine($"[Reduce] {string.Join(", ", counts)}");
}
Console.WriteLine("=== MapReduce Demo ===");
Run();
Console.WriteLine("=== Done ===");
