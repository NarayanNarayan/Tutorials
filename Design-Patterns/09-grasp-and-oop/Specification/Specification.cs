/*
 * Specification Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Encapsulate business rules as composable predicate objects.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    var ada=new{name="Ada",age=30,active=true};
    bool ok=ada.age>=18 && ada.active;
    Console.WriteLine($"[Spec] Ada eligible={ok}");
}
Console.WriteLine("=== Specification Demo ===");
Run();
Console.WriteLine("=== Done ===");
