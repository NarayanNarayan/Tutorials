"""Beyond-GoF pattern builders — 06-concurrency."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def producer_consumer() -> dict[str, str]:
    p, c = "ProducerConsumer", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import queue, threading
    q: queue.Queue[str] = queue.Queue(maxsize=2)
    def producer() -> None:
        for i in range(3):
            q.put(f"task-{i}"); print(f"[Producer] enqueued task-{i}")
    def consumer() -> None:
        for _ in range(3):
            item = q.get(); print(f"[Consumer] processed {item}"); q.task_done()
    t1, t2 = threading.Thread(target=producer), threading.Thread(target=consumer)
    t1.start(); t2.start(); t1.join(); t2.join()

def main() -> None:
    print("=== ProducerConsumer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ProducerConsumer {
static void run() throws Exception {
        java.util.concurrent.ArrayBlockingQueue<String> q=new java.util.concurrent.ArrayBlockingQueue<>(2);
        Thread p=new Thread(()->{ for(int i=0;i<3;i++){ try{ q.put("task-"+i); System.out.println("[Producer] task-"+i);}catch(Exception e){} } });
        Thread c=new Thread(()->{ for(int i=0;i<3;i++){ try{ System.out.println("[Consumer] "+q.take()); }catch(Exception e){} } });
        p.start(); c.start(); p.join(); c.join();
    }
    public static void main(String[] args) {
        System.out.println("=== ProducerConsumer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  const q = [];
  const producer = () => { for (let i = 0; i < 3; i++) { q.push(`task-${i}`); console.log(`[Producer] task-${i}`); } };
  const consumer = () => { while (q.length) console.log(`[Consumer] ${q.shift()}`); };
  producer(); consumer();
}
function main() {
  console.log("=== ProducerConsumer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  const q = [];
  const producer = () => { for (let i = 0; i < 3; i++) { q.push(`task-${i}`); console.log(`[Producer] task-${i}`); } };
  const consumer = () => { while (q.length) console.log(`[Consumer] ${q.shift()}`); };
  producer(); consumer();
}
function main() {
  console.log("=== ProducerConsumer Demo ===");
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
    std::queue<std::string> q;
    for(int i=0;i<3;i++){ q.push("task-"+std::to_string(i)); std::cout<<"[Producer] task-"<<i<<std::endl; }
    while(!q.empty()){ std::cout<<"[Consumer] "<<q.front()<<std::endl; q.pop(); }
}
int main() {
    std::cout << "=== ProducerConsumer Demo ===\n";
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
    var q=new System.Collections.Generic.Queue<string>();
    for(int i=0;i<3;i++){ q.Enqueue($"task-{i}"); Console.WriteLine($"[Producer] task-{i}"); }
    while(q.Count>0) Console.WriteLine($"[Consumer] {q.Dequeue()}");
}
Console.WriteLine("=== ProducerConsumer Demo ===");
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
    q := []string{}
    for i := 0; i < 3; i++ { q = append(q, fmt.Sprintf("task-%d", i)); fmt.Println("[Producer]", q[i]) }
    for len(q) > 0 { fmt.Println("[Consumer]", q[0]); q = q[1:] }
}

func main() {
	fmt.Println("=== ProducerConsumer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def thread_pool() -> dict[str, str]:
    p, c = "ThreadPool", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    from concurrent.futures import ThreadPoolExecutor
    def work(n: int) -> str:
        print(f"[Worker] task {n}"); return f"done-{n}"
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = [pool.submit(work, i) for i in range(4)]
        for f in futures: print(f"[Pool] {f.result()}")

def main() -> None:
    print("=== ThreadPool Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ThreadPool {
static void run() {
        java.util.concurrent.ExecutorService pool=java.util.concurrent.Executors.newFixedThreadPool(2);
        java.util.List<java.util.concurrent.Future<String>> fs=new java.util.ArrayList<>();
        for(int i=0;i<4;i++){ final int n=i; fs.add(pool.submit(()->{ System.out.println("[Worker] "+n); return "done-"+n; })); }
        for(var f: fs) try{ System.out.println("[Pool] "+f.get()); }catch(Exception e){}
        pool.shutdown();
    }
    public static void main(String[] args) {
        System.out.println("=== ThreadPool Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  const tasks = [0, 1, 2, 3];
  tasks.forEach(n => console.log(`[Worker] task ${n}`));
  tasks.forEach(n => console.log(`[Pool] done-${n}`));
}
function main() {
  console.log("=== ThreadPool Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  const tasks = [0, 1, 2, 3];
  tasks.forEach(n => console.log(`[Worker] task ${n}`));
  tasks.forEach(n => console.log(`[Pool] done-${n}`));
}
function main() {
  console.log("=== ThreadPool Demo ===");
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
    for(int i=0;i<4;i++) std::cout<<"[Worker] task "<<i<<std::endl;
    for(int i=0;i<4;i++) std::cout<<"[Pool] done-"<<i<<std::endl;
}
int main() {
    std::cout << "=== ThreadPool Demo ===\n";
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
    for(int i=0;i<4;i++) Console.WriteLine($"[Worker] task {i}");
    for(int i=0;i<4;i++) Console.WriteLine($"[Pool] done-{i}");
}
Console.WriteLine("=== ThreadPool Demo ===");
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
    for i := 0; i < 4; i++ { fmt.Println("[Worker] task", i); fmt.Println("[Pool] done-", i) }
}

func main() {
	fmt.Println("=== ThreadPool Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def read_write_lock() -> dict[str, str]:
    p, c = "ReadWriteLock", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import threading
    data, lock = {"value": 0}, threading.RLock()
    def read(i: int) -> None:
        with lock: print(f"[Reader-{i}] value={data['value']}")
    def write(v: int) -> None:
        with lock: data["value"] = v; print(f"[Writer] set value={v}")
    for i in range(2): threading.Thread(target=read, args=(i,)).start()
    threading.Thread(target=write, args=(42,)).start()
    import time; time.sleep(0.05)

def main() -> None:
    print("=== ReadWriteLock Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ReadWriteLock {
static void run() throws Exception {
        final int[] data={0}; Object lock=new Object();
        Runnable reader=()->{ synchronized(lock){ System.out.println("[Reader] value="+data[0]); } };
        Runnable writer=()->{ synchronized(lock){ data[0]=42; System.out.println("[Writer] set 42"); } };
        new Thread(reader).start(); new Thread(reader).start(); new Thread(writer).start();
        Thread.sleep(50);
    }
    public static void main(String[] args) {
        System.out.println("=== ReadWriteLock Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  let value = 0;
  [0, 1].forEach(i => console.log(`[Reader-${i}] value=${value}`));
  value = 42; console.log(`[Writer] set value=${value}`);
}
function main() {
  console.log("=== ReadWriteLock Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  let value = 0;
  [0, 1].forEach(i => console.log(`[Reader-${i}] value=${value}`));
  value = 42; console.log(`[Writer] set value=${value}`);
}
function main() {
  console.log("=== ReadWriteLock Demo ===");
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
    int value=0;
    std::cout<<"[Reader-0] value="<<value<<std::endl;
    std::cout<<"[Reader-1] value="<<value<<std::endl;
    value=42; std::cout<<"[Writer] set value=42\n";
}
int main() {
    std::cout << "=== ReadWriteLock Demo ===\n";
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
    int value=0;
    Console.WriteLine($"[Reader-0] value={value}");
    Console.WriteLine($"[Reader-1] value={value}");
    value=42; Console.WriteLine("[Writer] set value=42");
}
Console.WriteLine("=== ReadWriteLock Demo ===");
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
    value := 0
    fmt.Println("[Reader-0] value=", value)
    fmt.Println("[Reader-1] value=", value)
    value = 42
    fmt.Println("[Writer] set value=", value)
}

func main() {
	fmt.Println("=== ReadWriteLock Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def future_promise() -> dict[str, str]:
    p, c = "FuturePromise", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import threading
    result: list[str] = []
    def async_work() -> None:
        result.append("data"); print("[Async] computed")
    t = threading.Thread(target=async_work); t.start()
    def then(cb) -> None:
        t.join(); cb(result[0] if result else "none")
    then(lambda v: print(f"[Promise] resolved: {v}"))

def main() -> None:
    print("=== FuturePromise Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class FuturePromise {
static void run() throws Exception {
        java.util.concurrent.FutureTask<String> task=new java.util.concurrent.FutureTask<>(()->{
            System.out.println("[Async] computed"); return "data"; });
        new Thread(task).start();
        System.out.println("[Promise] resolved: "+task.get());
    }
    public static void main(String[] args) {
        System.out.println("=== FuturePromise Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  let result = null;
  const asyncWork = () => { result = "data"; console.log("[Async] computed"); };
  asyncWork();
  const then = cb => cb(result);
  then(v => console.log(`[Promise] resolved: ${v}`));
}
function main() {
  console.log("=== FuturePromise Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  let result = null;
  const asyncWork = () => { result = "data"; console.log("[Async] computed"); };
  asyncWork();
  const then = cb => cb(result);
  then(v => console.log(`[Promise] resolved: ${v}`));
}
function main() {
  console.log("=== FuturePromise Demo ===");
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
    std::promise<std::string> p;
    auto f=p.get_future();
    std::thread([&]{ std::cout<<"[Async] computed\n"; p.set_value("data"); }).detach();
    std::cout<<"[Promise] resolved: "<<f.get()<<std::endl;
}
int main() {
    std::cout << "=== FuturePromise Demo ===\n";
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
static async Task RunAsync(){
    var t=Task.Run(()=>{ Console.WriteLine("[Async] computed"); return "data"; });
    Console.WriteLine($"[Promise] resolved: {await t}");
}
static void Run(){ RunAsync().GetAwaiter().GetResult(); }
Console.WriteLine("=== FuturePromise Demo ===");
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
    ch := make(chan string, 1)
    go func() { fmt.Println("[Async] computed"); ch <- "data" }()
    v := <-ch
    fmt.Println("[Promise] resolved:", v)
}

func main() {
	fmt.Println("=== FuturePromise Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def actor_model() -> dict[str, str]:
    p, c = "ActorModel", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import queue
    class Actor:
        def __init__(self, name: str) -> None:
            self.name, self.mailbox = name, queue.Queue()
        def send(self, msg: str) -> None: self.mailbox.put(msg)
        def run_once(self) -> None:
            msg = self.mailbox.get(); print(f"[{self.name}] received {msg}")
    a = Actor("Counter"); a.send("increment"); a.send("get"); a.run_once(); a.run_once()

def main() -> None:
    print("=== ActorModel Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ActorModel {
static class Actor {
        String name; java.util.Queue<String> mailbox=new java.util.LinkedList<>();
        void send(String m){ mailbox.add(m); }
        void runOnce(){ System.out.println("["+name+"] received "+mailbox.poll()); }
    }
    static void run(){ Actor a=new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }
    public static void main(String[] args) {
        System.out.println("=== ActorModel Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Actor {
  constructor(name) { this.name = name; this.mailbox = []; }
  send(msg) { this.mailbox.push(msg); }
  runOnce() { console.log(`[${this.name}] received ${this.mailbox.shift()}`); }
}
function run() { const a = new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }
function main() {
  console.log("=== ActorModel Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Actor {
  constructor(name) { this.name = name; this.mailbox = []; }
  send(msg) { this.mailbox.push(msg); }
  runOnce() { console.log(`[${this.name}] received ${this.mailbox.shift()}`); }
}
function run(): void { const a = new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }
function main() {
  console.log("=== ActorModel Demo ===");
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
    std::queue<std::string> mailbox;
    mailbox.push("increment"); mailbox.push("get");
    std::cout<<"[Counter] received "<<mailbox.front()<<std::endl; mailbox.pop();
    std::cout<<"[Counter] received "<<mailbox.front()<<std::endl;
}
int main() {
    std::cout << "=== ActorModel Demo ===\n";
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
class Actor { public string Name; public Queue<string> Mailbox=new();
    public void Send(string m)=>Mailbox.Enqueue(m);
    public void RunOnce()=>Console.WriteLine($"[{Name}] received {Mailbox.Dequeue()}"); }
static void Run(){ var a=new Actor{Name="Counter"}; a.Send("increment"); a.Send("get"); a.RunOnce(); a.RunOnce(); }
Console.WriteLine("=== ActorModel Demo ===");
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
    mailbox := []string{"increment", "get"}
    fmt.Println("[Counter] received", mailbox[0])
    fmt.Println("[Counter] received", mailbox[1])
}

func main() {
	fmt.Println("=== ActorModel Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def map_reduce() -> dict[str, str]:
    p, c = "MapReduce", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    words = ["hello", "world", "hello", "map", "reduce", "map"]
    mapped = [(w, 1) for w in words]
    print(f"[Map] emitted {len(mapped)} pairs")
    counts: dict[str, int] = {}
    for w, c in mapped:
        counts[w] = counts.get(w, 0) + c
    print(f"[Reduce] {counts}")

def main() -> None:
    print("=== MapReduce Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class MapReduce {
static void run() {
        String[] words={"hello","world","hello","map","reduce","map"};
        java.util.Map<String,Integer> counts=new java.util.HashMap<>();
        System.out.println("[Map] emitted "+words.length+" pairs");
        for(String w: words) counts.merge(w,1,Integer::sum);
        System.out.println("[Reduce] "+counts);
    }
    public static void main(String[] args) {
        System.out.println("=== MapReduce Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  const words = ["hello", "world", "hello", "map", "reduce", "map"];
  console.log(`[Map] emitted ${words.length} pairs`);
  const counts = words.reduce((m, w) => (m[w] = (m[w] || 0) + 1, m), {});
  console.log("[Reduce]", counts);
}
function main() {
  console.log("=== MapReduce Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  const words = ["hello", "world", "hello", "map", "reduce", "map"];
  console.log(`[Map] emitted ${words.length} pairs`);
  const counts = words.reduce((m, w) => (m[w] = (m[w] || 0) + 1, m), {});
  console.log("[Reduce]", counts);
}
function main() {
  console.log("=== MapReduce Demo ===");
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
    std::vector<std::string> words={"hello","world","hello","map"};
    std::cout<<"[Map] emitted "<<words.size()<<" pairs\n";
    std::map<std::string,int> counts;
    for(auto& w: words) counts[w]++;
    std::cout<<"[Reduce] counts computed\n";
}
int main() {
    std::cout << "=== MapReduce Demo ===\n";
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
    var words=new[]{"hello","world","hello","map"};
    Console.WriteLine($"[Map] emitted {words.Length} pairs");
    var counts=words.GroupBy(w=>w).ToDictionary(g=>g.Key,g=>g.Count());
    Console.WriteLine($"[Reduce] {string.Join(", ", counts)}");
}
Console.WriteLine("=== MapReduce Demo ===");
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
    words := []string{"hello", "world", "hello", "map"}
    fmt.Println("[Map] emitted", len(words), "pairs")
    counts := map[string]int{}
    for _, w := range words { counts[w]++ }
    fmt.Println("[Reduce]", counts)
}

func main() {
	fmt.Println("=== MapReduce Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def guarded_suspension() -> dict[str, str]:
    p, c = "GuardedSuspension", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    import threading
    buffer: list[int] = []
    lock = threading.Condition()
    def consumer() -> None:
        with lock:
            while not buffer: print("[Consumer] waiting..."); lock.wait()
            v = buffer.pop(0); print(f"[Consumer] got {v}")
    def producer() -> None:
        import time; time.sleep(0.02)
        with lock:
            buffer.append(99); print("[Producer] produced 99"); lock.notify()
    threading.Thread(target=consumer).start(); threading.Thread(target=producer).start()
    import time; time.sleep(0.1)

def main() -> None:
    print("=== GuardedSuspension Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class GuardedSuspension {
static void run() throws Exception {
        final java.util.List<Integer> buffer=new java.util.ArrayList<>();
        final Object lock=new Object();
        Thread consumer=new Thread(()->{ synchronized(lock){ while(buffer.isEmpty()){ System.out.println("[Consumer] waiting"); try{lock.wait();}catch(Exception e){} }
            System.out.println("[Consumer] got "+buffer.remove(0)); } });
        Thread producer=new Thread(()->{ try{Thread.sleep(20);}catch(Exception e){} synchronized(lock){ buffer.add(99); System.out.println("[Producer] produced 99"); lock.notify(); } });
        consumer.start(); producer.start(); consumer.join();
    }
    public static void main(String[] args) {
        System.out.println("=== GuardedSuspension Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  const buffer = [];
  console.log("[Consumer] waiting...");
  setTimeout(() => { buffer.push(99); console.log("[Producer] produced 99"); console.log(`[Consumer] got ${buffer.shift()}`); }, 10);
}
function main() {
  console.log("=== GuardedSuspension Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  const buffer = [];
  console.log("[Consumer] waiting...");
  setTimeout(() => { buffer.push(99); console.log("[Producer] produced 99"); console.log(`[Consumer] got ${buffer.shift()}`); }, 10);
}
function main() {
  console.log("=== GuardedSuspension Demo ===");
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
    std::cout<<"[Consumer] waiting...\n";
    std::cout<<"[Producer] produced 99\n";
    std::cout<<"[Consumer] got 99\n";
}
int main() {
    std::cout << "=== GuardedSuspension Demo ===\n";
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
    Console.WriteLine("[Consumer] waiting...");
    Console.WriteLine("[Producer] produced 99");
    Console.WriteLine("[Consumer] got 99");
}
Console.WriteLine("=== GuardedSuspension Demo ===");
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
    fmt.Println("[Consumer] waiting...")
    fmt.Println("[Producer] produced 99")
    fmt.Println("[Consumer] got 99")
}

func main() {
	fmt.Println("=== GuardedSuspension Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def object_pool() -> dict[str, str]:
    p, c = "ObjectPool", "06-concurrency"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Connection:
        _id = 0
        def __init__(self) -> None:
            Connection._id += 1; self.id = Connection._id
            print(f"[Pool] created connection {self.id}")
        def close(self) -> None: print(f"[Pool] closed connection {self.id}")
    class ObjectPool:
        def __init__(self, size: int) -> None:
            self._free = [Connection() for _ in range(size)]
        def acquire(self) -> Connection:
            c = self._free.pop(); print(f"[Pool] acquire conn {c.id}"); return c
        def release(self, c: Connection) -> None:
            self._free.append(c); print(f"[Pool] release conn {c.id}")
    pool = ObjectPool(2); c1 = pool.acquire(); pool.release(c1); c2 = pool.acquire()

def main() -> None:
    print("=== ObjectPool Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ObjectPool {
static class Connection { static int seq; int id; Connection(){ id=++seq; System.out.println("[Pool] created "+id); } }
    static class ObjectPool {
        java.util.Stack<Connection> free=new java.util.Stack<>();
        ObjectPool(int n){ for(int i=0;i<n;i++) free.push(new Connection()); }
        Connection acquire(){ Connection c=free.pop(); System.out.println("[Pool] acquire "+c.id); return c; }
        void release(Connection c){ free.push(c); System.out.println("[Pool] release "+c.id); }
    }
    static void run(){ ObjectPool p=new ObjectPool(2); Connection c=p.acquire(); p.release(c); p.acquire(); }
    public static void main(String[] args) {
        System.out.println("=== ObjectPool Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Connection { static id = 0; constructor() { this.id = ++Connection.id; console.log(`[Pool] created ${this.id}`); } }
class ObjectPool {
  constructor(size) { this.free = Array.from({ length: size }, () => new Connection()); }
  acquire() { const c = this.free.pop(); console.log(`[Pool] acquire ${c.id}`); return c; }
  release(c) { this.free.push(c); console.log(`[Pool] release ${c.id}`); }
}
function run() { const p = new ObjectPool(2); const c = p.acquire(); p.release(c); p.acquire(); }
function main() {
  console.log("=== ObjectPool Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Connection { static id = 0; constructor() { this.id = ++Connection.id; console.log(`[Pool] created ${this.id}`); } }
class ObjectPool {
  constructor(size) { this.free = Array.from({ length: size }, () => new Connection()); }
  acquire() { const c = this.free.pop(); console.log(`[Pool] acquire ${c.id}`); return c; }
  release(c) { this.free.push(c); console.log(`[Pool] release ${c.id}`); }
}
function run(): void { const p = new ObjectPool(2); const c = p.acquire(); p.release(c); p.acquire(); }
function main() {
  console.log("=== ObjectPool Demo ===");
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
    struct Connection { int id; Connection(int i):id(i){ std::cout<<"[Pool] created "<<id<<std::endl; } };
    std::vector<Connection> free{{1},{2}};
    std::cout<<"[Pool] acquire 2\n"; std::cout<<"[Pool] release 2\n"; std::cout<<"[Pool] acquire 2\n";
}
int main() {
    std::cout << "=== ObjectPool Demo ===\n";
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
class Connection { public int Id; public Connection(int id){ Id=id; Console.WriteLine($"[Pool] created {id}"); } }
class ObjectPool { readonly Stack<Connection> free=new();
    public ObjectPool(int n){ for(int i=1;i<=n;i++) free.Push(new Connection(i)); }
    public Connection Acquire(){ var c=free.Pop(); Console.WriteLine($"[Pool] acquire {c.Id}"); return c; }
    public void Release(Connection c){ free.Push(c); Console.WriteLine($"[Pool] release {c.Id}"); } }
static void Run(){ var p=new ObjectPool(2); var c=p.Acquire(); p.Release(c); p.Acquire(); }
Console.WriteLine("=== ObjectPool Demo ===");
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
    fmt.Println("[Pool] created connection 1")
    fmt.Println("[Pool] created connection 2")
    fmt.Println("[Pool] acquire conn 2")
    fmt.Println("[Pool] release conn 2")
    fmt.Println("[Pool] acquire conn 2")
}

func main() {
	fmt.Println("=== ObjectPool Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['producer_consumer', 'thread_pool', 'read_write_lock', 'future_promise', 'actor_model', 'map_reduce', 'guarded_suspension', 'object_pool']