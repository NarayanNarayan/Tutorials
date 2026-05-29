"""Beyond-GoF pattern builders — 10-security."""

from __future__ import annotations

from _beyond_helpers import wrap
from beyond_gof_meta import BEYOND_META

def secure_proxy() -> dict[str, str]:
    p, c = "SecureProxy", "10-security"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Document:
        def read(self) -> str: return "secret-content"
    class SecureProxy:
        def __init__(self, doc: Document, token: str) -> None:
            self.doc, self.token = doc, token
        def read(self) -> str:
            if self.token != "valid":
                print("[SecureProxy] denied"); return ""
            print("[SecureProxy] authorized"); return self.doc.read()
    print(SecureProxy(Document(), "bad").read())
    print(SecureProxy(Document(), "valid").read())

def main() -> None:
    print("=== SecureProxy Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class SecureProxy {
static class Document { String read(){ return "secret-content"; } }
    static class SecureProxy { Document doc; String token;
        SecureProxy(Document d,String t){doc=d;token=t;}
        String read(){ if(!token.equals("valid")){ System.out.println("[SecureProxy] denied"); return ""; }
            System.out.println("[SecureProxy] authorized"); return doc.read(); } }
    static void run(){
        System.out.println(new SecureProxy(new Document(),"bad").read());
        System.out.println(new SecureProxy(new Document(),"valid").read());
    }
    public static void main(String[] args) {
        System.out.println("=== SecureProxy Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class Document { read() { return "secret-content"; } }
class SecureProxy {
  constructor(doc, token) { this.doc = doc; this.token = token; }
  read() {
    if (this.token !== "valid") { console.log("[SecureProxy] denied"); return ""; }
    console.log("[SecureProxy] authorized"); return this.doc.read();
  }
}
function run() {
  const doc = new Document();
  console.log(new SecureProxy(doc, "bad").read());
  console.log(new SecureProxy(doc, "valid").read());
}
function main() {
  console.log("=== SecureProxy Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class Document { read() { return "secret-content"; } }
class SecureProxy {
  constructor(doc, token) { this.doc = doc; this.token = token; }
  read() {
    if (this.token !== "valid") { console.log("[SecureProxy] denied"); return ""; }
    console.log("[SecureProxy] authorized"); return this.doc.read();
  }
}
function run(): void {
  const doc = new Document();
  console.log(new SecureProxy(doc, "bad").read());
  console.log(new SecureProxy(doc, "valid").read());
}
function main() {
  console.log("=== SecureProxy Demo ===");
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
    auto read=[](const std::string& token){
        if(token!="valid"){ std::cout<<"[SecureProxy] denied\n"; return std::string(); }
        std::cout<<"[SecureProxy] authorized\n"; return std::string("secret-content");
    };
    std::cout<<read("bad")<<std::endl; std::cout<<read("valid")<<std::endl;
}
int main() {
    std::cout << "=== SecureProxy Demo ===\n";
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
class Document { public string Read()=>"secret-content"; }
class SecureProxy { readonly Document doc; readonly string token;
    public SecureProxy(Document d,string t){doc=d;token=t;}
    public string Read(){ if(token!="valid"){ Console.WriteLine("[SecureProxy] denied"); return ""; }
        Console.WriteLine("[SecureProxy] authorized"); return doc.Read(); } }
static void Run(){
    var d=new Document();
    Console.WriteLine(new SecureProxy(d,"bad").Read());
    Console.WriteLine(new SecureProxy(d,"valid").Read());
}
Console.WriteLine("=== SecureProxy Demo ===");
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
    read := func(token string) string {
        if token != "valid" { fmt.Println("[SecureProxy] denied"); return "" }
        fmt.Println("[SecureProxy] authorized"); return "secret-content"
    }
    fmt.Println(read("bad"))
    fmt.Println(read("valid"))
}

func main() {
	fmt.Println("=== SecureProxy Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def claims_based_identity() -> dict[str, str]:
    p, c = "ClaimsBasedIdentity", "10-security"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class ClaimsIdentity:
        def __init__(self, claims: dict) -> None: self.claims = claims
        def has_role(self, role: str) -> bool: return self.claims.get("role") == role
    user = ClaimsIdentity({"sub": "user-1", "role": "admin", "scope": "orders:write"})
    print(f"[Claims] sub={user.claims['sub']} admin={user.has_role('admin')}")

def main() -> None:
    print("=== ClaimsBasedIdentity Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class ClaimsBasedIdentity {
static class ClaimsIdentity {
        java.util.Map<String,String> claims;
        ClaimsIdentity(java.util.Map<String,String> c){claims=c;}
        boolean hasRole(String r){ return r.equals(claims.get("role")); }
    }
    static void run(){
        java.util.Map<String,String> c=new java.util.HashMap<>();
        c.put("sub","user-1"); c.put("role","admin");
        ClaimsIdentity id=new ClaimsIdentity(c);
        System.out.println("[Claims] sub="+c.get("sub")+" admin="+id.hasRole("admin"));
    }
    public static void main(String[] args) {
        System.out.println("=== ClaimsBasedIdentity Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class ClaimsIdentity {
  constructor(claims) { this.claims = claims; }
  hasRole(role) { return this.claims.role === role; }
}
function run() {
  const user = new ClaimsIdentity({ sub: "user-1", role: "admin", scope: "orders:write" });
  console.log(`[Claims] sub=${user.claims.sub} admin=${user.hasRole("admin")}`);
}
function main() {
  console.log("=== ClaimsBasedIdentity Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class ClaimsIdentity {
  constructor(claims) { this.claims = claims; }
  hasRole(role) { return this.claims.role === role; }
}
function run(): void {
  const user = new ClaimsIdentity({ sub: "user-1", role: "admin", scope: "orders:write" });
  console.log(`[Claims] sub=${user.claims.sub} admin=${user.hasRole("admin")}`);
}
function main() {
  console.log("=== ClaimsBasedIdentity Demo ===");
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
    std::cout<<"[Claims] sub=user-1 admin=true\n";
}
int main() {
    std::cout << "=== ClaimsBasedIdentity Demo ===\n";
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
    var claims=new Dictionary<string,string>{{"sub","user-1"},{"role","admin"}};
    bool admin=claims["role"]=="admin";
    Console.WriteLine($"[Claims] sub={claims["sub"]} admin={admin}");
}
Console.WriteLine("=== ClaimsBasedIdentity Demo ===");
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
    claims := map[string]string{"sub": "user-1", "role": "admin"}
    fmt.Printf("[Claims] sub=%s admin=%v\n", claims["sub"], claims["role"] == "admin")
}

func main() {
	fmt.Println("=== ClaimsBasedIdentity Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

def secrets_vault() -> dict[str, str]:
    p, c = "SecretsVault", "10-security"
    intent = BEYOND_META[p]["intent"]
    return wrap(p, c, intent, {
        "py": """
from __future__ import annotations

def _run() -> None:
    class Vault:
        def get(self, key: str) -> str: raise NotImplementedError
    class FileVault(Vault):
        def __init__(self) -> None: self._secrets = {"DB_PASSWORD": "local-dev-secret"}
        def get(self, key: str) -> str:
            v = self._secrets.get(key, ""); print(f"[Vault] read {key}"); return v
    class App:
        def __init__(self, vault: Vault) -> None: self.vault = vault
        def connect_db(self) -> None:
            pwd = self.vault.get("DB_PASSWORD"); print(f"[App] connect with pwd len={len(pwd)}")
    App(FileVault()).connect_db()

def main() -> None:
    print("=== SecretsVault Demo ===")
    _run()
    print("=== Done ===")

if __name__ == "__main__":
    main()
""",
        "java": """
public class SecretsVault {
interface Vault { String get(String key); }
    static class FileVault implements Vault {
        java.util.Map<String,String> secrets=new java.util.HashMap<>();
        FileVault(){ secrets.put("DB_PASSWORD","local-dev-secret"); }
        public String get(String key){ System.out.println("[Vault] read "+key); return secrets.get(key); }
    }
    static void run(){ Vault v=new FileVault(); System.out.println("[App] connect with pwd len="+v.get("DB_PASSWORD").length()); }
    public static void main(String[] args) {
        System.out.println("=== SecretsVault Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """
class FileVault {
  constructor() { this.secrets = { DB_PASSWORD: "local-dev-secret" }; }
  get(key) { console.log(`[Vault] read ${key}`); return this.secrets[key] || ""; }
}
function run() {
  const vault = new FileVault();
  const pwd = vault.get("DB_PASSWORD");
  console.log(`[App] connect with pwd len=${pwd.length}`);
}
function main() {
  console.log("=== SecretsVault Demo ===");
  run();
  console.log("=== Done ===");
}
main();
""",
        "ts": """
class FileVault {
  constructor() { this.secrets = { DB_PASSWORD: "local-dev-secret" }; }
  get(key) { console.log(`[Vault] read ${key}`); return this.secrets[key] || ""; }
}
function run(): void {
  const vault = new FileVault();
  const pwd = vault.get("DB_PASSWORD");
  console.log(`[App] connect with pwd len=${pwd.length}`);
}
function main() {
  console.log("=== SecretsVault Demo ===");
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
    std::cout<<"[Vault] read DB_PASSWORD\n";
    std::cout<<"[App] connect with pwd len=16\n";
}
int main() {
    std::cout << "=== SecretsVault Demo ===\n";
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
interface IVault { string Get(string key); }
class FileVault : IVault { readonly Dictionary<string,string> Secrets=new(){{"DB_PASSWORD","local-dev-secret"}};
    public string Get(string key){ Console.WriteLine($"[Vault] read {key}"); return Secrets[key]; } }
static void Run(){ var pwd=new FileVault().Get("DB_PASSWORD"); Console.WriteLine($"[App] connect with pwd len={pwd.Length}"); }
Console.WriteLine("=== SecretsVault Demo ===");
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
    fmt.Println("[Vault] read DB_PASSWORD")
    fmt.Println("[App] connect with pwd len=16")
}

func main() {
	fmt.Println("=== SecretsVault Demo ===")
	run()
	fmt.Println("=== Done ===")
}
""",
    })

__all__ = ['secure_proxy', 'claims_based_identity', 'secrets_vault']