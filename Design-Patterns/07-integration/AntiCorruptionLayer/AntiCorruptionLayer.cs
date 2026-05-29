/*
 * AntiCorruptionLayer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Translate between legacy/external models and your domain model.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class LegacyOrderDto { public string CustNm="ADA"; public int AmtCents=5000; }
class OrderAcl { public static (string customer,double total) ToDomain(LegacyOrderDto dto){
    var o=(dto.CustNm, dto.AmtCents/100.0); Console.WriteLine($"[ACL] translated -> {o}"); return o; } }
static void Run(){ OrderAcl.ToDomain(new LegacyOrderDto()); }
Console.WriteLine("=== AntiCorruptionLayer Demo ===");
Run();
Console.WriteLine("=== Done ===");
