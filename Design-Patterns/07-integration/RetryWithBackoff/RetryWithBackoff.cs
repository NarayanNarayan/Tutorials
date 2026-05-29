/*
 * RetryWithBackoff Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Retry failed operations with increasing delays to avoid overwhelming systems.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static void Run(){
    for(int i=1;i<=3;i++){
        if(i<3) Console.WriteLine($"[Retry] attempt {i} failed, wait");
        else Console.WriteLine($"[Retry] success on attempt {i}");
    }
}
Console.WriteLine("=== RetryWithBackoff Demo ===");
Run();
Console.WriteLine("=== Done ===");
