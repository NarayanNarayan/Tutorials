#!/usr/bin/env python3
"""One-shot generator for _beyond_builders/*.py modules (58 patterns)."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parent / "_beyond_builders"
ROOT.mkdir(exist_ok=True)

# fmt: off
DEMOS: dict[str, dict] = {
    # --- 04-enterprise ---
    "Repository": {
        "cat": "04-enterprise",
        "py": '''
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
''',
        "java": '''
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
''',
        "js": '''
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
''',
        "ts": '''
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
''',
        "cpp": '''
#include <iostream>
#include <map>
#include <optional>
#include <string>
struct User { int id; std::string name; };
struct UserRepository {
    std::map<int, User> store;
    void save(const User& u) { store[u.id] = u; std::cout << "[Repository] saved User(" << u.id << ", " << u.name << ")\\n"; }
    std::optional<User> find(int id) const { std::cout << "[Repository] find(" << id << ")\\n"; auto it = store.find(id); return it == store.end() ? std::nullopt : std::optional(it->second); }
};
int main() {
    std::cout << "=== Repository Demo ===\\n";
    UserRepository repo;
    repo.save({1, "Ada"}); repo.save({2, "Lin"});
    if (auto u = repo.find(1)) std::cout << "Loaded: " << u->name << "\\n";
    std::cout << "=== Done ===\\n";
}
''',
        "cs": '''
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
''',
        "go": '''
package main
import "fmt"
type User struct{ ID int; Name string }
type UserRepository struct{ store map[int]User }
func (r *UserRepository) Save(u User){ r.store[u.ID]=u; fmt.Printf("[Repository] saved User(%d, %s)\\n", u.ID, u.Name) }
func (r *UserRepository) Find(id int) (User, bool){ u, ok := r.store[id]; fmt.Printf("[Repository] find(%d)\\n", id); return u, ok }
func main(){
    fmt.Println("=== Repository Demo ===")
    repo := &UserRepository{store: make(map[int]User)}
    repo.Save(User{1, "Ada"}); repo.Save(User{2, "Lin"})
    if u, ok := repo.Find(1); ok { fmt.Printf("Loaded: %s\\n", u.Name) }
    fmt.Println("=== Done ===")
}
''',
    },
}
# fmt: on

# Due to size, load remaining demos from companion data file (57 patterns; keep Repository)
_repository_demo = DEMOS["Repository"]
exec(open(Path(__file__).with_name("_beyond_demo_data.py")).read(), globals())
DEMOS["Repository"] = _repository_demo

CATEGORY_FILES = {
    "04-enterprise": "04_enterprise.py",
    "05-architecture": "05_architecture.py",
    "06-concurrency": "06_concurrency.py",
    "07-integration": "07_integration.py",
    "08-frontend": "08_frontend.py",
    "09-grasp-and-oop": "09_grasp.py",
    "10-security": "10_security.py",
    "11-posa": "11_posa.py",
}

PATTERN_ORDER = {
    "04-enterprise": ["Repository", "UnitOfWork", "DataMapper", "ActiveRecord", "ServiceLayer",
                      "TableDataGateway", "IdentityMap", "LazyLoad", "DomainModel", "TransactionScript"],
    "05-architecture": ["MVC", "MVP", "MVVM", "LayeredArchitecture", "Hexagonal", "CleanArchitecture",
                        "Microservices", "EventDriven", "CQRS", "EventSourcing", "Saga", "ApiGateway",
                        "BFF", "CircuitBreaker", "Bulkhead"],
    "06-concurrency": ["ProducerConsumer", "ThreadPool", "ReadWriteLock", "FuturePromise", "ActorModel",
                       "MapReduce", "GuardedSuspension", "ObjectPool"],
    "07-integration": ["AntiCorruptionLayer", "StranglerFig", "Outbox", "IdempotentConsumer",
                       "RetryWithBackoff", "DatabasePerService"],
    "08-frontend": ["FluxRedux", "ContainerPresentational", "OptimisticUI", "InfiniteScroll", "RealtimePush"],
    "09-grasp-and-oop": ["GRASP", "DependencyInjection", "InversionOfControl", "NullObject", "Specification"],
    "10-security": ["SecureProxy", "ClaimsBasedIdentity", "SecretsVault"],
    "11-posa": ["Reactor", "Proactor", "ActiveObject", "Broker", "LeaderFollowers", "HalfSyncHalfAsync"],
}


def fn_name(pattern: str) -> str:
    out = []
    for i, ch in enumerate(pattern):
        if ch.isupper() and i > 0 and pattern[i - 1].islower():
            out.append("_")
        out.append(ch.lower())
    return "".join(out)


def escape_triple(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"""', '\\"\\"\\"')


def write_category_module(cat: str, filename: str, patterns: list[str]) -> None:
    lines = [
        '"""Beyond-GoF pattern builders — %s."""' % cat,
        "",
        "from __future__ import annotations",
        "",
        "from _beyond_helpers import wrap",
        "from beyond_gof_meta import BEYOND_META",
        "",
    ]
    exports = []
    for p in patterns:
        d = DEMOS[p]
        exports.append(fn_name(p))
        lines.append(f"def {fn_name(p)}() -> dict[str, str]:")
        lines.append(f'    p, c = "{p}", "{cat}"')
        lines.append('    intent = BEYOND_META[p]["intent"]')
        lines.append("    return wrap(p, c, intent, {")
        for lang in ("py", "java", "js", "ts", "cpp", "cs", "go"):
            body = d[lang].strip("\n")
            # Raw strings keep \\n as literal backslash-n for C++/Go source literals.
            prefix = "r" if lang in ("cpp", "go") else ""
            lines.append(f'        "{lang}": {prefix}"""')
            lines.append(body)
            lines.append('""",')
        lines.append("    })")
        lines.append("")
    lines.append("__all__ = " + repr(exports))
    (ROOT / filename).write_text("\n".join(lines), encoding="utf-8")


def write_init() -> None:
    imports = []
    builder_entries = []
    for cat, fname in CATEGORY_FILES.items():
        mod = fname.replace(".py", "")
        imports.append(f"from . import {mod} as _{mod.replace('-', '_')}")
        for p in PATTERN_ORDER[cat]:
            fn = fn_name(p)
            builder_entries.append(f'    "{p}": _{mod.replace("-", "_")}.{fn},')
    text = '''"""Beyond-GoF pattern builder registry."""

from __future__ import annotations

import importlib

'''
    # Fix numeric module names
    for cat, fname in CATEGORY_FILES.items():
        mod = fname[:-3]
        text += f'_{mod} = importlib.import_module(".{mod}", __package__)\n'
    text += "\nBUILDERS: dict[str, callable] = {\n"
    for cat in CATEGORY_FILES:
        mod = CATEGORY_FILES[cat][:-3]
        for p in PATTERN_ORDER[cat]:
            text += f'    "{p}": _{mod}.{fn_name(p)},\n'
    text += "}\n\n__all__ = [\"BUILDERS\"]\n"
    (ROOT / "__init__.py").write_text(text, encoding="utf-8")


if __name__ == "__main__":
    for cat, fname in CATEGORY_FILES.items():
        write_category_module(cat, fname, PATTERN_ORDER[cat])
    write_init()
    total = sum(len(v) for v in PATTERN_ORDER.values())
    print(f"Wrote {len(CATEGORY_FILES)} modules + __init__.py ({total} patterns)")
