/*
 * BFF Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Backend for Frontend — tailor API per client type (web, mobile, IoT).
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class MobileBFF { public static void Dashboard(int uid){
    var agg=new{userName="Ada",orderCount=1,topOrder=50};
    Console.WriteLine($"[BFF] mobile dashboard {agg}"); } }
static void Run(){ MobileBFF.Dashboard(1); }
Console.WriteLine("=== BFF Demo ===");
Run();
Console.WriteLine("=== Done ===");
