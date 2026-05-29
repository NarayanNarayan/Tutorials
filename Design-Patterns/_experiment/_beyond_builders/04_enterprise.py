"""Beyond-GoF pattern builders — 04-enterprise."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def repository() -> dict[str, str]:
    p, c = "Repository", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations
from dataclasses import dataclass

@dataclass
class User:
    id: int
    name: str

class UserRepository:
    def __init__(self) -> None:
        self._store: dict[int, User] = {}

    def save(self, user: User) -> None:
        self._store[user.id] = user
        print(f"[Repository] saved User({user.id}, {user.name})")

    def find(self, user_id: int) -> User | None:
        user = self._store.get(user_id)
        print(f"[Repository] find({user_id}) -> {user}")
        return user

def main() -> None:
    print("=== Repository Demo ===")
    repo = UserRepository()
    repo.save(User(1, "Ada"))
    repo.save(User(2, "Lin"))
    found = repo.find(1)
    print(f"Loaded: {found.name if found else 'none'}")
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
import java.util.*;

public class Repository {
    static class User {
        final int id; final String name;
        User(int id, String name) { this.id = id; this.name = name; }
        public String toString() { return "User(" + id + ", " + name + ")"; }
    }
    static class UserRepository {
        private final Map<Integer, User> store = new HashMap<>();
        void save(User user) { store.put(user.id, user); System.out.println("[Repository] saved " + user); }
        User find(int id) { User u = store.get(id); System.out.println("[Repository] find(" + id + ") -> " + u); return u; }
    }
    public static void main(String[] args) {
        System.out.println("=== Repository Demo ===");
        UserRepository repo = new UserRepository();
        repo.save(new User(1, "Ada"));
        repo.save(new User(2, "Lin"));
        User found = repo.find(1);
        System.out.println("Loaded: " + (found != null ? found.name : "none"));
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class User { constructor(id, name) { this.id = id; this.name = name; } toString() { return `User(${this.id}, ${this.name})`; } }
class UserRepository {
  constructor() { this.store = new Map(); }
  save(user) { this.store.set(user.id, user); console.log(`[Repository] saved ${user}`); }
  find(id) { const u = this.store.get(id); console.log(`[Repository] find(${id}) -> ${u}`); return u; }
}
function main() {
  console.log("=== Repository Demo ===");
  const repo = new UserRepository();
  repo.save(new User(1, "Ada"));
  repo.save(new User(2, "Lin"));
  const found = repo.find(1);
  console.log(`Loaded: ${found ? found.name : "none"}`);
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class User { constructor(public id: number, public name: string) {} toString(): string { return `User(${this.id}, ${this.name})`; } }
class UserRepository {
  private store = new Map<number, User>();
  save(user: User): void { this.store.set(user.id, user); console.log(`[Repository] saved ${user}`); }
  find(id: number): User | undefined { const u = this.store.get(id); console.log(`[Repository] find(${id}) -> ${u}`); return u; }
}
function main(): void {
  console.log("=== Repository Demo ===");
  const repo = new UserRepository();
  repo.save(new User(1, "Ada"));
  repo.save(new User(2, "Lin"));
  const found = repo.find(1);
  console.log(`Loaded: ${found ? found.name : "none"}`);
  console.log("=== Done ===");
}
main();
""",
        "cpp": r"""
#include <iostream>
#include <map>
#include <optional>
#include <string>
struct User { int id; std::string name; };
struct UserRepository {
    std::map<int, User> store;
    void save(const User& u) { store[u.id] = u; std::cout << "[Repository] saved User(" << u.id << ", " << u.name << ")\n"; }
    std::optional<User> find(int id) const { std::cout << "[Repository] find(" << id << ")\n"; auto it = store.find(id); return it == store.end() ? std::nullopt : std::optional(it->second); }
};
int main() {
    std::cout << "=== Repository Demo ===\n";
    UserRepository repo;
    repo.save({1, "Ada"}); repo.save({2, "Lin"});
    if (auto u = repo.find(1)) std::cout << "Loaded: " << u->name << "\n";
    std::cout << "=== Done ===\n";
}
""",
        "cs": """
class User { public int Id { get; } public string Name { get; } public User(int id, string name){ Id=id; Name=name; } }
class UserRepository {
    private readonly Dictionary<int, User> store = new();
    public void Save(User u){ store[u.Id]=u; Console.WriteLine($"[Repository] saved User({u.Id}, {u.Name})"); }
    public User? Find(int id){ store.TryGetValue(id, out var u); Console.WriteLine($"[Repository] find({id})"); return u; }
}
Console.WriteLine("=== Repository Demo ===");
var repo = new UserRepository();
repo.Save(new User(1, "Ada")); repo.Save(new User(2, "Lin"));
var found = repo.Find(1);
Console.WriteLine($"Loaded: {found?.Name ?? "none"}");
Console.WriteLine("=== Done ===");
""",
        "go": r"""
package main
import "fmt"
type User struct{ ID int; Name string }
type UserRepository struct{ store map[int]User }
func (r *UserRepository) Save(u User){ r.store[u.ID]=u; fmt.Printf("[Repository] saved User(%d, %s)\n", u.ID, u.Name) }
func (r *UserRepository) Find(id int) (User, bool){ u, ok := r.store[id]; fmt.Printf("[Repository] find(%d)\n", id); return u, ok }
func main(){
    fmt.Println("=== Repository Demo ===")
    repo := &UserRepository{store: make(map[int]User)}
    repo.Save(User{1, "Ada"}); repo.Save(User{2, "Lin"})
    if u, ok := repo.Find(1); ok { fmt.Printf("Loaded: %s\n", u.Name) }
    fmt.Println("=== Done ===")
}
""",
    })

