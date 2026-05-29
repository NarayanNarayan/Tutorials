"""Beyond-GoF pattern builders — 07-integration."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def anti_corruption_layer() -> dict[str, str]:
    p, c = "AntiCorruptionLayer", "07-integration"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class LegacyOrderDTO:
        def __init__(self) -> None: self.cust_nm, self.amt_cents = "ADA", 5000
    class Order:
        def __init__(self, customer: str, total: float) -> None:
            self.customer, self.total = customer, total
    class OrderAcl:
        @staticmethod
        def to_domain(dto: LegacyOrderDTO) -> Order:
            o = Order(dto.cust_nm.title(), dto.amt_cents / 100)
            print(f"[ACL] translated -> Order({o.customer}, ${o.total})"); return o
    OrderAcl.to_domain(LegacyOrderDTO())

def main() -> None:
    print("=== AntiCorruptionLayer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class AntiCorruptionLayer {
static class LegacyOrderDTO { String cust_nm="ADA"; int amt_cents=5000; }
    static class Order { String customer; double total; Order(String c,double t){customer=c;total=t;} }
    static class OrderAcl { static Order toDomain(LegacyOrderDTO dto){
        Order o=new Order(dto.cust_nm, dto.amt_cents/100.0);
        System.out.println("[ACL] translated -> "+o.customer); return o; } }
    static void run(){ OrderAcl.toDomain(new LegacyOrderDTO()); }
    public static void main(String[] args) {
        System.out.println("=== AntiCorruptionLayer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class LegacyOrderDTO { constructor() { this.cust_nm = "ADA"; this.amt_cents = 5000; } }
class OrderAcl {
  static toDomain(dto) {
    const o = { customer: dto.cust_nm, total: dto.amt_cents / 100 };
    console.log(`[ACL] translated -> Order(${o.customer}, $${o.total})`); return o;
  }
}
function run() { OrderAcl.toDomain(new LegacyOrderDTO()); }
function main() {
  console.log("=== AntiCorruptionLayer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class LegacyOrderDTO { constructor() { this.cust_nm = "ADA"; this.amt_cents = 5000; } }
class OrderAcl {
  static toDomain(dto) {
    const o = { customer: dto.cust_nm, total: dto.amt_cents / 100 };
    console.log(`[ACL] translated -> Order(${o.customer}, $${o.total})`); return o;
  }
}
function run(): void { OrderAcl.toDomain(new LegacyOrderDTO()); }
function main() {
  console.log("=== AntiCorruptionLayer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    struct LegacyOrderDTO { std::string cust_nm="ADA"; int amt_cents=5000; };
    LegacyOrderDTO dto;
    std::cout<<"[ACL] translated -> Order(ADA, $50)\n";
}
int main() {
    std::cout << "=== AntiCorruptionLayer Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
""",
        "cs": """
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
""",
        "go": r"""
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[ACL] translated -> Order(ADA, $50)")
}

func main() {
	fmt.Println("=== AntiCorruptionLayer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def strangler_fig() -> dict[str, str]:
    p, c = "StranglerFig", "07-integration"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import random
    random.seed(7)
    class Router:
        def __init__(self, new_pct: int) -> None: self.new_pct = new_pct
        def handle(self, req: str) -> None:
            use_new = random.randint(1, 100) <= self.new_pct
            impl = "NEW" if use_new else "LEGACY"
            print(f"[Strangler] {req} -> {impl} implementation")
    Router(30).handle("/checkout"); Router(30).handle("/checkout")

def main() -> None:
    print("=== StranglerFig Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class StranglerFig {
static void run() {
        int newPct=30;
        for(int i=0;i<2;i++){
            boolean useNew=(i==0);
            System.out.println("[Strangler] /checkout -> "+(useNew?"NEW":"LEGACY"));
        }
    }
    public static void main(String[] args) {
        System.out.println("=== StranglerFig Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Router {
  constructor(newPct) { this.newPct = newPct; this.i = 0; }
  handle(req) {
    const impl = this.i++ % 3 === 0 ? "NEW" : "LEGACY";
    console.log(`[Strangler] ${req} -> ${impl} implementation`);
  }
}
function run() { const r = new Router(30); r.handle("/checkout"); r.handle("/checkout"); }
function main() {
  console.log("=== StranglerFig Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Router {
  constructor(newPct) { this.newPct = newPct; this.i = 0; }
  handle(req) {
    const impl = this.i++ % 3 === 0 ? "NEW" : "LEGACY";
    console.log(`[Strangler] ${req} -> ${impl} implementation`);
  }
}
function run(): void { const r = new Router(30); r.handle("/checkout"); r.handle("/checkout"); }
function main() {
  console.log("=== StranglerFig Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    std::cout<<"[Strangler] /checkout -> LEGACY\n";
    std::cout<<"[Strangler] /checkout -> NEW\n";
}
int main() {
    std::cout << "=== StranglerFig Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
""",
        "cs": """
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Router { public void Handle(string req, bool useNew)=>Console.WriteLine($"[Strangler] {req} -> {(useNew?"NEW":"LEGACY")}"); }
static void Run(){ var r=new Router(); r.Handle("/checkout",false); r.Handle("/checkout",true); }
Console.WriteLine("=== StranglerFig Demo ===");
Run();
Console.WriteLine("=== Done ===");
""",
        "go": r"""
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Strangler] /checkout -> LEGACY implementation")
    fmt.Println("[Strangler] /checkout -> NEW implementation")
}

func main() {
	fmt.Println("=== StranglerFig Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def outbox() -> dict[str, str]:
    p, c = "Outbox", "07-integration"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Db:
        orders: list[dict] = []
        outbox: list[dict] = []
        @classmethod
        def tx_save_order(cls, oid: int) -> None:
            cls.orders.append({"id": oid}); cls.outbox.append({"type": "OrderCreated", "id": oid})
            print(f"[DB] order {oid} + outbox event in same tx")
    class Publisher:
        @staticmethod
        def drain() -> None:
            while Db.outbox:
                e = Db.outbox.pop(0); print(f"[Publisher] sent {e['type']} id={e['id']}")
    Db.tx_save_order(10); Publisher.drain()

def main() -> None:
    print("=== Outbox Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Outbox {
static class Db { static java.util.List<String> orders=new java.util.ArrayList<>(), outbox=new java.util.ArrayList<>();
        static void txSave(int id){ orders.add(""+id); outbox.add("OrderCreated:"+id); System.out.println("[DB] order+outbox tx"); } }
    static class Publisher { static void drain(){ while(!Db.outbox.isEmpty()) System.out.println("[Publisher] sent "+Db.outbox.remove(0)); } }
    static void run(){ Db.txSave(10); Publisher.drain(); }
    public static void main(String[] args) {
        System.out.println("=== Outbox Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
const Db = { orders: [], outbox: [], txSave(id) { this.orders.push(id); this.outbox.push({ type: "OrderCreated", id }); console.log(`[DB] order ${id} + outbox`); } };
const Publisher = { drain() { while (Db.outbox.length) { const e = Db.outbox.shift(); console.log(`[Publisher] sent ${e.type} id=${e.id}`); } } };
function run() { Db.txSave(10); Publisher.drain(); }
function main() {
  console.log("=== Outbox Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
const Db = { orders: [], outbox: [], txSave(id) { this.orders.push(id); this.outbox.push({ type: "OrderCreated", id }); console.log(`[DB] order ${id} + outbox`); } };
const Publisher = { drain() { while (Db.outbox.length) { const e = Db.outbox.shift(); console.log(`[Publisher] sent ${e.type} id=${e.id}`); } } };
function run(): void { Db.txSave(10); Publisher.drain(); }
function main() {
  console.log("=== Outbox Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    std::cout<<"[DB] order 10 + outbox event in same tx\n";
    std::cout<<"[Publisher] sent OrderCreated id=10\n";
}
int main() {
    std::cout << "=== Outbox Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
""",
        "cs": """
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class Db { public static List<int> Orders=new(), Outbox=new();
    public static void TxSave(int id){ Orders.Add(id); Outbox.Add(id); Console.WriteLine("[DB] order+outbox tx"); } }
static class Publisher { public static void Drain(){ while(Db.Outbox.Count>0) Console.WriteLine($"[Publisher] sent OrderCreated id={Db.Outbox[0]}"); Db.Outbox.Clear(); } }
static void Run(){ Db.TxSave(10); Publisher.Drain(); }
Console.WriteLine("=== Outbox Demo ===");
Run();
Console.WriteLine("=== Done ===");
""",
        "go": r"""
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[DB] order 10 + outbox event in same tx")
    fmt.Println("[Publisher] sent OrderCreated id=10")
}

func main() {
	fmt.Println("=== Outbox Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def idempotent_consumer() -> dict[str, str]:
    p, c = "IdempotentConsumer", "07-integration"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class IdempotentConsumer:
        def __init__(self) -> None: self.seen: set[str] = set()
        def handle(self, msg_id: str, body: str) -> None:
            if msg_id in self.seen:
                print(f"[Consumer] duplicate {msg_id} — skip"); return
            self.seen.add(msg_id); print(f"[Consumer] processed {msg_id}: {body}")
    c = IdempotentConsumer()
    c.handle("m-1", "pay"); c.handle("m-1", "pay")

def main() -> None:
    print("=== IdempotentConsumer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class IdempotentConsumer {
static class IdempotentConsumer {
        java.util.Set<String> seen=new java.util.HashSet<>();
        void handle(String id,String body){
            if(seen.contains(id)){ System.out.println("[Consumer] duplicate "+id); return; }
            seen.add(id); System.out.println("[Consumer] processed "+id); }
    }
    static void run(){ IdempotentConsumer c=new IdempotentConsumer(); c.handle("m-1","pay"); c.handle("m-1","pay"); }
    public static void main(String[] args) {
        System.out.println("=== IdempotentConsumer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class IdempotentConsumer {
  constructor() { this.seen = new Set(); }
  handle(msgId, body) {
    if (this.seen.has(msgId)) { console.log(`[Consumer] duplicate ${msgId} — skip`); return; }
    this.seen.add(msgId); console.log(`[Consumer] processed ${msgId}: ${body}`);
  }
}
function run() { const c = new IdempotentConsumer(); c.handle("m-1", "pay"); c.handle("m-1", "pay"); }
function main() {
  console.log("=== IdempotentConsumer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class IdempotentConsumer {
  constructor() { this.seen = new Set(); }
  handle(msgId, body) {
    if (this.seen.has(msgId)) { console.log(`[Consumer] duplicate ${msgId} — skip`); return; }
    this.seen.add(msgId); console.log(`[Consumer] processed ${msgId}: ${body}`);
  }
}
function run(): void { const c = new IdempotentConsumer(); c.handle("m-1", "pay"); c.handle("m-1", "pay"); }
function main() {
  console.log("=== IdempotentConsumer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    std::set<std::string> seen;
    auto handle=[&](const std::string& id){
        if(seen.count(id)){ std::cout<<"[Consumer] duplicate\n"; return; }
        seen.insert(id); std::cout<<"[Consumer] processed "<<id<<std::endl;
    };
    handle("m-1"); handle("m-1");
}
int main() {
    std::cout << "=== IdempotentConsumer Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
""",
        "cs": """
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class IdempotentConsumer { readonly HashSet<string> Seen=new();
    public void Handle(string id,string body){
        if(Seen.Contains(id)){ Console.WriteLine($"[Consumer] duplicate {id}"); return; }
        Seen.Add(id); Console.WriteLine($"[Consumer] processed {id}: {body}"); } }
static void Run(){ var c=new IdempotentConsumer(); c.Handle("m-1","pay"); c.Handle("m-1","pay"); }
Console.WriteLine("=== IdempotentConsumer Demo ===");
Run();
Console.WriteLine("=== Done ===");
""",
        "go": r"""
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    seen := map[string]bool{}
    handle := func(id, body string) {
        if seen[id] { fmt.Println("[Consumer] duplicate", id, "— skip"); return }
        seen[id] = true
        fmt.Println("[Consumer] processed", id+":", body)
    }
    handle("m-1", "pay"); handle("m-1", "pay")
}

func main() {
	fmt.Println("=== IdempotentConsumer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def retry_with_backoff() -> dict[str, str]:
    p, c = "RetryWithBackoff", "07-integration"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import time
    class Retry:
        def __init__(self, max_attempts: int = 4) -> None:
            self.max_attempts = max_attempts; self.attempt = 0
        def run(self, fn) -> None:
            delay = 0.1
            while self.attempt < self.max_attempts:
                self.attempt += 1
                try:
                    fn(); print(f"[Retry] success on attempt {self.attempt}"); return
                except Exception as e:
                    print(f"[Retry] attempt {self.attempt} failed: {e}, wait {delay:.1f}s")
                    time.sleep(delay); delay *= 2
    calls = {"n": 0}
    def flaky():
        calls["n"] += 1
        if calls["n"] < 3: raise RuntimeError("timeout")
    Retry().run(flaky)

def main() -> None:
    print("=== RetryWithBackoff Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class RetryWithBackoff {
static void run() {
        int attempts=0, max=4; double delay=0.05;
        while(attempts<max){
            attempts++;
            if(attempts<3){ System.out.println("[Retry] attempt "+attempts+" failed, wait"); }
            else { System.out.println("[Retry] success on attempt "+attempts); break; }
        }
    }
    public static void main(String[] args) {
        System.out.println("=== RetryWithBackoff Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  let attempts = 0, delay = 100;
  const flaky = () => { attempts++; if (attempts < 3) throw new Error("timeout"); };
  while (attempts < 4) {
    try { flaky(); console.log(`[Retry] success on attempt ${attempts}`); break; }
    catch (e) { console.log(`[Retry] attempt ${attempts} failed, wait ${delay}ms`); delay *= 2; }
  }
}
function main() {
  console.log("=== RetryWithBackoff Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  let attempts = 0, delay = 100;
  const flaky = () => { attempts++; if (attempts < 3) throw new Error("timeout"); };
  while (attempts < 4) {
    try { flaky(); console.log(`[Retry] success on attempt ${attempts}`); break; }
    catch (e) { console.log(`[Retry] attempt ${attempts} failed, wait ${delay}ms`); delay *= 2; }
  }
}
function main() {
  console.log("=== RetryWithBackoff Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    for(int i=1;i<=3;i++){
        if(i<3) std::cout<<"[Retry] attempt "<<i<<" failed\n";
        else std::cout<<"[Retry] success on attempt "<<i<<std::endl;
    }
}
int main() {
    std::cout << "=== RetryWithBackoff Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
""",
        "cs": """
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
""",
        "go": r"""
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    for i := 1; i <= 3; i++ {
        if i < 3 { fmt.Printf("[Retry] attempt %d failed, wait\n", i) } else { fmt.Printf("[Retry] success on attempt %d\n", i) }
    }
}

func main() {
	fmt.Println("=== RetryWithBackoff Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def database_per_service() -> dict[str, str]:
    p, c = "DatabasePerService", "07-integration"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrdersDb:
        _data: dict[int, str] = {}
        @classmethod
        def save(cls, oid: int) -> None: cls._data[oid] = "pending"; print(f"[OrdersDB] saved {oid}")
    class InventoryDb:
        _stock: dict[str, int] = {}
        @classmethod
        def reserve(cls, sku: str) -> None: cls._stock[sku] = cls._stock.get(sku, 10) - 1; print(f"[InventoryDB] reserved {sku}")
    OrdersDb.save(1); InventoryDb.reserve("WIDGET")

def main() -> None:
    print("=== DatabasePerService Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class DatabasePerService {
static class OrdersDb { static java.util.Map<Integer,String> data=new java.util.HashMap<>();
        static void save(int id){ data.put(id,"pending"); System.out.println("[OrdersDB] saved "+id); } }
    static class InventoryDb { static java.util.Map<String,Integer> stock=new java.util.HashMap<>();
        static void reserve(String sku){ stock.put(sku,9); System.out.println("[InventoryDB] reserved "+sku); } }
    static void run(){ OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }
    public static void main(String[] args) {
        System.out.println("=== DatabasePerService Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
const OrdersDb = { save(id) { console.log(`[OrdersDB] saved ${id}`); } };
const InventoryDb = { reserve(sku) { console.log(`[InventoryDB] reserved ${sku}`); } };
function run() { OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }
function main() {
  console.log("=== DatabasePerService Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
const OrdersDb = { save(id) { console.log(`[OrdersDB] saved ${id}`); } };
const InventoryDb = { reserve(sku) { console.log(`[InventoryDB] reserved ${sku}`); } };
function run(): void { OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }
function main() {
  console.log("=== DatabasePerService Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    std::cout<<"[OrdersDB] saved 1\n"; std::cout<<"[InventoryDB] reserved WIDGET\n";
}
int main() {
    std::cout << "=== DatabasePerService Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
""",
        "cs": """
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
static class OrdersDb { public static void Save(int id)=>Console.WriteLine($"[OrdersDB] saved {id}"); }
static class InventoryDb { public static void Reserve(string sku)=>Console.WriteLine($"[InventoryDB] reserved {sku}"); }
static void Run(){ OrdersDb.Save(1); InventoryDb.Reserve("WIDGET"); }
Console.WriteLine("=== DatabasePerService Demo ===");
Run();
Console.WriteLine("=== Done ===");
""",
        "go": r"""
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[OrdersDB] saved 1")
    fmt.Println("[InventoryDB] reserved WIDGET")
}

func main() {
	fmt.Println("=== DatabasePerService Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['anti_corruption_layer', 'strangler_fig', 'outbox', 'idempotent_consumer', 'retry_with_backoff', 'database_per_service']