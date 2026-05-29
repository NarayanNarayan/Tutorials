"""Beyond-GoF pattern builders — 05-architecture."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def mvc() -> dict[str, str]:
    p, c = "MVC", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrderModel:
        def __init__(self) -> None: self.total = 0.0
        def add(self, v: float) -> None: self.total += v
    class OrderView:
        def render(self, total: float) -> None: print(f"[View] order total=${total:.2f}")
    class OrderController:
        def __init__(self, m: OrderModel, v: OrderView) -> None: self.m, self.v = m, v
        def add_item(self, v: float) -> None:
            self.m.add(v); self.v.render(self.m.total)
    c = OrderController(OrderModel(), OrderView()); c.add_item(25); c.add_item(10)

def main() -> None:
    print("=== MVC Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class MVC {
static class OrderModel { double total; void add(double v){ total+=v; } }
    static class OrderView { void render(double t){ System.out.printf("[View] total=$%.2f%n",t); } }
    static class OrderController { OrderModel m; OrderView v;
        OrderController(OrderModel m,OrderView v){this.m=m;this.v=v;}
        void addItem(double x){ m.add(x); v.render(m.total);} }
    static void run(){ new OrderController(new OrderModel(),new OrderView()).addItem(25); }
    public static void main(String[] args) {
        System.out.println("=== MVC Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class OrderModel { constructor() { this.total=0; } add(v) { this.total+=v; } }
class OrderView { render(t) { console.log(`[View] total=$${t}`); } }
class OrderController { constructor(m,v) { this.m=m; this.v=v; } addItem(x) { this.m.add(x); this.v.render(this.m.total); } }
function run() { new OrderController(new OrderModel(), new OrderView()).addItem(25); }
function main() {
  console.log("=== MVC Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class OrderModel { constructor() { this.total=0; } add(v) { this.total+=v; } }
class OrderView { render(t) { console.log(`[View] total=$${t}`); } }
class OrderController { constructor(m,v) { this.m=m; this.v=v; } addItem(x) { this.m.add(x); this.v.render(this.m.total); } }
function run(): void { new OrderController(new OrderModel(), new OrderView()).addItem(25); }
function main() {
  console.log("=== MVC Demo ===");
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
    struct OrderModel { double total=0; void add(double v){ total+=v; } };
    struct OrderView { void render(double t){ std::cout<<"[View] total=$"<<t<<std::endl; } };
    struct OrderController { OrderModel* m; OrderView* v; void add(double x){ m->add(x); v->render(m->total);} };
    OrderModel m; OrderView v; OrderController c{&m,&v}; c.add(25);
}
int main() {
    std::cout << "=== MVC Demo ===\n";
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
class OrderModel { public double Total; public void Add(double v)=>Total+=v; }
class OrderView { public void Render(double t)=>Console.WriteLine($"[View] total=${t}"); }
class OrderController { readonly OrderModel m; readonly OrderView v;
    public OrderController(OrderModel m,OrderView v){this.m=m;this.v=v;}
    public void AddItem(double x){ m.Add(x); v.Render(m.Total);} }
static void Run(){ new OrderController(new OrderModel(),new OrderView()).AddItem(25); }
Console.WriteLine("=== MVC Demo ===");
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
    total := 0.0
    add := func(v float64) { total += v; fmt.Printf("[View] total=$%.0f\n", total) }
    add(25); add(10)
}

func main() {
	fmt.Println("=== MVC Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def mvp() -> dict[str, str]:
    p, c = "MVP", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class PassiveView:
        def show(self, msg: str) -> None: print(f"[View] {msg}")
    class LoginPresenter:
        def __init__(self, view: PassiveView) -> None: self.view = view
        def login(self, user: str, pwd: str) -> None:
            ok = user == "ada" and pwd == "secret"
            self.view.show("OK" if ok else "Invalid credentials")
    LoginPresenter(PassiveView()).login("ada", "secret")

def main() -> None:
    print("=== MVP Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class MVP {
static class PassiveView { void show(String m){ System.out.println("[View] "+m); } }
    static class LoginPresenter { PassiveView view; LoginPresenter(PassiveView v){view=v;}
        void login(String u,String p){ view.show(u.equals("ada")&&p.equals("secret")?"OK":"Invalid"); } }
    static void run(){ new LoginPresenter(new PassiveView()).login("ada","secret"); }
    public static void main(String[] args) {
        System.out.println("=== MVP Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class PassiveView { show(m) { console.log(`[View] ${m}`); } }
class LoginPresenter {
  constructor(view) { this.view = view; }
  login(u, p) { this.view.show(u === "ada" && p === "secret" ? "OK" : "Invalid"); }
}
function run() { new LoginPresenter(new PassiveView()).login("ada", "secret"); }
function main() {
  console.log("=== MVP Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class PassiveView { show(m) { console.log(`[View] ${m}`); } }
class LoginPresenter {
  constructor(view) { this.view = view; }
  login(u, p) { this.view.show(u === "ada" && p === "secret" ? "OK" : "Invalid"); }
}
function run(): void { new LoginPresenter(new PassiveView()).login("ada", "secret"); }
function main() {
  console.log("=== MVP Demo ===");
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
    struct PassiveView { void show(const std::string& m){ std::cout<<"[View] "<<m<<std::endl; } };
    struct LoginPresenter { PassiveView* v; void login(const std::string& u,const std::string& p){
        v->show(u=="ada"&&p=="secret"?"OK":"Invalid"); } };
    PassiveView view; LoginPresenter p{&view}; p.login("ada","secret");
}
int main() {
    std::cout << "=== MVP Demo ===\n";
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
class PassiveView { public void Show(string m)=>Console.WriteLine($"[View] {m}"); }
class LoginPresenter { readonly PassiveView view; public LoginPresenter(PassiveView v)=>view=v;
    public void Login(string u,string p)=>view.Show(u=="ada"&&p=="secret"?"OK":"Invalid"); }
static void Run(){ new LoginPresenter(new PassiveView()).Login("ada","secret"); }
Console.WriteLine("=== MVP Demo ===");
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
    show := func(m string) { fmt.Println("[View]", m) }
    login := func(u, p string) {
        if u == "ada" && p == "secret" { show("OK") } else { show("Invalid") }
    }
    login("ada", "secret")
}

func main() {
	fmt.Println("=== MVP Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def mvvm() -> dict[str, str]:
    p, c = "MVVM", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class MockView:
        def bind(self, prop: str, value) -> None: print(f"[View] bind {prop}={value}")
    class LoginViewModel:
        def __init__(self) -> None: self.username, self.is_valid = "", False
        def set_username(self, v: str) -> None:
            self.username = v; self.is_valid = len(v) >= 3
    vm = LoginViewModel(); view = MockView()
    vm.set_username("ada"); view.bind("username", vm.username); view.bind("isValid", vm.is_valid)

def main() -> None:
    print("=== MVVM Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class MVVM {
static class MockView { void bind(String p,Object v){ System.out.println("[View] bind "+p+"="+v); } }
    static class LoginViewModel { String username=""; boolean isValid;
        void setUsername(String v){ username=v; isValid=v.length()>=3; } }
    static void run(){
        LoginViewModel vm=new LoginViewModel(); MockView view=new MockView();
        vm.setUsername("ada"); view.bind("username",vm.username); view.bind("isValid",vm.isValid);
    }
    public static void main(String[] args) {
        System.out.println("=== MVVM Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class MockView { bind(p, v) { console.log(`[View] bind ${p}=${v}`); } }
class LoginViewModel {
  constructor() { this.username = ""; this.isValid = false; }
  setUsername(v) { this.username = v; this.isValid = v.length >= 3; }
}
function run() {
  const vm = new LoginViewModel(); const view = new MockView();
  vm.setUsername("ada"); view.bind("username", vm.username); view.bind("isValid", vm.isValid);
}
function main() {
  console.log("=== MVVM Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class MockView { bind(p, v) { console.log(`[View] bind ${p}=${v}`); } }
class LoginViewModel {
  constructor() { this.username = ""; this.isValid = false; }
  setUsername(v) { this.username = v; this.isValid = v.length >= 3; }
}
function run(): void {
  const vm = new LoginViewModel(); const view = new MockView();
  vm.setUsername("ada"); view.bind("username", vm.username); view.bind("isValid", vm.isValid);
}
function main() {
  console.log("=== MVVM Demo ===");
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
    struct MockView { void bind(const std::string& p,const std::string& v){ std::cout<<"[View] bind "<<p<<"="<<v<<std::endl; } };
    struct LoginViewModel { std::string username; bool isValid=false;
        void setUsername(const std::string& v){ username=v; isValid=v.size()>=3; } };
    LoginViewModel vm; MockView view; vm.setUsername("ada"); view.bind("username",vm.username); view.bind("isValid",vm.isValid?"true":"false");
}
int main() {
    std::cout << "=== MVVM Demo ===\n";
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
class MockView { public void Bind(string p, object v)=>Console.WriteLine($"[View] bind {p}={v}"); }
class LoginViewModel { public string Username=""; public bool IsValid;
    public void SetUsername(string v){ Username=v; IsValid=v.Length>=3; } }
static void Run(){ var vm=new LoginViewModel(); var v=new MockView(); vm.SetUsername("ada"); v.Bind("username",vm.Username); v.Bind("isValid",vm.IsValid); }
Console.WriteLine("=== MVVM Demo ===");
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
    username := "ada"
    isValid := len(username) >= 3
    fmt.Println("[View] bind username=", username)
    fmt.Println("[View] bind isValid=", isValid)
}

func main() {
	fmt.Println("=== MVVM Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def layered_architecture() -> dict[str, str]:
    p, c = "LayeredArchitecture", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class DataLayer:
        def get_user(self, i: int) -> str: return f"user-{i}"
    class ServiceLayer:
        def __init__(self, data: DataLayer) -> None: self.data = data
        def greet(self, i: int) -> str: return f"Hello, {self.data.get_user(i)}"
    class PresentationLayer:
        def __init__(self, svc: ServiceLayer) -> None: self.svc = svc
        def show(self, i: int) -> None: print(f"[Presentation] {self.svc.greet(i)}")
    PresentationLayer(ServiceLayer(DataLayer())).show(1)

def main() -> None:
    print("=== LayeredArchitecture Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class LayeredArchitecture {
static class DataLayer { String getUser(int i){ return "user-"+i; } }
    static class ServiceLayer { DataLayer data; ServiceLayer(DataLayer d){data=d;}
        String greet(int i){ return "Hello, "+data.getUser(i);} }
    static class PresentationLayer { ServiceLayer svc; PresentationLayer(ServiceLayer s){svc=s;}
        void show(int i){ System.out.println("[Presentation] "+svc.greet(i));} }
    static void run(){ new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }
    public static void main(String[] args) {
        System.out.println("=== LayeredArchitecture Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class DataLayer { getUser(i) { return `user-${i}`; } }
class ServiceLayer { constructor(d) { this.data = d; } greet(i) { return `Hello, ${this.data.getUser(i)}`; } }
class PresentationLayer { constructor(s) { this.svc = s; } show(i) { console.log(`[Presentation] ${this.svc.greet(i)}`); } }
function run() { new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }
function main() {
  console.log("=== LayeredArchitecture Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class DataLayer { getUser(i) { return `user-${i}`; } }
class ServiceLayer { constructor(d) { this.data = d; } greet(i) { return `Hello, ${this.data.getUser(i)}`; } }
class PresentationLayer { constructor(s) { this.svc = s; } show(i) { console.log(`[Presentation] ${this.svc.greet(i)}`); } }
function run(): void { new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }
function main() {
  console.log("=== LayeredArchitecture Demo ===");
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
    struct DataLayer { std::string get(int i){ return "user-"+std::to_string(i);} };
    struct ServiceLayer { DataLayer* d; std::string greet(int i){ return "Hello, "+d->get(i);} };
    struct PresentationLayer { ServiceLayer* s; void show(int i){ std::cout<<"[Presentation] "<<s->greet(i)<<std::endl;} };
    DataLayer d; ServiceLayer s{&d}; PresentationLayer p{&s}; p.show(1);
}
int main() {
    std::cout << "=== LayeredArchitecture Demo ===\n";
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
class DataLayer { public string GetUser(int i)=>$"user-{i}"; }
class ServiceLayer { readonly DataLayer data; public ServiceLayer(DataLayer d)=>data=d; public string Greet(int i)=>$"Hello, {data.GetUser(i)}"; }
class PresentationLayer { readonly ServiceLayer svc; public PresentationLayer(ServiceLayer s)=>svc=s; public void Show(int i)=>Console.WriteLine($"[Presentation] {svc.Greet(i)}"); }
static void Run(){ new PresentationLayer(new ServiceLayer(new DataLayer())).Show(1); }
Console.WriteLine("=== LayeredArchitecture Demo ===");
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
    getUser := func(i int) string { return fmt.Sprintf("user-%d", i) }
    greet := func(i int) string { return "Hello, " + getUser(i) }
    fmt.Println("[Presentation]", greet(1))
}

func main() {
	fmt.Println("=== LayeredArchitecture Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def hexagonal() -> dict[str, str]:
    p, c = "Hexagonal", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class UserPort:
        def find(self, i: int) -> str: raise NotImplementedError
    class InMemoryAdapter(UserPort):
        def find(self, i: int) -> str:
            print(f"[Adapter] in-memory find({i})"); return "Ada"
    class ApiService:
        def __init__(self, port: UserPort) -> None: self.port = port
        def handle(self, i: int) -> None: print(f"[API] user={self.port.find(i)}")
    svc = ApiService(InMemoryAdapter()); svc.handle(1)

def main() -> None:
    print("=== Hexagonal Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Hexagonal {
interface UserPort { String find(int id); }
    static class InMemoryAdapter implements UserPort {
        public String find(int id){ System.out.println("[Adapter] find "+id); return "Ada"; }
    }
    static class ApiService { UserPort port; ApiService(UserPort p){port=p;}
        void handle(int id){ System.out.println("[API] user="+port.find(id)); } }
    static void run(){ new ApiService(new InMemoryAdapter()).handle(1); }
    public static void main(String[] args) {
        System.out.println("=== Hexagonal Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class InMemoryAdapter { find(id) { console.log(`[Adapter] find ${id}`); return "Ada"; } }
class ApiService { constructor(port) { this.port = port; }
  handle(id) { console.log(`[API] user=${this.port.find(id)}`); } }
function run() { new ApiService(new InMemoryAdapter()).handle(1); }
function main() {
  console.log("=== Hexagonal Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class InMemoryAdapter { find(id) { console.log(`[Adapter] find ${id}`); return "Ada"; } }
class ApiService { constructor(port) { this.port = port; }
  handle(id) { console.log(`[API] user=${this.port.find(id)}`); } }
function run(): void { new ApiService(new InMemoryAdapter()).handle(1); }
function main() {
  console.log("=== Hexagonal Demo ===");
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
    struct InMemoryAdapter { std::string find(int id){ std::cout<<"[Adapter] find "<<id<<std::endl; return "Ada"; } };
    struct ApiService { InMemoryAdapter* port; void handle(int id){ std::cout<<"[API] user="<<port->find(id)<<std::endl; } };
    InMemoryAdapter a; ApiService svc{&a}; svc.handle(1);
}
int main() {
    std::cout << "=== Hexagonal Demo ===\n";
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
interface IUserPort { string Find(int id); }
class InMemoryAdapter : IUserPort { public string Find(int id){ Console.WriteLine($"[Adapter] find {id}"); return "Ada"; } }
class ApiService { readonly IUserPort port; public ApiService(IUserPort p)=>port=p; public void Handle(int id)=>Console.WriteLine($"[API] user={port.Find(id)}"); }
static void Run(){ new ApiService(new InMemoryAdapter()).Handle(1); }
Console.WriteLine("=== Hexagonal Demo ===");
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
    find := func(id int) string { fmt.Println("[Adapter] find", id); return "Ada" }
    fmt.Println("[API] user=", find(1))
}

func main() {
	fmt.Println("=== Hexagonal Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def clean_architecture() -> dict[str, str]:
    p, c = "CleanArchitecture", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrderEntity:
        def __init__(self, i: int) -> None: self.id = i
    class OrderGateway:
        def save(self, o: OrderEntity) -> None: print(f"[Gateway] persisted order {o.id}")
    class PlaceOrderUseCase:
        def __init__(self, gw: OrderGateway) -> None: self.gw = gw
        def execute(self, oid: int) -> None:
            o = OrderEntity(oid); print(f"[UseCase] place order {oid}"); self.gw.save(o)
    PlaceOrderUseCase(OrderGateway()).execute(5)

def main() -> None:
    print("=== CleanArchitecture Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class CleanArchitecture {
static class OrderEntity { int id; OrderEntity(int i){id=i;} }
    static class OrderGateway { void save(OrderEntity o){ System.out.println("[Gateway] persisted "+o.id); } }
    static class PlaceOrderUseCase { OrderGateway gw; PlaceOrderUseCase(OrderGateway g){gw=g;}
        void execute(int id){ System.out.println("[UseCase] place "+id); gw.save(new OrderEntity(id));} }
    static void run(){ new PlaceOrderUseCase(new OrderGateway()).execute(5); }
    public static void main(String[] args) {
        System.out.println("=== CleanArchitecture Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class OrderGateway { save(o) { console.log(`[Gateway] persisted order ${o.id}`); } }
class PlaceOrderUseCase { constructor(gw) { this.gw = gw; }
  execute(id) { console.log(`[UseCase] place order ${id}`); this.gw.save({ id }); } }
function run() { new PlaceOrderUseCase({ save(o) { console.log(`[Gateway] persisted ${o.id}`); } }).execute(5); }
function main() {
  console.log("=== CleanArchitecture Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class OrderGateway { save(o) { console.log(`[Gateway] persisted order ${o.id}`); } }
class PlaceOrderUseCase { constructor(gw) { this.gw = gw; }
  execute(id) { console.log(`[UseCase] place order ${id}`); this.gw.save({ id }); } }
function run(): void { new PlaceOrderUseCase({ save(o) { console.log(`[Gateway] persisted ${o.id}`); } }).execute(5); }
function main() {
  console.log("=== CleanArchitecture Demo ===");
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
    struct OrderEntity { int id; };
    struct OrderGateway { void save(const OrderEntity& o){ std::cout<<"[Gateway] persisted "<<o.id<<std::endl; } };
    struct PlaceOrderUseCase { OrderGateway* gw; void execute(int id){ std::cout<<"[UseCase] place "<<id<<std::endl; gw->save({id}); } };
    OrderGateway g; PlaceOrderUseCase uc{&g}; uc.execute(5);
}
int main() {
    std::cout << "=== CleanArchitecture Demo ===\n";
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
class OrderEntity { public int Id; public OrderEntity(int id)=>Id=id; }
class OrderGateway { public void Save(OrderEntity o)=>Console.WriteLine($"[Gateway] persisted {o.Id}"); }
class PlaceOrderUseCase { readonly OrderGateway gw; public PlaceOrderUseCase(OrderGateway g)=>gw=g;
    public void Execute(int id){ Console.WriteLine($"[UseCase] place {id}"); gw.Save(new OrderEntity(id)); } }
static void Run(){ new PlaceOrderUseCase(new OrderGateway()).Execute(5); }
Console.WriteLine("=== CleanArchitecture Demo ===");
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
    fmt.Println("[UseCase] place order 5")
    fmt.Println("[Gateway] persisted order 5")
}

func main() {
	fmt.Println("=== CleanArchitecture Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def microservices() -> dict[str, str]:
    p, c = "Microservices", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrdersService:
        def create(self, oid: int) -> dict: return {"orderId": oid, "status": "created"}
    class InventoryService:
        def reserve(self, sku: str) -> dict: return {"sku": sku, "reserved": True}
    class HttpClient:
        @staticmethod
        def post(url: str, body: dict) -> dict:
            print(f"[HTTP] POST {url} {body}")
            if "orders" in url: return OrdersService().create(body["orderId"])
            return InventoryService().reserve(body["sku"])
    HttpClient.post("/orders", {"orderId": 1})
    HttpClient.post("/inventory/reserve", {"sku": "WIDGET"})

def main() -> None:
    print("=== Microservices Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Microservices {
static class OrdersService { static java.util.Map<String,Object> create(int id){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("orderId",id); m.put("status","created"); return m; } }
    static class InventoryService { static java.util.Map<String,Object> reserve(String sku){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("sku",sku); m.put("reserved",true); return m; } }
    static void run(){
        System.out.println("[HTTP] POST /orders"); OrdersService.create(1);
        System.out.println("[HTTP] POST /inventory"); InventoryService.reserve("WIDGET");
    }
    public static void main(String[] args) {
        System.out.println("=== Microservices Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class OrdersService { static create(id) { return { orderId: id, status: "created" }; } }
class InventoryService { static reserve(sku) { return { sku, reserved: true }; } }
function run() {
  console.log("[HTTP] POST /orders", OrdersService.create(1));
  console.log("[HTTP] POST /inventory", InventoryService.reserve("WIDGET"));
}
function main() {
  console.log("=== Microservices Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class OrdersService { static create(id) { return { orderId: id, status: "created" }; } }
class InventoryService { static reserve(sku) { return { sku, reserved: true }; } }
function run(): void {
  console.log("[HTTP] POST /orders", OrdersService.create(1));
  console.log("[HTTP] POST /inventory", InventoryService.reserve("WIDGET"));
}
function main() {
  console.log("=== Microservices Demo ===");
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
    auto orders = [](int id){ std::cout<<"[Orders] created "<<id<<std::endl; };
    auto inventory = [](){ std::cout<<"[Inventory] reserved WIDGET\n"; };
    std::cout<<"[HTTP] POST /orders\n"; orders(1);
    std::cout<<"[HTTP] POST /inventory\n"; inventory();
}
int main() {
    std::cout << "=== Microservices Demo ===\n";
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
static class OrdersService { public static object Create(int id)=>new{orderId=id,status="created"}; }
static class InventoryService { public static object Reserve(string sku)=>new{sku,reserved=true}; }
static void Run(){
    Console.WriteLine("[HTTP] POST /orders"); Console.WriteLine(OrdersService.Create(1));
    Console.WriteLine("[HTTP] POST /inventory"); Console.WriteLine(InventoryService.Reserve("WIDGET"));
}
Console.WriteLine("=== Microservices Demo ===");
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
    fmt.Println("[HTTP] POST /orders -> orderId=1 status=created")
    fmt.Println("[HTTP] POST /inventory -> sku=WIDGET reserved=true")
}

func main() {
	fmt.Println("=== Microservices Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def event_driven() -> dict[str, str]:
    p, c = "EventDriven", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class EventBus:
        def __init__(self) -> None: self._handlers: dict[str, list] = {}
        def subscribe(self, topic: str, fn) -> None:
            self._handlers.setdefault(topic, []).append(fn)
        def publish(self, topic: str, payload: dict) -> None:
            print(f"[Bus] publish {topic} {payload}")
            for fn in self._handlers.get(topic, []): fn(payload)
    bus = EventBus()
    bus.subscribe("order.placed", lambda p: print(f"[Billing] charge {p['amount']}"))
    bus.subscribe("order.placed", lambda p: print(f"[Email] notify order {p['id']}"))
    bus.publish("order.placed", {"id": 7, "amount": 50})

def main() -> None:
    print("=== EventDriven Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class EventDriven {
static class EventBus {
        static java.util.Map<String,java.util.List<java.util.function.Consumer<java.util.Map<String,Object>>>> handlers=new java.util.HashMap<>();
        static void subscribe(String t, java.util.function.Consumer<java.util.Map<String,Object>> h){
            handlers.computeIfAbsent(t,k->new java.util.ArrayList<>()).add(h); }
        static void publish(String t, java.util.Map<String,Object> p){
            System.out.println("[Bus] publish "+t);
            for(var h: handlers.getOrDefault(t,java.util.Collections.emptyList())) h.accept(p);
        }
    }
    static void run(){
        EventBus.subscribe("order.placed", p->System.out.println("[Billing] charge"));
        EventBus.subscribe("order.placed", p->System.out.println("[Email] notify"));
        java.util.Map<String,Object> payload=new java.util.HashMap<>(); payload.put("id",7);
        EventBus.publish("order.placed", payload);
    }
    public static void main(String[] args) {
        System.out.println("=== EventDriven Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class EventBus {
  constructor() { this.handlers = {}; }
  subscribe(topic, fn) { (this.handlers[topic] ||= []).push(fn); }
  publish(topic, payload) {
    console.log(`[Bus] publish ${topic}`, payload);
    (this.handlers[topic] || []).forEach(fn => fn(payload));
  }
}
function run() {
  const bus = new EventBus();
  bus.subscribe("order.placed", p => console.log("[Billing] charge", p.amount));
  bus.subscribe("order.placed", p => console.log("[Email] notify", p.id));
  bus.publish("order.placed", { id: 7, amount: 50 });
}
function main() {
  console.log("=== EventDriven Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class EventBus {
  constructor() { this.handlers = {}; }
  subscribe(topic, fn) { (this.handlers[topic] ||= []).push(fn); }
  publish(topic, payload) {
    console.log(`[Bus] publish ${topic}`, payload);
    (this.handlers[topic] || []).forEach(fn => fn(payload));
  }
}
function run(): void {
  const bus = new EventBus();
  bus.subscribe("order.placed", p => console.log("[Billing] charge", p.amount));
  bus.subscribe("order.placed", p => console.log("[Email] notify", p.id));
  bus.publish("order.placed", { id: 7, amount: 50 });
}
function main() {
  console.log("=== EventDriven Demo ===");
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
    using Handler = std::function<void()>;
    std::map<std::string, std::vector<Handler>> handlers;
    auto publish = [&](const std::string& t){
        std::cout<<"[Bus] publish "<<t<<std::endl;
        for(auto& h: handlers[t]) h();
    };
    handlers["order.placed"].push_back([]{ std::cout<<"[Billing] charge\n"; });
    handlers["order.placed"].push_back([]{ std::cout<<"[Email] notify\n"; });
    publish("order.placed");
}
int main() {
    std::cout << "=== EventDriven Demo ===\n";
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
static class EventBus {
    static readonly Dictionary<string, List<Action<Dictionary<string,object>>>> Handlers = new();
    public static void Subscribe(string t, Action<Dictionary<string,object>> h){
        if(!Handlers.ContainsKey(t)) Handlers[t]=new(); Handlers[t].Add(h); }
    public static void Publish(string t, Dictionary<string,object> p){
        Console.WriteLine($"[Bus] publish {t}"); foreach(var h in Handlers.GetValueOrDefault(t,new())) h(p); }
}
static void Run(){
    EventBus.Subscribe("order.placed", _=>Console.WriteLine("[Billing] charge"));
    EventBus.Subscribe("order.placed", _=>Console.WriteLine("[Email] notify"));
    EventBus.Publish("order.placed", new(){{"id",7}});
}
Console.WriteLine("=== EventDriven Demo ===");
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
    fmt.Println("[Bus] publish order.placed")
    fmt.Println("[Billing] charge 50")
    fmt.Println("[Email] notify order 7")
}

func main() {
	fmt.Println("=== EventDriven Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def cqrs() -> dict[str, str]:
    p, c = "CQRS", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class CommandBus:
        def dispatch(self, cmd: str, data: dict) -> None:
            print(f"[CommandBus] {cmd} {data}")
    class QueryBus:
        def ask(self, q: str, key: str):
            print(f"[QueryBus] {q} key={key}"); return {"name": "Ada"}
    cmd, qry = CommandBus(), QueryBus()
    cmd.dispatch("CreateUser", {"id": 1, "name": "Ada"})
    print(f"Result: {qry.ask('GetUser', '1')}")

def main() -> None:
    print("=== CQRS Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class CQRS {
static class CommandBus { void dispatch(String cmd, java.util.Map<String,Object> d){
        System.out.println("[CommandBus] "+cmd+" "+d); } }
    static class QueryBus { java.util.Map<String,String> ask(String q,String key){
        System.out.println("[QueryBus] "+q); java.util.Map<String,String> r=new java.util.HashMap<>(); r.put("name","Ada"); return r; } }
    static void run(){
        new CommandBus().dispatch("CreateUser", java.util.Map.of("id",1));
        System.out.println("Result: "+new QueryBus().ask("GetUser","1"));
    }
    public static void main(String[] args) {
        System.out.println("=== CQRS Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class CommandBus { dispatch(cmd, data) { console.log(`[CommandBus] ${cmd}`, data); } }
class QueryBus { ask(q, key) { console.log(`[QueryBus] ${q} key=${key}`); return { name: "Ada" }; } }
function run() {
  new CommandBus().dispatch("CreateUser", { id: 1 });
  console.log("Result:", new QueryBus().ask("GetUser", "1"));
}
function main() {
  console.log("=== CQRS Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class CommandBus { dispatch(cmd, data) { console.log(`[CommandBus] ${cmd}`, data); } }
class QueryBus { ask(q, key) { console.log(`[QueryBus] ${q} key=${key}`); return { name: "Ada" }; } }
function run(): void {
  new CommandBus().dispatch("CreateUser", { id: 1 });
  console.log("Result:", new QueryBus().ask("GetUser", "1"));
}
function main() {
  console.log("=== CQRS Demo ===");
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
    auto cmd = [](const std::string& c){ std::cout<<"[CommandBus] "<<c<<std::endl; };
    auto qry = [](){ std::cout<<"[QueryBus] GetUser\n"; return std::string("Ada"); };
    cmd("CreateUser"); std::cout<<"Result: "<<qry()<<std::endl;
}
int main() {
    std::cout << "=== CQRS Demo ===\n";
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
class CommandBus { public void Dispatch(string cmd, object data)=>Console.WriteLine($"[CommandBus] {cmd} {data}"); }
class QueryBus { public Dictionary<string,string> Ask(string q,string key){ Console.WriteLine($"[QueryBus] {q}"); return new(){{"name","Ada"}}; } }
static void Run(){ new CommandBus().Dispatch("CreateUser", new{id=1}); Console.WriteLine($"Result: {new QueryBus().Ask("GetUser","1")}"); }
Console.WriteLine("=== CQRS Demo ===");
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
    fmt.Println("[CommandBus] CreateUser map[id:1]")
    fmt.Println("[QueryBus] GetUser key=1")
    fmt.Println("Result: map[name:Ada]")
}

func main() {
	fmt.Println("=== CQRS Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def event_sourcing() -> dict[str, str]:
    p, c = "EventSourcing", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Account:
        def __init__(self) -> None: self.balance = 0.0
        def apply(self, events: list[tuple]) -> None:
            for kind, amt in events:
                if kind == "Deposited": self.balance += amt
                elif kind == "Withdrawn": self.balance -= amt
            print(f"[EventSourcing] rebuilt balance=${self.balance:.2f}")
    log: list[tuple] = []
    log.append(("Deposited", 100)); log.append(("Withdrawn", 30))
    for e in log: print(f"[Store] append {e[0]} ${e[1]}")
    Account().apply(log)

def main() -> None:
    print("=== EventSourcing Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class EventSourcing {
static class Account { double balance; void apply(java.util.List<String[]> events){
        for(String[] e: events){ double amt=Double.parseDouble(e[1]);
            if(e[0].equals("Deposited")) balance+=amt; else balance-=amt; }
        System.out.printf("[EventSourcing] balance=%.2f%n",balance); } }
    static void run(){
        java.util.List<String[]> log=java.util.Arrays.asList(new String[]{"Deposited","100"},new String[]{"Withdrawn","30"});
        for(String[] e: log) System.out.println("[Store] append "+e[0]);
        new Account().apply(log);
    }
    public static void main(String[] args) {
        System.out.println("=== EventSourcing Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Account {
  apply(events) {
    let balance = 0;
    for (const [kind, amt] of events) balance += kind === "Deposited" ? amt : -amt;
    console.log(`[EventSourcing] rebuilt balance=$${balance}`);
  }
}
function run() {
  const log = [["Deposited", 100], ["Withdrawn", 30]];
  log.forEach(e => console.log(`[Store] append ${e[0]} $${e[1]}`));
  new Account().apply(log);
}
function main() {
  console.log("=== EventSourcing Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Account {
  apply(events) {
    let balance = 0;
    for (const [kind, amt] of events) balance += kind === "Deposited" ? amt : -amt;
    console.log(`[EventSourcing] rebuilt balance=$${balance}`);
  }
}
function run(): void {
  const log = [["Deposited", 100], ["Withdrawn", 30]];
  log.forEach(e => console.log(`[Store] append ${e[0]} $${e[1]}`));
  new Account().apply(log);
}
function main() {
  console.log("=== EventSourcing Demo ===");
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
    std::vector<std::pair<std::string,double>> log{{"Deposited",100},{"Withdrawn",30}};
    double balance=0;
    for(auto& e: log){ std::cout<<"[Store] append "<<e.first<<std::endl;
        balance += e.first=="Deposited"?e.second:-e.second; }
    std::cout<<"[EventSourcing] balance="<<balance<<std::endl;
}
int main() {
    std::cout << "=== EventSourcing Demo ===\n";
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
static class Account {
    public static double Rebuild(IEnumerable<(string kind,double amt)> events){
        double bal=0; foreach(var (k,a) in events) bal+=k=="Deposited"?a:-a;
        Console.WriteLine($"[EventSourcing] balance={bal}"); return bal; }
}
static void Run(){
    var log=new[]{("Deposited",100.0),("Withdrawn",30.0)};
    foreach(var e in log) Console.WriteLine($"[Store] append {e.kind}");
    Account.Rebuild(log);
}
Console.WriteLine("=== EventSourcing Demo ===");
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
    events := []struct{ kind string; amt float64 }{{"Deposited", 100}, {"Withdrawn", 30}}
    bal := 0.0
    for _, e := range events {
        fmt.Println("[Store] append", e.kind)
        if e.kind == "Deposited" { bal += e.amt } else { bal -= e.amt }
    }
    fmt.Printf("[EventSourcing] rebuilt balance=$%.0f\n", bal)
}

func main() {
	fmt.Println("=== EventSourcing Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def saga() -> dict[str, str]:
    p, c = "Saga", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrderSaga:
        def __init__(self) -> None: self.steps: list[str] = []
        def run(self) -> None:
            try:
                self._reserve_inventory(); self._charge_payment(); self._confirm()
            except Exception:
                print("[Saga] failure — compensating"); self._release_inventory()
        def _reserve_inventory(self) -> None: print("[Saga] reserve inventory"); self.steps.append("reserve")
        def _charge_payment(self) -> None:
            if "reserve" not in self.steps: raise RuntimeError("no reserve")
            print("[Saga] charge payment (fail)"); raise RuntimeError("payment declined")
        def _confirm(self) -> None: print("[Saga] confirm order")
        def _release_inventory(self) -> None: print("[Saga] compensate: release inventory")
    OrderSaga().run()

def main() -> None:
    print("=== Saga Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Saga {
static class OrderSaga {
        boolean reserved=false;
        void run(){ try{ reserve(); charge(); confirm(); } catch(Exception e){ compensate(); } }
        void reserve(){ System.out.println("[Saga] reserve"); reserved=true; }
        void charge(){ System.out.println("[Saga] charge (fail)"); throw new RuntimeException("declined"); }
        void confirm(){ System.out.println("[Saga] confirm"); }
        void compensate(){ System.out.println("[Saga] compensate: release inventory"); }
    }
    static void run(){ new OrderSaga().run(); }
    public static void main(String[] args) {
        System.out.println("=== Saga Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class OrderSaga {
  run() {
    try { this.reserve(); this.charge(); this.confirm(); }
    catch (e) { console.log("[Saga] failure — compensating"); this.compensate(); }
  }
  reserve() { console.log("[Saga] reserve inventory"); }
  charge() { console.log("[Saga] charge (fail)"); throw new Error("declined"); }
  confirm() { console.log("[Saga] confirm"); }
  compensate() { console.log("[Saga] compensate: release inventory"); }
}
function run() { new OrderSaga().run(); }
function main() {
  console.log("=== Saga Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class OrderSaga {
  run() {
    try { this.reserve(); this.charge(); this.confirm(); }
    catch (e) { console.log("[Saga] failure — compensating"); this.compensate(); }
  }
  reserve() { console.log("[Saga] reserve inventory"); }
  charge() { console.log("[Saga] charge (fail)"); throw new Error("declined"); }
  confirm() { console.log("[Saga] confirm"); }
  compensate() { console.log("[Saga] compensate: release inventory"); }
}
function run(): void { new OrderSaga().run(); }
function main() {
  console.log("=== Saga Demo ===");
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
    auto reserve=[](){ std::cout<<"[Saga] reserve\n"; };
    auto charge=[](){ std::cout<<"[Saga] charge fail\n"; throw std::runtime_error("declined"); };
    auto compensate=[](){ std::cout<<"[Saga] compensate\n"; };
    try{ reserve(); charge(); } catch(...){ compensate(); }
}
int main() {
    std::cout << "=== Saga Demo ===\n";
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
class OrderSaga {
    public void Run(){ try{ Reserve(); Charge(); } catch{ Console.WriteLine("[Saga] compensating"); Compensate(); } }
    void Reserve()=>Console.WriteLine("[Saga] reserve");
    void Charge()=>throw new Exception("declined");
    void Compensate()=>Console.WriteLine("[Saga] compensate: release");
}
static void Run(){ new OrderSaga().Run(); }
Console.WriteLine("=== Saga Demo ===");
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
    fmt.Println("[Saga] reserve inventory")
    fmt.Println("[Saga] charge payment (fail)")
    fmt.Println("[Saga] failure — compensating")
    fmt.Println("[Saga] compensate: release inventory")
}

func main() {
	fmt.Println("=== Saga Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def api_gateway() -> dict[str, str]:
    p, c = "ApiGateway", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Backend:
        @staticmethod
        def users() -> str: return "users-service"
        @staticmethod
        def orders() -> str: return "orders-service"
    class ApiGateway:
        def route(self, path: str) -> str:
            if path.startswith("/users"): out = Backend.users()
            elif path.startswith("/orders"): out = Backend.orders()
            else: out = "404"
            print(f"[Gateway] {path} -> {out}"); return out
    gw = ApiGateway(); gw.route("/users/1"); gw.route("/orders/5")

def main() -> None:
    print("=== ApiGateway Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ApiGateway {
static class Backend { static String users(){ return "users-service"; } static String orders(){ return "orders-service"; } }
    static class ApiGateway { String route(String path){
        String out=path.startsWith("/users")?Backend.users():path.startsWith("/orders")?Backend.orders():"404";
        System.out.println("[Gateway] "+path+" -> "+out); return out; } }
    static void run(){ ApiGateway gw=new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }
    public static void main(String[] args) {
        System.out.println("=== ApiGateway Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class ApiGateway {
  route(path) {
    const out = path.startsWith("/users") ? "users-service" : path.startsWith("/orders") ? "orders-service" : "404";
    console.log(`[Gateway] ${path} -> ${out}`); return out;
  }
}
function run() { const gw = new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }
function main() {
  console.log("=== ApiGateway Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class ApiGateway {
  route(path) {
    const out = path.startsWith("/users") ? "users-service" : path.startsWith("/orders") ? "orders-service" : "404";
    console.log(`[Gateway] ${path} -> ${out}`); return out;
  }
}
function run(): void { const gw = new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }
function main() {
  console.log("=== ApiGateway Demo ===");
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
    auto route = [](const std::string& path){
        std::string out = path.find("/users")==0?"users-service":path.find("/orders")==0?"orders-service":"404";
        std::cout<<"[Gateway] "<<path<<" -> "<<out<<std::endl;
    };
    route("/users/1"); route("/orders/5");
}
int main() {
    std::cout << "=== ApiGateway Demo ===\n";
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
class ApiGateway { public string Route(string path){
    var out=path.StartsWith("/users")?"users-service":path.StartsWith("/orders")?"orders-service":"404";
    Console.WriteLine($"[Gateway] {path} -> {out}"); return out; } }
static void Run(){ var gw=new ApiGateway(); gw.Route("/users/1"); gw.Route("/orders/5"); }
Console.WriteLine("=== ApiGateway Demo ===");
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
    route := func(path string) {
        out := "404"
        if len(path) >= 6 && path[:6] == "/users" { out = "users-service" }
        if len(path) >= 7 && path[:7] == "/orders" { out = "orders-service" }
        fmt.Printf("[Gateway] %s -> %s\n", path, out)
    }
    route("/users/1"); route("/orders/5")
}

func main() {
	fmt.Println("=== ApiGateway Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def bff() -> dict[str, str]:
    p, c = "BFF", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Services:
        @staticmethod
        def user(id: int) -> dict: return {"id": id, "name": "Ada"}
        @staticmethod
        def orders(uid: int) -> list: return [{"id": 1, "total": 50}]
    class MobileBFF:
        def dashboard(self, uid: int) -> dict:
            u = Services.user(uid); orders = Services.orders(uid)
            agg = {"userName": u["name"], "orderCount": len(orders), "topOrder": orders[0]["total"]}
            print(f"[BFF] mobile dashboard {agg}"); return agg
    MobileBFF().dashboard(1)

def main() -> None:
    print("=== BFF Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class BFF {
static class Services { static java.util.Map<String,Object> user(int id){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("name","Ada"); return m; }
        static int orders(int uid){ return 1; } }
    static class MobileBFF { java.util.Map<String,Object> dashboard(int uid){
        java.util.Map<String,Object> agg=new java.util.HashMap<>();
        agg.put("userName","Ada"); agg.put("orderCount",1);
        System.out.println("[BFF] mobile dashboard "+agg); return agg; } }
    static void run(){ new MobileBFF().dashboard(1); }
    public static void main(String[] args) {
        System.out.println("=== BFF Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
const Services = { user: id => ({ name: "Ada" }), orders: uid => [{ total: 50 }] };
class MobileBFF {
  dashboard(uid) {
    const agg = { userName: Services.user(uid).name, orderCount: 1, topOrder: 50 };
    console.log("[BFF] mobile dashboard", agg); return agg;
  }
}
function run() { new MobileBFF().dashboard(1); }
function main() {
  console.log("=== BFF Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
const Services = { user: id => ({ name: "Ada" }), orders: uid => [{ total: 50 }] };
class MobileBFF {
  dashboard(uid) {
    const agg = { userName: Services.user(uid).name, orderCount: 1, topOrder: 50 };
    console.log("[BFF] mobile dashboard", agg); return agg;
  }
}
function run(): void { new MobileBFF().dashboard(1); }
function main() {
  console.log("=== BFF Demo ===");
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
    std::cout<<"[BFF] mobile dashboard {userName:Ada, orderCount:1, topOrder:50}\n";
}
int main() {
    std::cout << "=== BFF Demo ===\n";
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
static class MobileBFF { public static void Dashboard(int uid){
    var agg=new{userName="Ada",orderCount=1,topOrder=50};
    Console.WriteLine($"[BFF] mobile dashboard {agg}"); } }
static void Run(){ MobileBFF.Dashboard(1); }
Console.WriteLine("=== BFF Demo ===");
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
    fmt.Println("[BFF] mobile dashboard map[userName:Ada orderCount:1 topOrder:50]")
}

func main() {
	fmt.Println("=== BFF Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def circuit_breaker() -> dict[str, str]:
    p, c = "CircuitBreaker", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class CircuitBreaker:
        def __init__(self, threshold: int = 2) -> None:
            self.failures, self.threshold, self.state = 0, threshold, "CLOSED"
        def call(self, fn) -> str:
            if self.state == "OPEN":
                print("[CircuitBreaker] OPEN — fast fail"); return "fallback"
            try:
                result = fn(); self.failures = 0; print(f"[CircuitBreaker] {self.state} success"); return result
            except Exception:
                self.failures += 1
                if self.failures >= self.threshold:
                    self.state = "OPEN"; print("[CircuitBreaker] tripped to OPEN")
                raise
    cb = CircuitBreaker(2)
    for _ in range(3):
        try: cb.call(lambda: (_ for _ in ()).throw(RuntimeError("down")))
        except RuntimeError: pass
    cb.call(lambda: "ok")

def main() -> None:
    print("=== CircuitBreaker Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class CircuitBreaker {
static class CircuitBreaker {
        int failures=0, threshold=2; String state="CLOSED";
        String call(java.util.function.Supplier<String> fn){
            if(state.equals("OPEN")){ System.out.println("[CircuitBreaker] OPEN"); return "fallback"; }
            try{ String r=fn.get(); failures=0; System.out.println("[CircuitBreaker] success"); return r; }
            catch(Exception e){ failures++; if(failures>=threshold){ state="OPEN"; System.out.println("[CircuitBreaker] OPEN"); }
                throw e; }
        }
    }
    static void run(){
        CircuitBreaker cb=new CircuitBreaker();
        for(int i=0;i<3;i++) try{ cb.call(()->{ throw new RuntimeException("down"); }); } catch(Exception e){}
        cb.call(()->"fallback");
    }
    public static void main(String[] args) {
        System.out.println("=== CircuitBreaker Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class CircuitBreaker {
  constructor(threshold = 2) { this.failures = 0; this.threshold = threshold; this.state = "CLOSED"; }
  call(fn) {
    if (this.state === "OPEN") { console.log("[CircuitBreaker] OPEN"); return "fallback"; }
    try { const r = fn(); this.failures = 0; console.log("[CircuitBreaker] success"); return r; }
    catch (e) { this.failures++; if (this.failures >= this.threshold) { this.state = "OPEN"; console.log("[CircuitBreaker] OPEN"); } throw e; }
  }
}
function run() {
  const cb = new CircuitBreaker(2);
  for (let i = 0; i < 3; i++) try { cb.call(() => { throw new Error("down"); }); } catch {}
  cb.call(() => "ok");
}
function main() {
  console.log("=== CircuitBreaker Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class CircuitBreaker {
  constructor(threshold = 2) { this.failures = 0; this.threshold = threshold; this.state = "CLOSED"; }
  call(fn) {
    if (this.state === "OPEN") { console.log("[CircuitBreaker] OPEN"); return "fallback"; }
    try { const r = fn(); this.failures = 0; console.log("[CircuitBreaker] success"); return r; }
    catch (e) { this.failures++; if (this.failures >= this.threshold) { this.state = "OPEN"; console.log("[CircuitBreaker] OPEN"); } throw e; }
  }
}
function run(): void {
  const cb = new CircuitBreaker(2);
  for (let i = 0; i < 3; i++) try { cb.call(() => { throw new Error("down"); }); } catch {}
  cb.call(() => "ok");
}
function main() {
  console.log("=== CircuitBreaker Demo ===");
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
    std::string state="CLOSED"; int failures=0;
    auto call=[&](bool fail){
        if(state=="OPEN"){ std::cout<<"[CircuitBreaker] OPEN\n"; return; }
        if(fail){ failures++; if(failures>=2){ state="OPEN"; std::cout<<"[CircuitBreaker] OPEN\n"; } }
        else std::cout<<"[CircuitBreaker] success\n";
    };
    call(true); call(true); call(false);
}
int main() {
    std::cout << "=== CircuitBreaker Demo ===\n";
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
class CircuitBreaker {
    int Failures; string State="CLOSED";
    public string Call(Func<string> fn){
        if(State=="OPEN"){ Console.WriteLine("[CircuitBreaker] OPEN"); return "fallback"; }
        try{ var r=fn(); Failures=0; Console.WriteLine("[CircuitBreaker] success"); return r; }
        catch{ Failures++; if(Failures>=2){ State="OPEN"; Console.WriteLine("[CircuitBreaker] OPEN"); } throw; }
    }
}
static void Run(){
    var cb=new CircuitBreaker();
    for(int i=0;i<3;i++) try{ cb.Call(()=>throw new Exception()); } catch{}
    cb.Call(()=>"fallback");
}
Console.WriteLine("=== CircuitBreaker Demo ===");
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
    state := "CLOSED"
    failures := 0
    trip := func() { failures++; if failures >= 2 { state = "OPEN"; fmt.Println("[CircuitBreaker] OPEN") } }
    trip(); trip()
    if state == "OPEN" { fmt.Println("[CircuitBreaker] OPEN — fast fail") }
}

func main() {
	fmt.Println("=== CircuitBreaker Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def bulkhead() -> dict[str, str]:
    p, c = "Bulkhead", "05-architecture"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Pool:
        def __init__(self, name: str, limit: int) -> None:
            self.name, self.limit, self.in_use = name, limit, 0
        def acquire(self) -> bool:
            if self.in_use >= self.limit:
                print(f"[Bulkhead] {self.name} pool full"); return False
            self.in_use += 1; print(f"[Bulkhead] {self.name} acquired ({self.in_use}/{self.limit})"); return True
        def release(self) -> None: self.in_use -= 1
    critical, bulk = Pool("critical", 2), Pool("bulk", 1)
    critical.acquire(); critical.acquire(); critical.acquire()
    bulk.acquire(); bulk.release(); critical.release()

def main() -> None:
    print("=== Bulkhead Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class Bulkhead {
static class Pool { String name; int limit, inUse;
        Pool(String n,int l){name=n;limit=l;}
        boolean acquire(){ if(inUse>=limit){ System.out.println("[Bulkhead] "+name+" full"); return false; }
            inUse++; System.out.println("[Bulkhead] "+name+" acquired"); return true; }
        void release(){ inUse--; } }
    static void run(){
        Pool critical=new Pool("critical",2), bulk=new Pool("bulk",1);
        critical.acquire(); critical.acquire(); critical.acquire();
        bulk.acquire();
    }
    public static void main(String[] args) {
        System.out.println("=== Bulkhead Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Pool {
  constructor(name, limit) { this.name = name; this.limit = limit; this.inUse = 0; }
  acquire() {
    if (this.inUse >= this.limit) { console.log(`[Bulkhead] ${this.name} pool full`); return false; }
    this.inUse++; console.log(`[Bulkhead] ${this.name} acquired (${this.inUse}/${this.limit})`); return true;
  }
  release() { this.inUse--; }
}
function run() {
  const critical = new Pool("critical", 2);
  critical.acquire(); critical.acquire(); critical.acquire();
}
function main() {
  console.log("=== Bulkhead Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Pool {
  constructor(name, limit) { this.name = name; this.limit = limit; this.inUse = 0; }
  acquire() {
    if (this.inUse >= this.limit) { console.log(`[Bulkhead] ${this.name} pool full`); return false; }
    this.inUse++; console.log(`[Bulkhead] ${this.name} acquired (${this.inUse}/${this.limit})`); return true;
  }
  release() { this.inUse--; }
}
function run(): void {
  const critical = new Pool("critical", 2);
  critical.acquire(); critical.acquire(); critical.acquire();
}
function main() {
  console.log("=== Bulkhead Demo ===");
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
    auto acquire = [](const std::string& name, int& used, int limit){
        if(used>=limit){ std::cout<<"[Bulkhead] "<<name<<" full\n"; return; }
        used++; std::cout<<"[Bulkhead] "<<name<<" acquired\n";
    };
    int c=0; acquire("critical",c,2); acquire("critical",c,2); acquire("critical",c,2);
}
int main() {
    std::cout << "=== Bulkhead Demo ===\n";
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
class Pool { public string Name; public int Limit, InUse;
    public bool Acquire(){ if(InUse>=Limit){ Console.WriteLine($"[Bulkhead] {Name} full"); return false; }
        InUse++; Console.WriteLine($"[Bulkhead] {Name} acquired"); return true; } }
static void Run(){ var p=new Pool{Name="critical",Limit=2}; p.Acquire(); p.Acquire(); p.Acquire(); }
Console.WriteLine("=== Bulkhead Demo ===");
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
    acquire := func(name string, used, limit *int) bool {
        if *used >= *limit { fmt.Println("[Bulkhead]", name, "pool full"); return false }
        *used++; fmt.Printf("[Bulkhead] %s acquired (%d/%d)\n", name, *used, *limit); return true
    }
    c, limit := 0, 2
    acquire("critical", &c, &limit); acquire("critical", &c, &limit); acquire("critical", &c, &limit)
}

func main() {
	fmt.Println("=== Bulkhead Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['mvc', 'mvp', 'mvvm', 'layered_architecture', 'hexagonal', 'clean_architecture', 'microservices', 'event_driven', 'cqrs', 'event_sourcing', 'saga', 'api_gateway', 'bff', 'circuit_breaker', 'bulkhead']