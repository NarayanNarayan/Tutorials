/*
 * OptimisticUI Pattern (08-frontend)
 * Theme: UI state and data flow
 * Update UI immediately assuming success; rollback on failure.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    int likes=10, prev=likes; likes++; Console.WriteLine($"[UI] optimistic likes={likes}");
    likes=prev; Console.WriteLine($"[UI] rollback likes={likes}");
}
Console.WriteLine("=== OptimisticUI Demo ===");
Run();
Console.WriteLine("=== Done ===");
