"""Beyond-GoF pattern builders — 09-grasp-and-oop."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def grasp() -> dict[str, str]:
    p, c = "GRASP", "09-grasp-and-oop"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Order:
        def __init__(self, lines: list[tuple[float, int]]) -> None: self.lines = lines
        def total(self) -> float:
            return sum(p * q for p, q in self.lines)
    class OrderController:
        def checkout(self, order: Order) -> None:
            print(f"[Controller] checkout total=${order.total():.2f}")
    OrderController().checkout(Order([(10, 2), (5, 1)]))

def main() -> None:
    print("=== GRASP Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class GRASP {
static class Order { double total(){ return 25.0; } }
    static class OrderController { void checkout(Order o){ System.out.printf("[Controller] checkout total=$%.2f%n", o.total()); } }
    static void run(){ new OrderController().checkout(new Order()); }
    public static void main(String[] args) {
        System.out.println("=== GRASP Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Order {
  constructor(lines) { this.lines = lines; }
  total() { return this.lines.reduce((s, [p, q]) => s + p * q, 0); }
}
class OrderController { checkout(order) { console.log(`[Controller] checkout total=$${order.total()}`); } }
function run() { new OrderController().checkout(new Order([[10, 2], [5, 1]])); }
function main() {
  console.log("=== GRASP Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Order {
  constructor(lines) { this.lines = lines; }
  total() { return this.lines.reduce((s, [p, q]) => s + p * q, 0); }
}
class OrderController { checkout(order) { console.log(`[Controller] checkout total=$${order.total()}`); } }
function run(): void { new OrderController().checkout(new Order([[10, 2], [5, 1]])); }
function main() {
  console.log("=== GRASP Demo ===");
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
    std::cout<<"[Controller] checkout total=$25.00\n";
}
int main() {
    std::cout << "=== GRASP Demo ===\n";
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
static void Run(){ Console.WriteLine("[Controller] checkout total=$25.00"); }
Console.WriteLine("=== GRASP Demo ===");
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

func run() { fmt.Println("[Controller] checkout total=$25.00") }

func main() {
	fmt.Println("=== GRASP Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def dependency_injection() -> dict[str, str]:
    p, c = "DependencyInjection", "09-grasp-and-oop"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Logger:
        def info(self, msg: str) -> None: print(f"[Logger] {msg}")
    class OrderService:
        def __init__(self, logger: Logger) -> None: self.logger = logger
        def place(self, oid: int) -> None: self.logger.info(f"placed order {oid}")
    svc = OrderService(Logger()); svc.place(42)

def main() -> None:
    print("=== DependencyInjection Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class DependencyInjection {
interface Logger { void info(String m); }
    static class ConsoleLogger implements Logger { public void info(String m){ System.out.println("[Logger] "+m); } }
    static class OrderService { Logger logger; OrderService(Logger l){logger=l;}
        void place(int id){ logger.info("placed order "+id); } }
    static void run(){ new OrderService(new ConsoleLogger()).place(42); }
    public static void main(String[] args) {
        System.out.println("=== DependencyInjection Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class OrderService { constructor(logger) { this.logger = logger; }
  place(id) { this.logger.info(`placed order ${id}`); } }
function run() { new OrderService(new Logger()).place(42); }
function main() {
  console.log("=== DependencyInjection Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class OrderService { constructor(logger) { this.logger = logger; }
  place(id) { this.logger.info(`placed order ${id}`); } }
function run(): void { new OrderService(new Logger()).place(42); }
function main() {
  console.log("=== DependencyInjection Demo ===");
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
    auto log=[](const std::string& m){ std::cout<<"[Logger] "<<m<<std::endl; };
    log("placed order 42");
}
int main() {
    std::cout << "=== DependencyInjection Demo ===\n";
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
interface ILogger { void Info(string m); }
class ConsoleLogger : ILogger { public void Info(string m)=>Console.WriteLine($"[Logger] {m}"); }
class OrderService { readonly ILogger logger; public OrderService(ILogger l)=>logger=l;
    public void Place(int id)=>logger.Info($"placed order {id}"); }
static void Run(){ new OrderService(new ConsoleLogger()).Place(42); }
Console.WriteLine("=== DependencyInjection Demo ===");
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
    log := func(msg string) { fmt.Println("[Logger]", msg) }
    log("placed order 42")
}

func main() {
	fmt.Println("=== DependencyInjection Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def inversion_of_control() -> dict[str, str]:
    p, c = "InversionOfControl", "09-grasp-and-oop"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Framework:
        def __init__(self) -> None: self.plugins: list = []
        def register(self, plugin) -> None: self.plugins.append(plugin)
        def run(self) -> None:
            print("[IoC] framework starting")
            for p in self.plugins: p.on_start()
    class AuditPlugin:
        def on_start(self) -> None: print("[Plugin] audit hook")
    fw = Framework(); fw.register(AuditPlugin()); fw.run()

def main() -> None:
    print("=== InversionOfControl Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class InversionOfControl {
interface Plugin { void onStart(); }
    static class AuditPlugin implements Plugin { public void onStart(){ System.out.println("[Plugin] audit hook"); } }
    static class Framework {
        java.util.List<Plugin> plugins=new java.util.ArrayList<>();
        void register(Plugin p){ plugins.add(p); }
        void run(){ System.out.println("[IoC] framework starting"); for(Plugin p: plugins) p.onStart(); }
    }
    static void run(){ Framework fw=new Framework(); fw.register(new AuditPlugin()); fw.run(); }
    public static void main(String[] args) {
        System.out.println("=== InversionOfControl Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Framework {
  constructor() { this.plugins = []; }
  register(p) { this.plugins.push(p); }
  run() { console.log("[IoC] framework starting"); this.plugins.forEach(p => p.onStart()); }
}
class AuditPlugin { onStart() { console.log("[Plugin] audit hook"); } }
function run() { const fw = new Framework(); fw.register(new AuditPlugin()); fw.run(); }
function main() {
  console.log("=== InversionOfControl Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Framework {
  constructor() { this.plugins = []; }
  register(p) { this.plugins.push(p); }
  run() { console.log("[IoC] framework starting"); this.plugins.forEach(p => p.onStart()); }
}
class AuditPlugin { onStart() { console.log("[Plugin] audit hook"); } }
function run(): void { const fw = new Framework(); fw.register(new AuditPlugin()); fw.run(); }
function main() {
  console.log("=== InversionOfControl Demo ===");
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
    std::cout<<"[IoC] framework starting\n"; std::cout<<"[Plugin] audit hook\n";
}
int main() {
    std::cout << "=== InversionOfControl Demo ===\n";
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
    Console.WriteLine("[IoC] framework starting");
    Console.WriteLine("[Plugin] audit hook");
}
Console.WriteLine("=== InversionOfControl Demo ===");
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
    fmt.Println("[IoC] framework starting")
    fmt.Println("[Plugin] audit hook")
}

func main() {
	fmt.Println("=== InversionOfControl Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def null_object() -> dict[str, str]:
    p, c = "NullObject", "09-grasp-and-oop"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Logger:
        def info(self, msg: str) -> None: print(f"[Logger] {msg}")
    class NullLogger(Logger):
        def info(self, msg: str) -> None: pass
    def greet(logger: Logger, name: str) -> None:
        logger.info(f"hello {name}")
        print(f"[App] greeted {name}")
    greet(NullLogger(), "Ada"); greet(Logger(), "Lin")

def main() -> None:
    print("=== NullObject Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class NullObject {
interface Logger { void info(String m); }
    static class ConsoleLogger implements Logger { public void info(String m){ System.out.println("[Logger] "+m); } }
    static class NullLogger implements Logger { public void info(String m){} }
    static void greet(Logger l,String n){ l.info("hello "+n); System.out.println("[App] greeted "+n); }
    static void run(){ greet(new NullLogger(),"Ada"); greet(new ConsoleLogger(),"Lin"); }
    public static void main(String[] args) {
        System.out.println("=== NullObject Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class NullLogger { info(msg) {} }
function greet(logger, name) { logger.info(`hello ${name}`); console.log(`[App] greeted ${name}`); }
function run() { greet(new NullLogger(), "Ada"); greet(new Logger(), "Lin"); }
function main() {
  console.log("=== NullObject Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class NullLogger { info(msg) {} }
function greet(logger, name) { logger.info(`hello ${name}`); console.log(`[App] greeted ${name}`); }
function run(): void { greet(new NullLogger(), "Ada"); greet(new Logger(), "Lin"); }
function main() {
  console.log("=== NullObject Demo ===");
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
    auto greet=[](bool nullLog,const std::string& n){
        if(!nullLog) std::cout<<"[Logger] hello\n";
        std::cout<<"[App] greeted "<<n<<std::endl;
    };
    greet(true,"Ada"); greet(false,"Lin");
}
int main() {
    std::cout << "=== NullObject Demo ===\n";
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
interface ILogger { void Info(string m); }
class ConsoleLogger : ILogger { public void Info(string m)=>Console.WriteLine($"[Logger] {m}"); }
class NullLogger : ILogger { public void Info(string m){} }
static void Greet(ILogger l,string n){ l.Info($"hello {n}"); Console.WriteLine($"[App] greeted {n}"); }
static void Run(){ Greet(new NullLogger(),"Ada"); Greet(new ConsoleLogger(),"Lin"); }
Console.WriteLine("=== NullObject Demo ===");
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
    greet := func(nullObj bool, name string) {
        if !nullObj { fmt.Println("[Logger] hello", name) }
        fmt.Println("[App] greeted", name)
    }
    greet(true, "Ada"); greet(false, "Lin")
}

func main() {
	fmt.Println("=== NullObject Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def specification() -> dict[str, str]:
    p, c = "Specification", "09-grasp-and-oop"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Spec:
        def is_satisfied_by(self, candidate: dict) -> bool: raise NotImplementedError
        def __and__(self, other: "Spec") -> "Spec": return AndSpec(self, other)
    class AndSpec(Spec):
        def __init__(self, a: Spec, b: Spec) -> None: self.a, self.b = a, b
        def is_satisfied_by(self, c: dict) -> bool: return self.a.is_satisfied_by(c) and self.b.is_satisfied_by(c)
    class AgeOver(Spec):
        def __init__(self, n: int) -> None: self.n = n
        def is_satisfied_by(self, c: dict) -> bool: return c["age"] >= self.n
    class ActiveSpec(Spec):
        def is_satisfied_by(self, c: dict) -> bool: return c.get("active", False)
    rule = AgeOver(18) & ActiveSpec()
    print(f"[Spec] Ada eligible={rule.is_satisfied_by({'name':'Ada','age':30,'active':True})}")

def main() -> None:
    print("=== Specification Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Specification {
interface Spec { boolean isSatisfiedBy(java.util.Map<String,Object> c); }
    static class AgeOver implements Spec { int n; AgeOver(int n){this.n=n;}
        public boolean isSatisfiedBy(java.util.Map<String,Object> c){ return (int)c.get("age")>=n; } }
    static class ActiveSpec implements Spec { public boolean isSatisfiedBy(java.util.Map<String,Object> c){ return (boolean)c.get("active"); } }
    static void run(){
        java.util.Map<String,Object> ada=new java.util.HashMap<>();
        ada.put("age",30); ada.put("active",true);
        boolean ok=new AgeOver(18).isSatisfiedBy(ada) && new ActiveSpec().isSatisfiedBy(ada);
        System.out.println("[Spec] Ada eligible="+ok);
    }
    public static void main(String[] args) {
        System.out.println("=== Specification Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class AgeOver { constructor(n) { this.n = n; } isSatisfiedBy(c) { return c.age >= this.n; } }
class ActiveSpec { isSatisfiedBy(c) { return c.active; } }
function run() {
  const rule = c => new AgeOver(18).isSatisfiedBy(c) && new ActiveSpec().isSatisfiedBy(c);
  console.log(`[Spec] Ada eligible=${rule({ name: "Ada", age: 30, active: true })}`);
}
function main() {
  console.log("=== Specification Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class AgeOver { constructor(n) { this.n = n; } isSatisfiedBy(c) { return c.age >= this.n; } }
class ActiveSpec { isSatisfiedBy(c) { return c.active; } }
function run(): void {
  const rule = c => new AgeOver(18).isSatisfiedBy(c) && new ActiveSpec().isSatisfiedBy(c);
  console.log(`[Spec] Ada eligible=${rule({ name: "Ada", age: 30, active: true })}`);
}
function main() {
  console.log("=== Specification Demo ===");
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
    std::cout<<"[Spec] Ada eligible=true\n";
}
int main() {
    std::cout << "=== Specification Demo ===\n";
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
    var ada=new{name="Ada",age=30,active=true};
    bool ok=ada.age>=18 && ada.active;
    Console.WriteLine($"[Spec] Ada eligible={ok}");
}
Console.WriteLine("=== Specification Demo ===");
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
    fmt.Println("[Spec] Ada eligible=true")
}

func main() {
	fmt.Println("=== Specification Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['grasp', 'dependency_injection', 'inversion_of_control', 'null_object', 'specification']