def unit_of_work() -> dict[str, str]:
    p, c = "UnitOfWork", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class User:
        def __init__(self, i: int, n: str) -> None: self.id, self.name = i, n
    class UnitOfWork:
        def __init__(self) -> None: self.new, self.dirty = [], []
        def register_new(self, u: User) -> None:
            self.new.append(u); print(f"[UoW] new {u.id}")
        def register_dirty(self, u: User) -> None:
            self.dirty.append(u); print(f"[UoW] dirty {u.id}")
        def commit(self) -> None:
            print(f"[UoW] commit {len(self.new)} new, {len(self.dirty)} dirty")
            self.new.clear(); self.dirty.clear()
    uow = UnitOfWork(); u = User(1, "Ada")
    uow.register_new(u); u.name = "Augusta"; uow.register_dirty(u); uow.commit()

def main() -> None:
    print("=== UnitOfWork Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class UnitOfWork {
static class User { int id; String name; User(int i,String n){id=i;name=n;} }
    static class UnitOfWork {
        java.util.List<User> nw=new java.util.ArrayList<>(), dr=new java.util.ArrayList<>();
        void registerNew(User u){ nw.add(u); System.out.println("[UoW] new "+u.id); }
        void registerDirty(User u){ dr.add(u); System.out.println("[UoW] dirty "+u.id); }
        void commit(){ System.out.println("[UoW] commit "+nw.size()+" new, "+dr.size()+" dirty"); nw.clear(); dr.clear(); }
    }
    static void run(){ UnitOfWork u=new UnitOfWork(); User ada=new User(1,"Ada"); u.registerNew(ada); ada.name="Augusta"; u.registerDirty(ada); u.commit(); }
    public static void main(String[] args) {
        System.out.println("=== UnitOfWork Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class User { constructor(id, name) { this.id=id; this.name=name; } }
class UnitOfWork {
  constructor() { this.new_=[]; this.dirty=[]; }
  registerNew(u) { this.new_.push(u); console.log(`[UoW] new ${u.id}`); }
  registerDirty(u) { this.dirty.push(u); console.log(`[UoW] dirty ${u.id}`); }
  commit() { console.log(`[UoW] commit ${this.new_.length} new, ${this.dirty.length} dirty`); this.new_=[]; this.dirty=[]; }
}
function run() { const uow=new UnitOfWork(); const u=new User(1,"Ada"); uow.registerNew(u); u.name="Augusta"; uow.registerDirty(u); uow.commit(); }
function main() {
  console.log("=== UnitOfWork Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class User { constructor(id, name) { this.id=id; this.name=name; } }
class UnitOfWork {
  constructor() { this.new_=[]; this.dirty=[]; }
  registerNew(u) { this.new_.push(u); console.log(`[UoW] new ${u.id}`); }
  registerDirty(u) { this.dirty.push(u); console.log(`[UoW] dirty ${u.id}`); }
  commit() { console.log(`[UoW] commit ${this.new_.length} new, ${this.dirty.length} dirty`); this.new_=[]; this.dirty=[]; }
}
function run(): void { const uow=new UnitOfWork(); const u=new User(1,"Ada"); uow.registerNew(u); u.name="Augusta"; uow.registerDirty(u); uow.commit(); }
function main() {
  console.log("=== UnitOfWork Demo ===");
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
    struct User { int id; std::string name; };
    struct UnitOfWork { std::vector<User> nw, dr;
        void registerNew(const User& u){ nw.push_back(u); std::cout<<"[UoW] new "<<u.id<<"\n"; }
        void registerDirty(const User& u){ dr.push_back(u); std::cout<<"[UoW] dirty "<<u.id<<"\n"; }
        void commit(){ std::cout<<"[UoW] commit "<<nw.size()<<" new, "<<dr.size()<<" dirty\n"; nw.clear(); dr.clear(); }
    };
    UnitOfWork uow; User ada{1,"Ada"}; uow.registerNew(ada); ada.name="Augusta"; uow.registerDirty(ada); uow.commit();
}
int main() {
    std::cout << "=== UnitOfWork Demo ===\n";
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
class User { public int Id; public string Name; public User(int id,string n){Id=id;Name=n;} }
class UnitOfWork {
    readonly List<User> nw=new(), dr=new();
    public void RegisterNew(User u){ nw.Add(u); Console.WriteLine($"[UoW] new {u.Id}"); }
    public void RegisterDirty(User u){ dr.Add(u); Console.WriteLine($"[UoW] dirty {u.Id}"); }
    public void Commit(){ Console.WriteLine($"[UoW] commit {nw.Count} new, {dr.Count} dirty"); nw.Clear(); dr.Clear(); }
}
static void Run(){ var uow=new UnitOfWork(); var u=new User(1,"Ada"); uow.RegisterNew(u); u.Name="Augusta"; uow.RegisterDirty(u); uow.Commit(); }
Console.WriteLine("=== UnitOfWork Demo ===");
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
    type User struct{ ID int; Name string }
    type UnitOfWork struct{ new_, dirty []User }
    uow := &UnitOfWork{}
    ada := User{1, "Ada"}
    uow.new_ = append(uow.new_, ada); fmt.Println("[UoW] new", ada.ID)
    ada.Name = "Augusta"; uow.dirty = append(uow.dirty, ada); fmt.Println("[UoW] dirty", ada.ID)
    fmt.Printf("[UoW] commit %d new, %d dirty\n", len(uow.new_), len(uow.dirty))
}

func main() {
	fmt.Println("=== UnitOfWork Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def data_mapper() -> dict[str, str]:
    p, c = "DataMapper", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class User:
        def __init__(self, i: int, n: str) -> None: self.id, self.name = i, n
    class UserMapper:
        _db: dict[int, tuple[str, str]] = {1: ("Ada", "Lovelace")}
        @classmethod
        def to_domain(cls, uid: int) -> User | None:
            row = cls._db.get(uid)
            if not row: return None
            u = User(uid, f"{row[0]} {row[1]}")
            print(f"[Mapper] to_domain({uid}) -> {u.name}")
            return u
        @classmethod
        def insert(cls, u: User) -> None:
            parts = u.name.split(" ", 1)
            cls._db[u.id] = (parts[0], parts[1] if len(parts) > 1 else "")
            print(f"[Mapper] insert({u.id})")
    user = UserMapper.to_domain(1)
    if user: UserMapper.insert(user)

def main() -> None:
    print("=== DataMapper Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class DataMapper {
static class User { int id; String name; User(int i,String n){id=i;name=n;} }
    static class UserMapper {
        static java.util.Map<Integer,String[]> db = new java.util.HashMap<>();
        static { db.put(1, new String[]{"Ada","Lovelace"}); }
        static User toDomain(int id){ String[] r=db.get(id); if(r==null) return null;
            User u=new User(id,r[0]+" "+r[1]); System.out.println("[Mapper] to_domain("+id+")"); return u; }
        static void insert(User u){ db.put(u.id, u.name.split(" ",2)); System.out.println("[Mapper] insert("+u.id+")"); }
    }
    static void run(){ User u=UserMapper.toDomain(1); if(u!=null) UserMapper.insert(u); }
    public static void main(String[] args) {
        System.out.println("=== DataMapper Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class User { constructor(id, name) { this.id=id; this.name=name; } }
const UserMapper = {
  db: new Map([[1, ["Ada", "Lovelace"]]]),
  toDomain(id) {
    const row = this.db.get(id); if (!row) return null;
    const u = new User(id, row.join(" ")); console.log(`[Mapper] to_domain(${id})`); return u;
  },
  insert(u) { this.db.set(u.id, u.name.split(" ")); console.log(`[Mapper] insert(${u.id})`); }
};
function run() { const u = UserMapper.toDomain(1); if (u) UserMapper.insert(u); }
function main() {
  console.log("=== DataMapper Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class User { constructor(id, name) { this.id=id; this.name=name; } }
const UserMapper = {
  db: new Map([[1, ["Ada", "Lovelace"]]]),
  toDomain(id) {
    const row = this.db.get(id); if (!row) return null;
    const u = new User(id, row.join(" ")); console.log(`[Mapper] to_domain(${id})`); return u;
  },
  insert(u) { this.db.set(u.id, u.name.split(" ")); console.log(`[Mapper] insert(${u.id})`); }
};
function run(): void { const u = UserMapper.toDomain(1); if (u) UserMapper.insert(u); }
function main() {
  console.log("=== DataMapper Demo ===");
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
    struct User { int id; std::string name; };
    static std::map<int,std::pair<std::string,std::string>> db{{1,{"Ada","Lovelace"}}};
    auto toDomain = [](int id)->std::optional<User>{
        auto it=db.find(id); if(it==db.end()) return std::nullopt;
        User u{id, it->second.first+" "+it->second.second};
        std::cout<<"[Mapper] to_domain("<<id<<")\n"; return u;
    };
    if(auto u=toDomain(1)){ db[u->id]={u->name.substr(0,3), "Lovelace"}; std::cout<<"[Mapper] insert("<<u->id<<")\n"; }
}
int main() {
    std::cout << "=== DataMapper Demo ===\n";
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
class User { public int Id; public string Name; public User(int id,string n){Id=id;Name=n;} }
static class UserMapper {
    static readonly Dictionary<int,string[]> Db = new(){{1,new[]{"Ada","Lovelace"}}};
    public static User? ToDomain(int id){ if(!Db.TryGetValue(id,out var r)) return null;
        var u=new User(id,string.Join(" ",r)); Console.WriteLine($"[Mapper] to_domain({id})"); return u; }
    public static void Insert(User u){ Db[u.Id]=u.Name.Split(' '); Console.WriteLine($"[Mapper] insert({u.Id})"); }
}
static void Run(){ var u=UserMapper.ToDomain(1); if(u!=null) UserMapper.Insert(u); }
Console.WriteLine("=== DataMapper Demo ===");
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
    type User struct{ ID int; Name string }
    db := map[int][2]string{1: {"Ada", "Lovelace"}}
    row, ok := db[1]
    if ok { u := User{1, row[0] + " " + row[1]}; fmt.Println("[Mapper] to_domain(1) ->", u.Name); fmt.Println("[Mapper] insert(1)") }
}

func main() {
	fmt.Println("=== DataMapper Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def active_record() -> dict[str, str]:
    p, c = "ActiveRecord", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class User:
        _table: dict[int, dict] = {1: {"name": "Ada"}}
        def __init__(self, i: int = 0, n: str = "") -> None: self.id, self.name = i, n
        def save(self) -> None:
            User._table[self.id] = {"name": self.name}
            print(f"[ActiveRecord] save id={self.id}")
        @classmethod
        def find(cls, i: int) -> "User | None":
            row = cls._table.get(i)
            if not row: return None
            u = cls(i, row["name"])
            print(f"[ActiveRecord] find({i}) -> {u.name}")
            return u
    u = User(2, "Lin"); u.save()
    found = User.find(2)

def main() -> None:
    print("=== ActiveRecord Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ActiveRecord {
static class User {
        static java.util.Map<Integer,String> table = new java.util.HashMap<>();
        static { table.put(1,"Ada"); }
        int id; String name;
        User(int i,String n){id=i;name=n;}
        void save(){ table.put(id,name); System.out.println("[ActiveRecord] save id="+id); }
        static User find(int id){ String n=table.get(id); System.out.println("[ActiveRecord] find("+id+")"); return n==null?null:new User(id,n); }
    }
    static void run(){ User u=new User(2,"Lin"); u.save(); User f=User.find(2); }
    public static void main(String[] args) {
        System.out.println("=== ActiveRecord Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class User {
  static table = new Map([[1, "Ada"]]);
  constructor(id = 0, name = "") { this.id = id; this.name = name; }
  save() { User.table.set(this.id, this.name); console.log(`[ActiveRecord] save id=${this.id}`); }
  static find(id) { const n = User.table.get(id); console.log(`[ActiveRecord] find(${id})`); return n ? new User(id, n) : null; }
}
function run() { const u = new User(2, "Lin"); u.save(); User.find(2); }
function main() {
  console.log("=== ActiveRecord Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class User {
  static table = new Map([[1, "Ada"]]);
  constructor(id = 0, name = "") { this.id = id; this.name = name; }
  save() { User.table.set(this.id, this.name); console.log(`[ActiveRecord] save id=${this.id}`); }
  static find(id) { const n = User.table.get(id); console.log(`[ActiveRecord] find(${id})`); return n ? new User(id, n) : null; }
}
function run(): void { const u = new User(2, "Lin"); u.save(); User.find(2); }
function main() {
  console.log("=== ActiveRecord Demo ===");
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
    static std::map<int,std::string> ar_table{{1,"Ada"}};
    struct User { int id; std::string name;
        void save(){ ar_table[id]=name; std::cout<<"[ActiveRecord] save id="<<id<<"\n"; }
    };
    auto findUser=[&](int i){ auto it=ar_table.find(i); std::cout<<"[ActiveRecord] find("<<i<<")\n"; return it==ar_table.end()?std::optional<User>{}:std::optional<User>(User{i,it->second}); };
    User u{2,"Lin"}; u.save(); findUser(2);
}
int main() {
    std::cout << "=== ActiveRecord Demo ===\n";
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
class User {
    static readonly Dictionary<int,string> Table = new(){{1,"Ada"}};
    public int Id; public string Name;
    public User(int id,string name){Id=id;Name=name;}
    public void Save(){ Table[Id]=Name; Console.WriteLine($"[ActiveRecord] save id={Id}"); }
    public static User? Find(int id){ if(!Table.TryGetValue(id,out var n)) return null; Console.WriteLine($"[ActiveRecord] find({id})"); return new User(id,n); }
}
static void Run(){ new User(2,"Lin").Save(); User.Find(2); }
Console.WriteLine("=== ActiveRecord Demo ===");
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
    table := map[int]string{1: "Ada"}
    save := func(id int, name string) { table[id] = name; fmt.Println("[ActiveRecord] save id=", id) }
    find := func(id int) { fmt.Println("[ActiveRecord] find(", id, ")", table[id]) }
    save(2, "Lin"); find(2)
}

func main() {
	fmt.Println("=== ActiveRecord Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def service_layer() -> dict[str, str]:
    p, c = "ServiceLayer", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrderRepo:
        def save(self, oid: int, total: float) -> None: print(f"[Repo] saved order {oid} ${total}")
    class Order:
        def __init__(self, oid: int, items: list[float]) -> None: self.id, self.items = oid, items
        def total(self) -> float: return sum(self.items)
    class OrderService:
        def __init__(self, repo: OrderRepo) -> None: self.repo = repo
        def place(self, order: Order) -> None:
            t = order.total()
            print(f"[ServiceLayer] place order {order.id} total={t}")
            self.repo.save(order.id, t)
    svc = OrderService(OrderRepo()); svc.place(Order(10, [9.5, 4.0]))

def main() -> None:
    print("=== ServiceLayer Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ServiceLayer {
static class OrderRepo { void save(int id,double t){ System.out.println("[Repo] saved order "+id); } }
    static class Order { int id; double[] items; Order(int id,double[] it){this.id=id;items=it;}
        double total(){ double s=0; for(double x:items)s+=x; return s; } }
    static class OrderService { OrderRepo repo; OrderService(OrderRepo r){repo=r;}
        void place(Order o){ double t=o.total(); System.out.println("[ServiceLayer] place "+o.id); repo.save(o.id,t);} }
    static void run(){ new OrderService(new OrderRepo()).place(new Order(10,new double[]{9.5,4.0})); }
    public static void main(String[] args) {
        System.out.println("=== ServiceLayer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class OrderRepo { save(id, total) { console.log(`[Repo] saved order ${id}`); } }
class Order { constructor(id, items) { this.id=id; this.items=items; } total() { return this.items.reduce((a,b)=>a+b,0); } }
class OrderService { constructor(repo) { this.repo=repo; }
  place(o) { const t=o.total(); console.log(`[ServiceLayer] place ${o.id} total=${t}`); this.repo.save(o.id,t); } }
function run() { new OrderService(new OrderRepo()).place(new Order(10,[9.5,4.0])); }
function main() {
  console.log("=== ServiceLayer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class OrderRepo { save(id, total) { console.log(`[Repo] saved order ${id}`); } }
class Order { constructor(id, items) { this.id=id; this.items=items; } total() { return this.items.reduce((a,b)=>a+b,0); } }
class OrderService { constructor(repo) { this.repo=repo; }
  place(o) { const t=o.total(); console.log(`[ServiceLayer] place ${o.id} total=${t}`); this.repo.save(o.id,t); } }
function run(): void { new OrderService(new OrderRepo()).place(new Order(10,[9.5,4.0])); }
function main() {
  console.log("=== ServiceLayer Demo ===");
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
    struct OrderRepo { void save(int id,double t){ std::cout<<"[Repo] saved order "<<id<<"\n"; } };
    struct Order { int id; std::vector<double> items; double total() const { return std::accumulate(items.begin(),items.end(),0.0); } };
    struct OrderService { OrderRepo* repo; void place(const Order& o){ auto t=o.total(); std::cout<<"[ServiceLayer] place "<<o.id<<"\n"; repo->save(o.id,t);} };
    OrderRepo r; OrderService svc{&r}; Order o{10,{9.5,4.0}}; svc.place(o);
}
int main() {
    std::cout << "=== ServiceLayer Demo ===\n";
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
class OrderRepo { public void Save(int id,double t)=>Console.WriteLine($"[Repo] saved order {id}"); }
class Order { public int Id; public double[] Items; public double Total()=>Items.Sum(); }
class OrderService { readonly OrderRepo repo; public OrderService(OrderRepo r)=>repo=r;
    public void Place(Order o){ var t=o.Total(); Console.WriteLine($"[ServiceLayer] place {o.Id}"); repo.Save(o.Id,t);} }
static void Run(){ new OrderService(new OrderRepo()).Place(new Order{Id=10,Items=new[]{9.5,4.0}}); }
Console.WriteLine("=== ServiceLayer Demo ===");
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
    type Order struct{ ID int; Items []float64 }
    total := func(o Order) float64 { s:=0.0; for _,x:=range o.Items { s+=x }; return s }
    fmt.Println("[ServiceLayer] place 10 total=", total(Order{10, []float64{9.5, 4.0}}))
    fmt.Println("[Repo] saved order 10")
}

func main() {
	fmt.Println("=== ServiceLayer Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def table_data_gateway() -> dict[str, str]:
    p, c = "TableDataGateway", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class UsersGateway:
        _rows: dict[int, str] = {}
        @classmethod
        def insert(cls, i: int, name: str) -> None:
            cls._rows[i] = name; print(f"[Gateway] INSERT users id={i}")
        @classmethod
        def select(cls, i: int) -> str | None:
            v = cls._rows.get(i); print(f"[Gateway] SELECT users id={i} -> {v}"); return v
        @classmethod
        def delete(cls, i: int) -> None:
            cls._rows.pop(i, None); print(f"[Gateway] DELETE users id={i}")
    UsersGateway.insert(1, "Ada"); UsersGateway.select(1); UsersGateway.delete(1)

def main() -> None:
    print("=== TableDataGateway Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class TableDataGateway {
static class UsersGateway {
        static java.util.Map<Integer,String> rows=new java.util.HashMap<>();
        static void insert(int id,String n){ rows.put(id,n); System.out.println("[Gateway] INSERT "+id); }
        static String select(int id){ String v=rows.get(id); System.out.println("[Gateway] SELECT "+id); return v; }
        static void delete(int id){ rows.remove(id); System.out.println("[Gateway] DELETE "+id); }
    }
    static void run(){ UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }
    public static void main(String[] args) {
        System.out.println("=== TableDataGateway Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
const UsersGateway = {
  rows: new Map(),
  insert(id, name) { this.rows.set(id, name); console.log(`[Gateway] INSERT ${id}`); },
  select(id) { const v = this.rows.get(id); console.log(`[Gateway] SELECT ${id}`); return v; },
  delete(id) { this.rows.delete(id); console.log(`[Gateway] DELETE ${id}`); }
};
function run() { UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }
function main() {
  console.log("=== TableDataGateway Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
const UsersGateway = {
  rows: new Map(),
  insert(id, name) { this.rows.set(id, name); console.log(`[Gateway] INSERT ${id}`); },
  select(id) { const v = this.rows.get(id); console.log(`[Gateway] SELECT ${id}`); return v; },
  delete(id) { this.rows.delete(id); console.log(`[Gateway] DELETE ${id}`); }
};
function run(): void { UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }
function main() {
  console.log("=== TableDataGateway Demo ===");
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
    static std::map<int,std::string> gw_rows;
    auto insert=[&](int id,const std::string& n){ gw_rows[id]=n; std::cout<<"[Gateway] INSERT "<<id<<"\n"; };
    auto select=[&](int id){ std::cout<<"[Gateway] SELECT "<<id<<"\n"; return gw_rows[id]; };
    auto deleteRow=[&](int id){ gw_rows.erase(id); std::cout<<"[Gateway] DELETE "<<id<<"\n"; };
    insert(1,"Ada"); select(1); deleteRow(1);
}
int main() {
    std::cout << "=== TableDataGateway Demo ===\n";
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
static class UsersGateway {
    static readonly Dictionary<int,string> Rows = new();
    public static void Insert(int id,string n){ Rows[id]=n; Console.WriteLine($"[Gateway] INSERT {id}"); }
    public static string? Select(int id){ Console.WriteLine($"[Gateway] SELECT {id}"); Rows.TryGetValue(id,out var v); return v; }
    public static void Delete(int id){ Rows.Remove(id); Console.WriteLine($"[Gateway] DELETE {id}"); }
}
static void Run(){ UsersGateway.Insert(1,"Ada"); UsersGateway.Select(1); UsersGateway.Delete(1); }
Console.WriteLine("=== TableDataGateway Demo ===");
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
    rows := map[int]string{}
    rows[1] = "Ada"; fmt.Println("[Gateway] INSERT 1")
    fmt.Println("[Gateway] SELECT 1 ->", rows[1])
    delete(rows, 1); fmt.Println("[Gateway] DELETE 1")
}

func main() {
	fmt.Println("=== TableDataGateway Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def identity_map() -> dict[str, str]:
    p, c = "IdentityMap", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class IdentityMap:
        def __init__(self) -> None: self._cache: dict[int, object] = {}
        def get(self, cls: type, i: int, loader) -> object:
            key = (cls, i)
            if key not in self._cache:
                self._cache[key] = loader(i)
                print(f"[IdentityMap] loaded {cls.__name__}({i})")
            else:
                print(f"[IdentityMap] cache hit {cls.__name__}({i})")
            return self._cache[key]
    class User:
        def __init__(self, i: int) -> None: self.id = i
    imap = IdentityMap()
    db = {1: User(1)}
    a = imap.get(User, 1, lambda i: db[i])
    b = imap.get(User, 1, lambda i: db[i])
    print(f"Same instance: {a is b}")

def main() -> None:
    print("=== IdentityMap Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class IdentityMap {
static class IdentityMap {
        static java.util.Map<String,Object> cache=new java.util.HashMap<>();
        static Object get(String key, java.util.function.Supplier<Object> loader){
            if(!cache.containsKey(key)){ cache.put(key, loader.get()); System.out.println("[IdentityMap] loaded"); }
            else System.out.println("[IdentityMap] cache hit");
            return cache.get(key);
        }
    }
    static class User { int id; User(int i){id=i;} }
    static void run(){
        java.util.function.Supplier<Object> loader=()->new User(1);
        Object a=IdentityMap.get("User:1",loader);
        Object b=IdentityMap.get("User:1",loader);
        System.out.println("Same instance: "+(a==b));
    }
    public static void main(String[] args) {
        System.out.println("=== IdentityMap Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class IdentityMap {
  constructor() { this.cache = new Map(); }
  get(key, loader) {
    if (!this.cache.has(key)) { this.cache.set(key, loader()); console.log("[IdentityMap] loaded"); }
    else console.log("[IdentityMap] cache hit");
    return this.cache.get(key);
  }
}
function run() {
  const im = new IdentityMap();
  const loader = () => ({ id: 1 });
  const a = im.get("User:1", loader);
  const b = im.get("User:1", loader);
  console.log(`Same instance: ${a === b}`);
}
function main() {
  console.log("=== IdentityMap Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class IdentityMap {
  constructor() { this.cache = new Map(); }
  get(key, loader) {
    if (!this.cache.has(key)) { this.cache.set(key, loader()); console.log("[IdentityMap] loaded"); }
    else console.log("[IdentityMap] cache hit");
    return this.cache.get(key);
  }
}
function run(): void {
  const im = new IdentityMap();
  const loader = () => ({ id: 1 });
  const a = im.get("User:1", loader);
  const b = im.get("User:1", loader);
  console.log(`Same instance: ${a === b}`);
}
function main() {
  console.log("=== IdentityMap Demo ===");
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
    struct IdentityMap { std::map<std::string, int> cache;
        int get(const std::string& k, std::function<int()> loader){
            if(!cache.count(k)){ cache[k]=loader(); std::cout<<"[IdentityMap] loaded\n"; }
            else std::cout<<"[IdentityMap] cache hit\n";
            return cache[k];
        }
    };
    IdentityMap im; auto loader=[](){ return 42; };
    int a=im.get("User:1",loader), b=im.get("User:1",loader);
    std::cout<<"Same instance: "<<(a==b)<<std::endl;
}
int main() {
    std::cout << "=== IdentityMap Demo ===\n";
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
static class IdentityMap {
    static readonly Dictionary<string,object> Cache = new();
    public static object Get(string key, Func<object> loader){
        if(!Cache.ContainsKey(key)){ Cache[key]=loader(); Console.WriteLine("[IdentityMap] loaded"); }
        else Console.WriteLine("[IdentityMap] cache hit");
        return Cache[key];
    }
}
static void Run(){
    object a=IdentityMap.Get("User:1",()=>new{id=1});
    object b=IdentityMap.Get("User:1",()=>new{id=1});
    Console.WriteLine($"Same instance: {ReferenceEquals(a,b)}");
}
Console.WriteLine("=== IdentityMap Demo ===");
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
    cache := map[string]*struct{ ID int }{}
    load := func() *struct{ ID int } { fmt.Println("[IdentityMap] loaded"); return &struct{ ID int }{1} }
    get := func(k string) *struct{ ID int } {
        if v, ok := cache[k]; ok { fmt.Println("[IdentityMap] cache hit"); return v }
        v := load(); cache[k] = v; return v
    }
    a, b := get("User:1"), get("User:1"); fmt.Println("Same instance:", a == b)
}

func main() {
	fmt.Println("=== IdentityMap Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def lazy_load() -> dict[str, str]:
    p, c = "LazyLoad", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class OrderLinesProxy:
        def __init__(self, oid: int) -> None:
            self.oid, self._lines, self._loaded = oid, None, False
        @property
        def lines(self) -> list[str]:
            if not self._loaded:
                self._lines = [f"item-{self.oid}-A", f"item-{self.oid}-B"]
                self._loaded = True
                print(f"[LazyLoad] loaded lines for order {self.oid}")
            return self._lines or []
    proxy = OrderLinesProxy(42)
    print("[LazyLoad] proxy created, not loaded yet")
    print(f"Count: {len(proxy.lines)}")

def main() -> None:
    print("=== LazyLoad Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class LazyLoad {
static class OrderLinesProxy {
        int oid; java.util.List<String> lines; boolean loaded;
        OrderLinesProxy(int id){ oid=id; }
        java.util.List<String> getLines(){
            if(!loaded){ lines=java.util.Arrays.asList("item-A","item-B"); loaded=true;
                System.out.println("[LazyLoad] loaded lines for order "+oid); }
            return lines;
        }
    }
    static void run(){
        OrderLinesProxy p=new OrderLinesProxy(42);
        System.out.println("[LazyLoad] proxy created");
        System.out.println("Count: "+p.getLines().size());
    }
    public static void main(String[] args) {
        System.out.println("=== LazyLoad Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class OrderLinesProxy {
  constructor(oid) { this.oid = oid; this.lines = null; this.loaded = false; }
  getLines() {
    if (!this.loaded) { this.lines = [`item-${this.oid}-A`, `item-${this.oid}-B`]; this.loaded = true;
      console.log(`[LazyLoad] loaded lines for order ${this.oid}`); }
    return this.lines;
  }
}
function run() {
  const p = new OrderLinesProxy(42);
  console.log("[LazyLoad] proxy created");
  console.log(`Count: ${p.getLines().length}`);
}
function main() {
  console.log("=== LazyLoad Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class OrderLinesProxy {
  constructor(oid) { this.oid = oid; this.lines = null; this.loaded = false; }
  getLines() {
    if (!this.loaded) { this.lines = [`item-${this.oid}-A`, `item-${this.oid}-B`]; this.loaded = true;
      console.log(`[LazyLoad] loaded lines for order ${this.oid}`); }
    return this.lines;
  }
}
function run(): void {
  const p = new OrderLinesProxy(42);
  console.log("[LazyLoad] proxy created");
  console.log(`Count: ${p.getLines().length}`);
}
function main() {
  console.log("=== LazyLoad Demo ===");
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
    struct OrderLinesProxy { int oid; std::vector<std::string> lines; bool loaded=false;
        std::vector<std::string> get(){
            if(!loaded){ lines={"item-A","item-B"}; loaded=true; std::cout<<"[LazyLoad] loaded order "<<oid<<"\n"; }
            return lines;
        }
    };
    OrderLinesProxy p{42}; std::cout<<"[LazyLoad] proxy created\n";
    std::cout<<"Count: "<<p.get().size()<<std::endl;
}
int main() {
    std::cout << "=== LazyLoad Demo ===\n";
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
class OrderLinesProxy {
    readonly int Oid; List<string>? Lines; bool Loaded;
    public OrderLinesProxy(int oid)=>Oid=oid;
    public List<string> GetLines(){
        if(!Loaded){ Lines=new(){"item-A","item-B"}; Loaded=true; Console.WriteLine($"[LazyLoad] loaded order {Oid}"); }
        return Lines!;
    }
}
static void Run(){ var p=new OrderLinesProxy(42); Console.WriteLine("[LazyLoad] proxy created"); Console.WriteLine($"Count: {p.GetLines().Count}"); }
Console.WriteLine("=== LazyLoad Demo ===");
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
    type Proxy struct{ oid int; loaded bool; lines []string }
    p := Proxy{oid: 42}
    fmt.Println("[LazyLoad] proxy created")
    if !p.loaded { p.lines = []string{"A", "B"}; p.loaded = true; fmt.Println("[LazyLoad] loaded order 42") }
    fmt.Println("Count:", len(p.lines))
}

func main() {
	fmt.Println("=== LazyLoad Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def domain_model() -> dict[str, str]:
    p, c = "DomainModel", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Line:
        def __init__(self, price: float, qty: int) -> None: self.price, self.qty = price, qty
    class Order:
        def __init__(self, oid: int, lines: list[Line]) -> None: self.id, self.lines = oid, lines
        def calculate_total(self) -> float:
            sub = sum(l.price * l.qty for l in self.lines)
            tax = sub * 0.08
            total = sub + tax
            print(f"[DomainModel] order {self.id} sub={sub:.2f} tax={tax:.2f} total={total:.2f}")
            return total
    Order(7, [Line(10, 2), Line(5, 1)]).calculate_total()

def main() -> None:
    print("=== DomainModel Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class DomainModel {
static class Line { double price; int qty; Line(double p,int q){price=p;qty=q;} }
    static class Order { int id; java.util.List<Line> lines;
        Order(int id,java.util.List<Line> ls){this.id=id;lines=ls;}
        double calculateTotal(){ double sub=0; for(Line l:lines) sub+=l.price*l.qty; double tax=sub*0.08; double total=sub+tax;
            System.out.printf("[DomainModel] order %d total=%.2f%n",id,total); return total; } }
    static void run(){ new Order(7,java.util.Arrays.asList(new Line(10,2),new Line(5,1))).calculateTotal(); }
    public static void main(String[] args) {
        System.out.println("=== DomainModel Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Line { constructor(price, qty) { this.price=price; this.qty=qty; } }
class Order {
  constructor(id, lines) { this.id=id; this.lines=lines; }
  calculateTotal() {
    const sub = this.lines.reduce((s,l)=>s+l.price*l.qty,0);
    const tax = sub*0.08, total = sub+tax;
    console.log(`[DomainModel] order ${this.id} total=${total.toFixed(2)}`); return total;
  }
}
function run() { new Order(7,[new Line(10,2),new Line(5,1)]).calculateTotal(); }
function main() {
  console.log("=== DomainModel Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Line { constructor(price, qty) { this.price=price; this.qty=qty; } }
class Order {
  constructor(id, lines) { this.id=id; this.lines=lines; }
  calculateTotal() {
    const sub = this.lines.reduce((s,l)=>s+l.price*l.qty,0);
    const tax = sub*0.08, total = sub+tax;
    console.log(`[DomainModel] order ${this.id} total=${total.toFixed(2)}`); return total;
  }
}
function run(): void { new Order(7,[new Line(10,2),new Line(5,1)]).calculateTotal(); }
function main() {
  console.log("=== DomainModel Demo ===");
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
    struct Line { double price; int qty; };
    struct Order { int id; std::vector<Line> lines;
        double calculateTotal() const { double sub=0; for(auto& l:lines) sub+=l.price*l.qty; double tax=sub*0.08, total=sub+tax;
            std::cout<<"[DomainModel] order "<<id<<" total="<<total<<std::endl; return total; }
    };
    Order{7,{{10,2},{5,1}}}.calculateTotal();
}
int main() {
    std::cout << "=== DomainModel Demo ===\n";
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
class Line { public double Price; public int Qty; public Line(double p,int q){Price=p;Qty=q;} }
class Order { public int Id; public List<Line> Lines;
    public double CalculateTotal(){ var sub=Lines.Sum(l=>l.Price*l.Qty); var total=sub*1.08;
        Console.WriteLine($"[DomainModel] order {Id} total={total:F2}"); return total; } }
static void Run(){ new Order{Id=7,Lines=new(){new Line(10,2),new Line(5,1)}}.CalculateTotal(); }
Console.WriteLine("=== DomainModel Demo ===");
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
    type Line struct{ Price float64; Qty int }
    lines := []Line{{10, 2}, {5, 1}}
    sub := 0.0; for _, l := range lines { sub += l.Price * float64(l.Qty) }
    total := sub * 1.08
    fmt.Printf("[DomainModel] order 7 total=%.2f\n", total)
}

func main() {
	fmt.Println("=== DomainModel Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def transaction_script() -> dict[str, str]:
    p, c = "TransactionScript", "04-enterprise"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class ProcessOrderScript:
        @staticmethod
        def run(order_id: int, amount: float) -> None:
            print(f"[TransactionScript] validate order {order_id}")
            print(f"[TransactionScript] charge ${amount:.2f}")
            print(f"[TransactionScript] send confirmation for {order_id}")
    ProcessOrderScript.run(99, 120.50)

def main() -> None:
    print("=== TransactionScript Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class TransactionScript {
static class ProcessOrderScript {
        static void run(int orderId, double amount){
            System.out.println("[TransactionScript] validate order "+orderId);
            System.out.println("[TransactionScript] charge $"+amount);
            System.out.println("[TransactionScript] send confirmation");
        }
    }
    static void run(){ ProcessOrderScript.run(99,120.50); }
    public static void main(String[] args) {
        System.out.println("=== TransactionScript Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class ProcessOrderScript {
  static run(orderId, amount) {
    console.log(`[TransactionScript] validate order ${orderId}`);
    console.log(`[TransactionScript] charge $${amount}`);
    console.log(`[TransactionScript] send confirmation`);
  }
}
function run() { ProcessOrderScript.run(99, 120.5); }
function main() {
  console.log("=== TransactionScript Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class ProcessOrderScript {
  static run(orderId, amount) {
    console.log(`[TransactionScript] validate order ${orderId}`);
    console.log(`[TransactionScript] charge $${amount}`);
    console.log(`[TransactionScript] send confirmation`);
  }
}
function run(): void { ProcessOrderScript.run(99, 120.5); }
function main() {
  console.log("=== TransactionScript Demo ===");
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
    auto script = [](int id, double amt){
        std::cout<<"[TransactionScript] validate order "<<id<<"\n";
        std::cout<<"[TransactionScript] charge $"<<amt<<"\n";
        std::cout<<"[TransactionScript] send confirmation\n";
    };
    script(99, 120.5);
}
int main() {
    std::cout << "=== TransactionScript Demo ===\n";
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
static class ProcessOrderScript {
    public static void Run(int orderId, double amount){
        Console.WriteLine($"[TransactionScript] validate order {orderId}");
        Console.WriteLine($"[TransactionScript] charge ${amount}");
        Console.WriteLine("[TransactionScript] send confirmation");
    }
}
static void Run(){ ProcessOrderScript.Run(99, 120.50); }
Console.WriteLine("=== TransactionScript Demo ===");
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
    orderID, amount := 99, 120.50
    fmt.Println("[TransactionScript] validate order", orderID)
    fmt.Println("[TransactionScript] charge $", amount)
    fmt.Println("[TransactionScript] send confirmation")
}

func main() {
	fmt.Println("=== TransactionScript Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['repository', 'unit_of_work', 'data_mapper', 'active_record', 'service_layer', 'table_data_gateway', 'identity_map', 'lazy_load', 'domain_model', 'transaction_script']