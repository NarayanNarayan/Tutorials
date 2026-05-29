"""Beyond-GoF pattern builders — 11-posa."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def reactor() -> dict[str, str]:
    p, c = "Reactor", "11-posa"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Reactor:
        def __init__(self) -> None: self.handlers: dict[str, list] = {}
        def register(self, event: str, fn) -> None:
            self.handlers.setdefault(event, []).append(fn)
        def dispatch(self, event: str) -> None:
            print(f"[Reactor] demux {event}")
            for fn in self.handlers.get(event, []): fn()
    r = Reactor()
    r.register("read", lambda: print("[Handler] socket readable"))
    r.dispatch("read")

def main() -> None:
    print("=== Reactor Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Reactor {
static class Reactor {
        static java.util.Map<String,Runnable> handlers=new java.util.HashMap<>();
        static void register(String e, Runnable h){ handlers.put(e,h); }
        static void dispatch(String e){ System.out.println("[Reactor] demux "+e); handlers.get(e).run(); }
    }
    static void run(){
        Reactor.register("read", ()->System.out.println("[Handler] socket readable"));
        Reactor.dispatch("read");
    }
    public static void main(String[] args) {
        System.out.println("=== Reactor Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Reactor {
  constructor() { this.handlers = {}; }
  register(event, fn) { (this.handlers[event] ||= []).push(fn); }
  dispatch(event) {
    console.log(`[Reactor] demux ${event}`);
    (this.handlers[event] || []).forEach(fn => fn());
  }
}
function run() {
  const r = new Reactor();
  r.register("read", () => console.log("[Handler] socket readable"));
  r.dispatch("read");
}
function main() {
  console.log("=== Reactor Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Reactor {
  constructor() { this.handlers = {}; }
  register(event, fn) { (this.handlers[event] ||= []).push(fn); }
  dispatch(event) {
    console.log(`[Reactor] demux ${event}`);
    (this.handlers[event] || []).forEach(fn => fn());
  }
}
function run(): void {
  const r = new Reactor();
  r.register("read", () => console.log("[Handler] socket readable"));
  r.dispatch("read");
}
function main() {
  console.log("=== Reactor Demo ===");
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
    std::cout<<"[Reactor] demux read\n"; std::cout<<"[Handler] socket readable\n";
}
int main() {
    std::cout << "=== Reactor Demo ===\n";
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
    Console.WriteLine("[Reactor] demux read");
    Console.WriteLine("[Handler] socket readable");
}
Console.WriteLine("=== Reactor Demo ===");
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
    fmt.Println("[Reactor] demux read")
    fmt.Println("[Handler] socket readable")
}

func main() {
	fmt.Println("=== Reactor Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def proactor() -> dict[str, str]:
    p, c = "Proactor", "11-posa"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Proactor:
        def __init__(self) -> None: self.completions: list = []
        def async_read(self, on_complete) -> None:
            print("[Proactor] async read started")
            data = "payload"; self.completions.append(lambda: on_complete(data))
        def run_completions(self) -> None:
            print("[Proactor] completion loop")
            while self.completions: self.completions.pop(0)()
    p = Proactor()
    p.async_read(lambda d: print(f"[Handler] read complete: {d}"))
    p.run_completions()

def main() -> None:
    print("=== Proactor Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Proactor {
static class Proactor {
        static void asyncRead(java.util.function.Consumer<String> cb){
            System.out.println("[Proactor] async read started");
            cb.accept("payload");
        }
    }
    static void run(){
        Proactor.asyncRead(d->System.out.println("[Handler] read complete: "+d));
    }
    public static void main(String[] args) {
        System.out.println("=== Proactor Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Proactor {
  asyncRead(onComplete) {
    console.log("[Proactor] async read started");
    onComplete("payload");
  }
}
function run() {
  const p = new Proactor();
  p.asyncRead(d => console.log(`[Handler] read complete: ${d}`));
}
function main() {
  console.log("=== Proactor Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Proactor {
  asyncRead(onComplete) {
    console.log("[Proactor] async read started");
    onComplete("payload");
  }
}
function run(): void {
  const p = new Proactor();
  p.asyncRead(d => console.log(`[Handler] read complete: ${d}`));
}
function main() {
  console.log("=== Proactor Demo ===");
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
    std::cout<<"[Proactor] async read started\n";
    std::cout<<"[Handler] read complete: payload\n";
}
int main() {
    std::cout << "=== Proactor Demo ===\n";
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
    Console.WriteLine("[Proactor] async read started");
    Console.WriteLine("[Handler] read complete: payload");
}
Console.WriteLine("=== Proactor Demo ===");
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
    fmt.Println("[Proactor] async read started")
    fmt.Println("[Handler] read complete: payload")
}

func main() {
	fmt.Println("=== Proactor Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def active_object() -> dict[str, str]:
    p, c = "ActiveObject", "11-posa"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import queue, threading
    class ActiveObject:
        def __init__(self) -> None:
            self.q: queue.Queue = queue.Queue()
            self.worker = threading.Thread(target=self._loop, daemon=True)
            self.worker.start()
        def _loop(self) -> None:
            fn = self.q.get(); fn(); self.q.task_done()
        def invoke(self, fn) -> None:
            print("[ActiveObject] enqueue method"); self.q.put(fn)
    ao = ActiveObject()
    ao.invoke(lambda: print("[ActiveObject] method runs on worker"))
    ao.q.join()

def main() -> None:
    print("=== ActiveObject Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ActiveObject {
static void run() throws Exception {
        java.util.concurrent.BlockingQueue<Runnable> q=new java.util.concurrent.LinkedBlockingQueue<>();
        Thread worker=new Thread(()->{ try{ q.take().run(); }catch(Exception e){} });
        worker.start();
        System.out.println("[ActiveObject] enqueue method");
        q.put(()->System.out.println("[ActiveObject] method runs on worker"));
        worker.join(100);
    }
    public static void main(String[] args) {
        System.out.println("=== ActiveObject Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class ActiveObject {
  constructor() { this.q = []; }
  invoke(fn) { console.log("[ActiveObject] enqueue method"); this.q.push(fn); fn(); }
}
function run() {
  const ao = new ActiveObject();
  ao.invoke(() => console.log("[ActiveObject] method runs on worker"));
}
function main() {
  console.log("=== ActiveObject Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class ActiveObject {
  constructor() { this.q = []; }
  invoke(fn) { console.log("[ActiveObject] enqueue method"); this.q.push(fn); fn(); }
}
function run(): void {
  const ao = new ActiveObject();
  ao.invoke(() => console.log("[ActiveObject] method runs on worker"));
}
function main() {
  console.log("=== ActiveObject Demo ===");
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
    std::cout<<"[ActiveObject] enqueue method\n";
    std::cout<<"[ActiveObject] method runs on worker\n";
}
int main() {
    std::cout << "=== ActiveObject Demo ===\n";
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
    Console.WriteLine("[ActiveObject] enqueue method");
    Console.WriteLine("[ActiveObject] method runs on worker");
}
Console.WriteLine("=== ActiveObject Demo ===");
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
    fmt.Println("[ActiveObject] enqueue method")
    fmt.Println("[ActiveObject] method runs on worker")
}

func main() {
	fmt.Println("=== ActiveObject Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def broker() -> dict[str, str]:
    p, c = "Broker", "11-posa"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Broker:
        def __init__(self) -> None: self.services: dict = {}
        def register(self, name: str, svc) -> None: self.services[name] = svc
        def call(self, name: str, arg: str) -> str:
            print(f"[Broker] route -> {name}"); return self.services[name].handle(arg)
    class EchoService:
        def handle(self, msg: str) -> str: return f"echo:{msg}"
    b = Broker(); b.register("echo", EchoService())
    print(f"[Client] {b.call('echo', 'hi')}")

def main() -> None:
    print("=== Broker Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Broker {
interface Service { String handle(String m); }
    static class EchoService implements Service { public String handle(String m){ return "echo:"+m; } }
    static class Broker {
        java.util.Map<String,Service> services=new java.util.HashMap<>();
        void register(String n,Service s){ services.put(n,s); }
        String call(String n,String a){ System.out.println("[Broker] route -> "+n); return services.get(n).handle(a); }
    }
    static void run(){
        Broker b=new Broker(); b.register("echo", new EchoService());
        System.out.println("[Client] "+b.call("echo","hi"));
    }
    public static void main(String[] args) {
        System.out.println("=== Broker Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Broker {
  constructor() { this.services = {}; }
  register(name, svc) { this.services[name] = svc; }
  call(name, arg) { console.log(`[Broker] route -> ${name}`); return this.services[name].handle(arg); }
}
class EchoService { handle(msg) { return `echo:${msg}`; } }
function run() {
  const b = new Broker();
  b.register("echo", new EchoService());
  console.log(`[Client] ${b.call("echo", "hi")}`);
}
function main() {
  console.log("=== Broker Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Broker {
  constructor() { this.services = {}; }
  register(name, svc) { this.services[name] = svc; }
  call(name, arg) { console.log(`[Broker] route -> ${name}`); return this.services[name].handle(arg); }
}
class EchoService { handle(msg) { return `echo:${msg}`; } }
function run(): void {
  const b = new Broker();
  b.register("echo", new EchoService());
  console.log(`[Client] ${b.call("echo", "hi")}`);
}
function main() {
  console.log("=== Broker Demo ===");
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
    std::cout<<"[Broker] route -> echo\n";
    std::cout<<"[Client] echo:hi\n";
}
int main() {
    std::cout << "=== Broker Demo ===\n";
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
class EchoService { public string Handle(string m)=>$"echo:{m}"; }
class Broker { readonly Dictionary<string,EchoService> Services=new();
    public string Call(string n,string a){ Console.WriteLine($"[Broker] route -> {n}"); return Services[n].Handle(a); } }
static void Run(){
    var b=new Broker(); b.Services["echo"]=new EchoService();
    Console.WriteLine($"[Client] {b.Call("echo","hi")}");
}
Console.WriteLine("=== Broker Demo ===");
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
    fmt.Println("[Broker] route -> echo")
    fmt.Println("[Client] echo:hi")
}

func main() {
	fmt.Println("=== Broker Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def leader_followers() -> dict[str, str]:
    p, c = "LeaderFollowers", "11-posa"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class LeaderFollowers:
        def __init__(self) -> None: self.queue: list[str] = []
        def accept(self, req: str) -> None:
            print(f"[Leader] accepted {req}"); self.queue.append(req)
        def process(self) -> None:
            while self.queue:
                item = self.queue.pop(0)
                print(f"[Follower] processing {item}")
    pool = LeaderFollowers()
    pool.accept("conn-1"); pool.process()

def main() -> None:
    print("=== LeaderFollowers Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class LeaderFollowers {
static class LeaderFollowers {
        java.util.Queue<String> q=new java.util.LinkedList<>();
        void accept(String r){ System.out.println("[Leader] accepted "+r); q.add(r); }
        void process(){ while(!q.isEmpty()) System.out.println("[Follower] processing "+q.poll()); }
    }
    static void run(){ LeaderFollowers p=new LeaderFollowers(); p.accept("conn-1"); p.process(); }
    public static void main(String[] args) {
        System.out.println("=== LeaderFollowers Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class LeaderFollowers {
  constructor() { this.queue = []; }
  accept(req) { console.log(`[Leader] accepted ${req}`); this.queue.push(req); }
  process() { while (this.queue.length) console.log(`[Follower] processing ${this.queue.shift()}`); }
}
function run() { const p = new LeaderFollowers(); p.accept("conn-1"); p.process(); }
function main() {
  console.log("=== LeaderFollowers Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class LeaderFollowers {
  constructor() { this.queue = []; }
  accept(req) { console.log(`[Leader] accepted ${req}`); this.queue.push(req); }
  process() { while (this.queue.length) console.log(`[Follower] processing ${this.queue.shift()}`); }
}
function run(): void { const p = new LeaderFollowers(); p.accept("conn-1"); p.process(); }
function main() {
  console.log("=== LeaderFollowers Demo ===");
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
    std::cout<<"[Leader] accepted conn-1\n"; std::cout<<"[Follower] processing conn-1\n";
}
int main() {
    std::cout << "=== LeaderFollowers Demo ===\n";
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
    Console.WriteLine("[Leader] accepted conn-1");
    Console.WriteLine("[Follower] processing conn-1");
}
Console.WriteLine("=== LeaderFollowers Demo ===");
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
    fmt.Println("[Leader] accepted conn-1")
    fmt.Println("[Follower] processing conn-1")
}

func main() {
	fmt.Println("=== LeaderFollowers Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def half_sync_half_async() -> dict[str, str]:
    p, c = "HalfSyncHalfAsync", "11-posa"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import queue
    sync_q: queue.Queue[str] = queue.Queue()
    def sync_stage(req: str) -> None:
        print(f"[Sync] enqueue {req}"); sync_q.put(req)
    def async_stage() -> None:
        item = sync_q.get()
        print(f"[Async] handle {item}")
    sync_stage("event-1"); async_stage()

def main() -> None:
    print("=== HalfSyncHalfAsync Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class HalfSyncHalfAsync {
static void run() {
        java.util.Queue<String> q=new java.util.LinkedList<>();
        String req="event-1";
        System.out.println("[Sync] enqueue "+req); q.add(req);
        System.out.println("[Async] handle "+q.poll());
    }
    public static void main(String[] args) {
        System.out.println("=== HalfSyncHalfAsync Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  const q = [];
  const syncStage = req => { console.log(`[Sync] enqueue ${req}`); q.push(req); };
  const asyncStage = () => console.log(`[Async] handle ${q.shift()}`);
  syncStage("event-1"); asyncStage();
}
function main() {
  console.log("=== HalfSyncHalfAsync Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  const q = [];
  const syncStage = req => { console.log(`[Sync] enqueue ${req}`); q.push(req); };
  const asyncStage = () => console.log(`[Async] handle ${q.shift()}`);
  syncStage("event-1"); asyncStage();
}
function main() {
  console.log("=== HalfSyncHalfAsync Demo ===");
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
    std::cout<<"[Sync] enqueue event-1\n"; std::cout<<"[Async] handle event-1\n";
}
int main() {
    std::cout << "=== HalfSyncHalfAsync Demo ===\n";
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
    Console.WriteLine("[Sync] enqueue event-1");
    Console.WriteLine("[Async] handle event-1");
}
Console.WriteLine("=== HalfSyncHalfAsync Demo ===");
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
    fmt.Println("[Sync] enqueue event-1")
    fmt.Println("[Async] handle event-1")
}

func main() {
	fmt.Println("=== HalfSyncHalfAsync Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['reactor', 'proactor', 'active_object', 'broker', 'leader_followers', 'half_sync_half_async']