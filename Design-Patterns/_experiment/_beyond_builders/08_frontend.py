"""Beyond-GoF pattern builders — 08-frontend."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def flux_redux() -> dict[str, str]:
    p, c = "FluxRedux", "08-frontend"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Store:
        def __init__(self) -> None: self.state = {"count": 0}
        def reduce(self, action: str) -> None:
            if action == "INC": self.state["count"] += 1
            print(f"[Store] {action} -> count={self.state['count']}")
        def dispatch(self, action: str) -> None: self.reduce(action)
    s = Store(); s.dispatch("INC"); s.dispatch("INC")

def main() -> None:
    print("=== FluxRedux Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class FluxRedux {
static class Store { int count=0;
        void dispatch(String a){ if(a.equals("INC")) count++; System.out.println("[Store] "+a+" -> count="+count); } }
    static void run(){ Store s=new Store(); s.dispatch("INC"); s.dispatch("INC"); }
    public static void main(String[] args) {
        System.out.println("=== FluxRedux Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Store {
  constructor() { this.state = { count: 0 }; }
  dispatch(action) {
    if (action === "INC") this.state.count++;
    console.log(`[Store] ${action} -> count=${this.state.count}`);
  }
}
function run() { const s = new Store(); s.dispatch("INC"); s.dispatch("INC"); }
function main() {
  console.log("=== FluxRedux Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Store {
  constructor() { this.state = { count: 0 }; }
  dispatch(action) {
    if (action === "INC") this.state.count++;
    console.log(`[Store] ${action} -> count=${this.state.count}`);
  }
}
function run(): void { const s = new Store(); s.dispatch("INC"); s.dispatch("INC"); }
function main() {
  console.log("=== FluxRedux Demo ===");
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
    int count=0;
    auto dispatch=[&](const std::string& a){ if(a=="INC") count++; std::cout<<"[Store] "<<a<<" -> count="<<count<<std::endl; };
    dispatch("INC"); dispatch("INC");
}
int main() {
    std::cout << "=== FluxRedux Demo ===\n";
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
class Store { public int Count; public void Dispatch(string a){ if(a=="INC") Count++; Console.WriteLine($"[Store] {a} -> count={Count}"); } }
static void Run(){ var s=new Store(); s.Dispatch("INC"); s.Dispatch("INC"); }
Console.WriteLine("=== FluxRedux Demo ===");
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
    count := 0
    dispatch := func(a string) { if a == "INC" { count++ }; fmt.Printf("[Store] %s -> count=%d\n", a, count) }
    dispatch("INC"); dispatch("INC")
}

func main() {
	fmt.Println("=== FluxRedux Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def container_presentational() -> dict[str, str]:
    p, c = "ContainerPresentational", "08-frontend"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class UserList:
        def __init__(self, props: dict) -> None: self.props = props
        def render(self) -> None: print(f"[Presentational] users={self.props['users']}")
    class UserListContainer:
        def load(self) -> UserList:
            users = ["Ada", "Lin"]; print("[Container] fetched users")
            return UserList({"users": users})
    UserListContainer().load().render()

def main() -> None:
    print("=== ContainerPresentational Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ContainerPresentational {
static class UserList { java.util.List<String> users; UserList(java.util.List<String> u){users=u;}
        void render(){ System.out.println("[Presentational] users="+users); } }
    static class UserListContainer { UserList load(){
        System.out.println("[Container] fetched users");
        return new UserList(java.util.Arrays.asList("Ada","Lin")); } }
    static void run(){ new UserListContainer().load().render(); }
    public static void main(String[] args) {
        System.out.println("=== ContainerPresentational Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class UserList {
  constructor(props) { this.users = props.users; }
  render() { console.log(`[Presentational] users=${this.users}`); }
}
class UserListContainer {
  load() { console.log("[Container] fetched users"); return new UserList({ users: ["Ada", "Lin"] }); }
}
function run() { new UserListContainer().load().render(); }
function main() {
  console.log("=== ContainerPresentational Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class UserList {
  constructor(props) { this.users = props.users; }
  render() { console.log(`[Presentational] users=${this.users}`); }
}
class UserListContainer {
  load() { console.log("[Container] fetched users"); return new UserList({ users: ["Ada", "Lin"] }); }
}
function run(): void { new UserListContainer().load().render(); }
function main() {
  console.log("=== ContainerPresentational Demo ===");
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
    std::cout<<"[Container] fetched users\n";
    std::cout<<"[Presentational] users=[Ada, Lin]\n";
}
int main() {
    std::cout << "=== ContainerPresentational Demo ===\n";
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
    Console.WriteLine("[Container] fetched users");
    Console.WriteLine("[Presentational] users=Ada,Lin");
}
Console.WriteLine("=== ContainerPresentational Demo ===");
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
    fmt.Println("[Container] fetched users")
    fmt.Println("[Presentational] users=[Ada Lin]")
}

func main() {
	fmt.Println("=== ContainerPresentational Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def optimistic_ui() -> dict[str, str]:
    p, c = "OptimisticUI", "08-frontend"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    ui = {"likes": 10}
    def optimistic_like() -> None:
        prev = ui["likes"]; ui["likes"] += 1
        print(f"[UI] optimistic likes={ui['likes']}")
        ok = False
        if not ok:
            ui["likes"] = prev; print(f"[UI] rollback likes={ui['likes']}")
    optimistic_like()

def main() -> None:
    print("=== OptimisticUI Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class OptimisticUI {
static void run() {
        int likes=10, prev=likes; likes++; System.out.println("[UI] optimistic likes="+likes);
        likes=prev; System.out.println("[UI] rollback likes="+likes);
    }
    public static void main(String[] args) {
        System.out.println("=== OptimisticUI Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
function run() {
  let likes = 10;
  const prev = likes; likes++;
  console.log(`[UI] optimistic likes=${likes}`);
  likes = prev;
  console.log(`[UI] rollback likes=${likes}`);
}
function main() {
  console.log("=== OptimisticUI Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
function run(): void {
  let likes = 10;
  const prev = likes; likes++;
  console.log(`[UI] optimistic likes=${likes}`);
  likes = prev;
  console.log(`[UI] rollback likes=${likes}`);
}
function main() {
  console.log("=== OptimisticUI Demo ===");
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
    int likes=10, prev=likes; likes++; std::cout<<"[UI] optimistic likes="<<likes<<std::endl;
    likes=prev; std::cout<<"[UI] rollback likes="<<likes<<std::endl;
}
int main() {
    std::cout << "=== OptimisticUI Demo ===\n";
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
    int likes=10, prev=likes; likes++; Console.WriteLine($"[UI] optimistic likes={likes}");
    likes=prev; Console.WriteLine($"[UI] rollback likes={likes}");
}
Console.WriteLine("=== OptimisticUI Demo ===");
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
    likes := 10
    prev := likes
    likes++
    fmt.Println("[UI] optimistic likes=", likes)
    likes = prev
    fmt.Println("[UI] rollback likes=", likes)
}

func main() {
	fmt.Println("=== OptimisticUI Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def infinite_scroll() -> dict[str, str]:
    p, c = "InfiniteScroll", "08-frontend"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class PaginatedLoader:
        def __init__(self, page_size: int) -> None:
            self.page_size, self.page = page_size, 0
            self.data = list(range(1, 21))
        def load_more(self) -> list[int]:
            start = self.page * self.page_size
            chunk = self.data[start:start + self.page_size]
            self.page += 1
            print(f"[Scroll] loaded page {self.page} items={chunk}"); return chunk
    loader = PaginatedLoader(5)
    loader.load_more(); loader.load_more()

def main() -> None:
    print("=== InfiniteScroll Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class InfiniteScroll {
static class PaginatedLoader {
        int page=0, pageSize=5; int[] data={1,2,3,4,5,6,7,8,9,10};
        void loadMore(){ page++; System.out.println("[Scroll] loaded page "+page); }
    }
    static void run(){ PaginatedLoader l=new PaginatedLoader(); l.loadMore(); l.loadMore(); }
    public static void main(String[] args) {
        System.out.println("=== InfiniteScroll Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class PaginatedLoader {
  constructor(pageSize) { this.pageSize = pageSize; this.page = 0; this.data = [...Array(20)].map((_, i) => i + 1); }
  loadMore() {
    const start = this.page * this.pageSize;
    const chunk = this.data.slice(start, start + this.pageSize);
    this.page++;
    console.log(`[Scroll] loaded page ${this.page} items=${chunk}`);
    return chunk;
  }
}
function run() { const l = new PaginatedLoader(5); l.loadMore(); l.loadMore(); }
function main() {
  console.log("=== InfiniteScroll Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class PaginatedLoader {
  constructor(pageSize) { this.pageSize = pageSize; this.page = 0; this.data = [...Array(20)].map((_, i) => i + 1); }
  loadMore() {
    const start = this.page * this.pageSize;
    const chunk = this.data.slice(start, start + this.pageSize);
    this.page++;
    console.log(`[Scroll] loaded page ${this.page} items=${chunk}`);
    return chunk;
  }
}
function run(): void { const l = new PaginatedLoader(5); l.loadMore(); l.loadMore(); }
function main() {
  console.log("=== InfiniteScroll Demo ===");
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
    std::cout<<"[Scroll] loaded page 1 items=1..5\n";
    std::cout<<"[Scroll] loaded page 2 items=6..10\n";
}
int main() {
    std::cout << "=== InfiniteScroll Demo ===\n";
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
    Console.WriteLine("[Scroll] loaded page 1 items=1..5");
    Console.WriteLine("[Scroll] loaded page 2 items=6..10");
}
Console.WriteLine("=== InfiniteScroll Demo ===");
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
    fmt.Println("[Scroll] loaded page 1 items=[1 2 3 4 5]")
    fmt.Println("[Scroll] loaded page 2 items=[6 7 8 9 10]")
}

func main() {
	fmt.Println("=== InfiniteScroll Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def realtime_push() -> dict[str, str]:
    p, c = "RealtimePush", "08-frontend"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class EventStream:
        def __init__(self) -> None: self._subs: list = []
        def subscribe(self, fn) -> None: self._subs.append(fn)
        def push(self, event: dict) -> None:
            print(f"[Stream] push {event}")
            for fn in self._subs: fn(event)
    stream = EventStream()
    stream.subscribe(lambda e: print(f"[Client] SSE received {e['type']}"))
    stream.push({"type": "price_update", "value": 42.5})

def main() -> None:
    print("=== RealtimePush Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class RealtimePush {
static class EventStream {
        static void push(java.util.Map<String,Object> e){
            System.out.println("[Stream] push "+e);
            System.out.println("[Client] SSE received "+e.get("type"));
        }
    }
    static void run(){
        java.util.Map<String,Object> e=new java.util.HashMap<>();
        e.put("type","price_update"); e.put("value",42.5);
        EventStream.push(e);
    }
    public static void main(String[] args) {
        System.out.println("=== RealtimePush Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class EventStream {
  constructor() { this.subs = []; }
  subscribe(fn) { this.subs.push(fn); }
  push(event) {
    console.log(`[Stream] push`, event);
    this.subs.forEach(fn => fn(event));
  }
}
function run() {
  const s = new EventStream();
  s.subscribe(e => console.log(`[Client] SSE received ${e.type}`));
  s.push({ type: "price_update", value: 42.5 });
}
function main() {
  console.log("=== RealtimePush Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class EventStream {
  constructor() { this.subs = []; }
  subscribe(fn) { this.subs.push(fn); }
  push(event) {
    console.log(`[Stream] push`, event);
    this.subs.forEach(fn => fn(event));
  }
}
function run(): void {
  const s = new EventStream();
  s.subscribe(e => console.log(`[Client] SSE received ${e.type}`));
  s.push({ type: "price_update", value: 42.5 });
}
function main() {
  console.log("=== RealtimePush Demo ===");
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
    std::cout<<"[Stream] push price_update\n";
    std::cout<<"[Client] SSE received price_update\n";
}
int main() {
    std::cout << "=== RealtimePush Demo ===\n";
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
    var e=new{type="price_update",value=42.5};
    Console.WriteLine($"[Stream] push {e}");
    Console.WriteLine("[Client] SSE received price_update");
}
Console.WriteLine("=== RealtimePush Demo ===");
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
    fmt.Println("[Stream] push map[type:price_update value:42.5]")
    fmt.Println("[Client] SSE received price_update")
}

func main() {
	fmt.Println("=== RealtimePush Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['flux_redux', 'container_presentational', 'optimistic_ui', 'infinite_scroll', 'realtime_push']