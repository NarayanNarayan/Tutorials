# fmt: off
"""Raw demo cores for 57 beyond-GoF patterns (no main wrappers)."""

PATTERN_BODIES: list[tuple] = []

def P(name, cat, py, java, js, cpp, cs, go, ts=None):
    PATTERN_BODIES.append((name, cat, py, java, js, ts or js, cpp, cs, go))

# --- 04-enterprise (9) ---
P("UnitOfWork", "04-enterprise",
'''def _run() -> None:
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
    uow.register_new(u); u.name = "Augusta"; uow.register_dirty(u); uow.commit()''',
'''    static class User { int id; String name; User(int i,String n){id=i;name=n;} }
    static class UnitOfWork {
        java.util.List<User> nw=new java.util.ArrayList<>(), dr=new java.util.ArrayList<>();
        void registerNew(User u){ nw.add(u); System.out.println("[UoW] new "+u.id); }
        void registerDirty(User u){ dr.add(u); System.out.println("[UoW] dirty "+u.id); }
        void commit(){ System.out.println("[UoW] commit "+nw.size()+" new, "+dr.size()+" dirty"); nw.clear(); dr.clear(); }
    }
    static void run(){ UnitOfWork u=new UnitOfWork(); User ada=new User(1,"Ada"); u.registerNew(ada); ada.name="Augusta"; u.registerDirty(ada); u.commit(); }''',
'''class User { constructor(id, name) { this.id=id; this.name=name; } }
class UnitOfWork {
  constructor() { this.new_=[]; this.dirty=[]; }
  registerNew(u) { this.new_.push(u); console.log(`[UoW] new ${u.id}`); }
  registerDirty(u) { this.dirty.push(u); console.log(`[UoW] dirty ${u.id}`); }
  commit() { console.log(`[UoW] commit ${this.new_.length} new, ${this.dirty.length} dirty`); this.new_=[]; this.dirty=[]; }
}
function run() { const uow=new UnitOfWork(); const u=new User(1,"Ada"); uow.registerNew(u); u.name="Augusta"; uow.registerDirty(u); uow.commit(); }''',
'''void run() {
    struct User { int id; std::string name; };
    struct UnitOfWork { std::vector<User> nw, dr;
        void registerNew(const User& u){ nw.push_back(u); std::cout<<"[UoW] new "<<u.id<<"\\n"; }
        void registerDirty(const User& u){ dr.push_back(u); std::cout<<"[UoW] dirty "<<u.id<<"\\n"; }
        void commit(){ std::cout<<"[UoW] commit "<<nw.size()<<" new, "<<dr.size()<<" dirty\\n"; nw.clear(); dr.clear(); }
    };
    UnitOfWork uow; User ada{1,"Ada"}; uow.registerNew(ada); ada.name="Augusta"; uow.registerDirty(ada); uow.commit();
}''',
'''class User { public int Id; public string Name; public User(int id,string n){Id=id;Name=n;} }
class UnitOfWork {
    readonly List<User> nw=new(), dr=new();
    public void RegisterNew(User u){ nw.Add(u); Console.WriteLine($"[UoW] new {u.Id}"); }
    public void RegisterDirty(User u){ dr.Add(u); Console.WriteLine($"[UoW] dirty {u.Id}"); }
    public void Commit(){ Console.WriteLine($"[UoW] commit {nw.Count} new, {dr.Count} dirty"); nw.Clear(); dr.Clear(); }
}
static void Run(){ var uow=new UnitOfWork(); var u=new User(1,"Ada"); uow.RegisterNew(u); u.Name="Augusta"; uow.RegisterDirty(u); uow.Commit(); }''',
'''func run() {
    type User struct{ ID int; Name string }
    type UnitOfWork struct{ new_, dirty []User }
    uow := &UnitOfWork{}
    ada := User{1, "Ada"}
    uow.new_ = append(uow.new_, ada); fmt.Println("[UoW] new", ada.ID)
    ada.Name = "Augusta"; uow.dirty = append(uow.dirty, ada); fmt.Println("[UoW] dirty", ada.ID)
    fmt.Printf("[UoW] commit %d new, %d dirty\\n", len(uow.new_), len(uow.dirty))
}''')

P("DataMapper", "04-enterprise",
'''def _run() -> None:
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
    if user: UserMapper.insert(user)''',
'''    static class User { int id; String name; User(int i,String n){id=i;name=n;} }
    static class UserMapper {
        static java.util.Map<Integer,String[]> db = new java.util.HashMap<>();
        static { db.put(1, new String[]{"Ada","Lovelace"}); }
        static User toDomain(int id){ String[] r=db.get(id); if(r==null) return null;
            User u=new User(id,r[0]+" "+r[1]); System.out.println("[Mapper] to_domain("+id+")"); return u; }
        static void insert(User u){ db.put(u.id, u.name.split(" ",2)); System.out.println("[Mapper] insert("+u.id+")"); }
    }
    static void run(){ User u=UserMapper.toDomain(1); if(u!=null) UserMapper.insert(u); }''',
'''class User { constructor(id, name) { this.id=id; this.name=name; } }
const UserMapper = {
  db: new Map([[1, ["Ada", "Lovelace"]]]),
  toDomain(id) {
    const row = this.db.get(id); if (!row) return null;
    const u = new User(id, row.join(" ")); console.log(`[Mapper] to_domain(${id})`); return u;
  },
  insert(u) { this.db.set(u.id, u.name.split(" ")); console.log(`[Mapper] insert(${u.id})`); }
};
function run() { const u = UserMapper.toDomain(1); if (u) UserMapper.insert(u); }''',
'''void run() {
    struct User { int id; std::string name; };
    static std::map<int,std::pair<std::string,std::string>> db{{1,{"Ada","Lovelace"}}};
    auto toDomain = [](int id)->std::optional<User>{
        auto it=db.find(id); if(it==db.end()) return std::nullopt;
        User u{id, it->second.first+" "+it->second.second};
        std::cout<<"[Mapper] to_domain("<<id<<")\\n"; return u;
    };
    if(auto u=toDomain(1)){ db[u->id]={u->name.substr(0,3), "Lovelace"}; std::cout<<"[Mapper] insert("<<u->id<<")\\n"; }
}''',
'''class User { public int Id; public string Name; public User(int id,string n){Id=id;Name=n;} }
static class UserMapper {
    static readonly Dictionary<int,string[]> Db = new(){{1,new[]{"Ada","Lovelace"}}};
    public static User? ToDomain(int id){ if(!Db.TryGetValue(id,out var r)) return null;
        var u=new User(id,string.Join(" ",r)); Console.WriteLine($"[Mapper] to_domain({id})"); return u; }
    public static void Insert(User u){ Db[u.Id]=u.Name.Split(' '); Console.WriteLine($"[Mapper] insert({u.Id})"); }
}
static void Run(){ var u=UserMapper.ToDomain(1); if(u!=null) UserMapper.Insert(u); }''',
'''func run() {
    type User struct{ ID int; Name string }
    db := map[int][2]string{1: {"Ada", "Lovelace"}}
    row, ok := db[1]
    if ok { u := User{1, row[0] + " " + row[1]}; fmt.Println("[Mapper] to_domain(1) ->", u.Name); fmt.Println("[Mapper] insert(1)") }
}''')

# Continue file - ActiveRecord through TransactionScript
P("ActiveRecord", "04-enterprise",
'''def _run() -> None:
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
    found = User.find(2)''',
'''    static class User {
        static java.util.Map<Integer,String> table = new java.util.HashMap<>();
        static { table.put(1,"Ada"); }
        int id; String name;
        User(int i,String n){id=i;name=n;}
        void save(){ table.put(id,name); System.out.println("[ActiveRecord] save id="+id); }
        static User find(int id){ String n=table.get(id); System.out.println("[ActiveRecord] find("+id+")"); return n==null?null:new User(id,n); }
    }
    static void run(){ User u=new User(2,"Lin"); u.save(); User f=User.find(2); }''',
'''class User {
  static table = new Map([[1, "Ada"]]);
  constructor(id = 0, name = "") { this.id = id; this.name = name; }
  save() { User.table.set(this.id, this.name); console.log(`[ActiveRecord] save id=${this.id}`); }
  static find(id) { const n = User.table.get(id); console.log(`[ActiveRecord] find(${id})`); return n ? new User(id, n) : null; }
}
function run() { const u = new User(2, "Lin"); u.save(); User.find(2); }''',
'''void run() {
    struct User {
        static std::map<int,std::string> table; int id; std::string name;
        void save(){ table[id]=name; std::cout<<"[ActiveRecord] save id="<<id<<"\\n"; }
        static std::optional<User> find(int i){ auto it=table.find(i); std::cout<<"[ActiveRecord] find("<<i<<")\\n";
            return it==table.end()?std::nullopt:std::optional<User>(User{i,it->second}); }
    };
    std::map<int,std::string> User::table{{1,"Ada"}};
    User u{2,"Lin"}; u.save(); User::find(2);
}''',
'''class User {
    static readonly Dictionary<int,string> Table = new(){{1,"Ada"}};
    public int Id; public string Name;
    public User(int id,string name){Id=id;Name=name;}
    public void Save(){ Table[Id]=Name; Console.WriteLine($"[ActiveRecord] save id={Id}"); }
    public static User? Find(int id){ if(!Table.TryGetValue(id,out var n)) return null; Console.WriteLine($"[ActiveRecord] find({id})"); return new User(id,n); }
}
static void Run(){ new User(2,"Lin").Save(); User.Find(2); }''',
'''func run() {
    table := map[int]string{1: "Ada"}
    save := func(id int, name string) { table[id] = name; fmt.Println("[ActiveRecord] save id=", id) }
    find := func(id int) { fmt.Println("[ActiveRecord] find(", id, ")", table[id]) }
    save(2, "Lin"); find(2)
}''')

P("ServiceLayer", "04-enterprise",
'''def _run() -> None:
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
    svc = OrderService(OrderRepo()); svc.place(Order(10, [9.5, 4.0]))''',
'''    static class OrderRepo { void save(int id,double t){ System.out.println("[Repo] saved order "+id); } }
    static class Order { int id; double[] items; Order(int id,double[] it){this.id=id;items=it;}
        double total(){ double s=0; for(double x:items)s+=x; return s; } }
    static class OrderService { OrderRepo repo; OrderService(OrderRepo r){repo=r;}
        void place(Order o){ double t=o.total(); System.out.println("[ServiceLayer] place "+o.id); repo.save(o.id,t);} }
    static void run(){ new OrderService(new OrderRepo()).place(new Order(10,new double[]{9.5,4.0})); }''',
'''class OrderRepo { save(id, total) { console.log(`[Repo] saved order ${id}`); } }
class Order { constructor(id, items) { this.id=id; this.items=items; } total() { return this.items.reduce((a,b)=>a+b,0); } }
class OrderService { constructor(repo) { this.repo=repo; }
  place(o) { const t=o.total(); console.log(`[ServiceLayer] place ${o.id} total=${t}`); this.repo.save(o.id,t); } }
function run() { new OrderService(new OrderRepo()).place(new Order(10,[9.5,4.0])); }''',
'''void run() {
    struct OrderRepo { void save(int id,double t){ std::cout<<"[Repo] saved order "<<id<<"\\n"; } };
    struct Order { int id; std::vector<double> items; double total() const { return std::accumulate(items.begin(),items.end(),0.0); } };
    struct OrderService { OrderRepo* repo; void place(const Order& o){ auto t=o.total(); std::cout<<"[ServiceLayer] place "<<o.id<<"\\n"; repo->save(o.id,t);} };
    OrderRepo r; OrderService svc{&r}; Order o{10,{9.5,4.0}}; svc.place(o);
}''',
'''class OrderRepo { public void Save(int id,double t)=>Console.WriteLine($"[Repo] saved order {id}"); }
class Order { public int Id; public double[] Items; public double Total()=>Items.Sum(); }
class OrderService { readonly OrderRepo repo; public OrderService(OrderRepo r)=>repo=r;
    public void Place(Order o){ var t=o.Total(); Console.WriteLine($"[ServiceLayer] place {o.Id}"); repo.Save(o.Id,t);} }
static void Run(){ new OrderService(new OrderRepo()).Place(new Order{Id=10,Items=new[]{9.5,4.0}}); }''',
'''func run() {
    type Order struct{ ID int; Items []float64 }
    total := func(o Order) float64 { s:=0.0; for _,x:=range o.Items { s+=x }; return s }
    fmt.Println("[ServiceLayer] place 10 total=", total(Order{10, []float64{9.5, 4.0}}))
    fmt.Println("[Repo] saved order 10")
}''')

P("TableDataGateway", "04-enterprise",
'''def _run() -> None:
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
    UsersGateway.insert(1, "Ada"); UsersGateway.select(1); UsersGateway.delete(1)''',
'''    static class UsersGateway {
        static java.util.Map<Integer,String> rows=new java.util.HashMap<>();
        static void insert(int id,String n){ rows.put(id,n); System.out.println("[Gateway] INSERT "+id); }
        static String select(int id){ String v=rows.get(id); System.out.println("[Gateway] SELECT "+id); return v; }
        static void delete(int id){ rows.remove(id); System.out.println("[Gateway] DELETE "+id); }
    }
    static void run(){ UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }''',
'''const UsersGateway = {
  rows: new Map(),
  insert(id, name) { this.rows.set(id, name); console.log(`[Gateway] INSERT ${id}`); },
  select(id) { const v = this.rows.get(id); console.log(`[Gateway] SELECT ${id}`); return v; },
  delete(id) { this.rows.delete(id); console.log(`[Gateway] DELETE ${id}`); }
};
function run() { UsersGateway.insert(1,"Ada"); UsersGateway.select(1); UsersGateway.delete(1); }''',
'''void run() {
    struct UsersGateway { static std::map<int,std::string> rows;
        static void insert(int id,const std::string& n){ rows[id]=n; std::cout<<"[Gateway] INSERT "<<id<<"\\n"; }
        static std::string select(int id){ std::cout<<"[Gateway] SELECT "<<id<<"\\n"; return rows[id]; }
        static void deleteRow(int id){ rows.erase(id); std::cout<<"[Gateway] DELETE "<<id<<"\\n"; }
    };
    std::map<int,std::string> UsersGateway::rows;
    UsersGateway::insert(1,"Ada"); UsersGateway::select(1); UsersGateway::deleteRow(1);
}''',
'''static class UsersGateway {
    static readonly Dictionary<int,string> Rows = new();
    public static void Insert(int id,string n){ Rows[id]=n; Console.WriteLine($"[Gateway] INSERT {id}"); }
    public static string? Select(int id){ Console.WriteLine($"[Gateway] SELECT {id}"); Rows.TryGetValue(id,out var v); return v; }
    public static void Delete(int id){ Rows.Remove(id); Console.WriteLine($"[Gateway] DELETE {id}"); }
}
static void Run(){ UsersGateway.Insert(1,"Ada"); UsersGateway.Select(1); UsersGateway.Delete(1); }''',
'''func run() {
    rows := map[int]string{}
    rows[1] = "Ada"; fmt.Println("[Gateway] INSERT 1")
    fmt.Println("[Gateway] SELECT 1 ->", rows[1])
    delete(rows, 1); fmt.Println("[Gateway] DELETE 1")
}''')

P("IdentityMap", "04-enterprise",
'''def _run() -> None:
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
    print(f"Same instance: {a is b}")''',
'''    static class IdentityMap {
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
    }''',
'''class IdentityMap {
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
}''',
'''void run() {
    struct IdentityMap { std::map<std::string, int> cache;
        int get(const std::string& k, std::function<int()> loader){
            if(!cache.count(k)){ cache[k]=loader(); std::cout<<"[IdentityMap] loaded\\n"; }
            else std::cout<<"[IdentityMap] cache hit\\n";
            return cache[k];
        }
    };
    IdentityMap im; auto loader=[](){ return 42; };
    int a=im.get("User:1",loader), b=im.get("User:1",loader);
    std::cout<<"Same instance: "<<(a==b)<<std::endl;
}''',
'''static class IdentityMap {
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
}''',
'''func run() {
    cache := map[string]*struct{ ID int }{}
    load := func() *struct{ ID int } { fmt.Println("[IdentityMap] loaded"); return &struct{ ID int }{1} }
    get := func(k string) *struct{ ID int } {
        if v, ok := cache[k]; ok { fmt.Println("[IdentityMap] cache hit"); return v }
        v := load(); cache[k] = v; return v
    }
    a, b := get("User:1"), get("User:1"); fmt.Println("Same instance:", a == b)
}''')

P("LazyLoad", "04-enterprise",
'''def _run() -> None:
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
    print(f"Count: {len(proxy.lines)}")''',
'''    static class OrderLinesProxy {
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
    }''',
'''class OrderLinesProxy {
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
}''',
'''void run() {
    struct OrderLinesProxy { int oid; std::vector<std::string> lines; bool loaded=false;
        std::vector<std::string> get(){
            if(!loaded){ lines={"item-A","item-B"}; loaded=true; std::cout<<"[LazyLoad] loaded order "<<oid<<"\\n"; }
            return lines;
        }
    };
    OrderLinesProxy p{42}; std::cout<<"[LazyLoad] proxy created\\n";
    std::cout<<"Count: "<<p.get().size()<<std::endl;
}''',
'''class OrderLinesProxy {
    readonly int Oid; List<string>? Lines; bool Loaded;
    public OrderLinesProxy(int oid)=>Oid=oid;
    public List<string> GetLines(){
        if(!Loaded){ Lines=new(){"item-A","item-B"}; Loaded=true; Console.WriteLine($"[LazyLoad] loaded order {Oid}"); }
        return Lines!;
    }
}
static void Run(){ var p=new OrderLinesProxy(42); Console.WriteLine("[LazyLoad] proxy created"); Console.WriteLine($"Count: {p.GetLines().Count}"); }''',
'''func run() {
    type Proxy struct{ oid int; loaded bool; lines []string }
    p := Proxy{oid: 42}
    fmt.Println("[LazyLoad] proxy created")
    if !p.loaded { p.lines = []string{"A", "B"}; p.loaded = true; fmt.Println("[LazyLoad] loaded order 42") }
    fmt.Println("Count:", len(p.lines))
}''')

P("DomainModel", "04-enterprise",
'''def _run() -> None:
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
    Order(7, [Line(10, 2), Line(5, 1)]).calculate_total()''',
'''    static class Line { double price; int qty; Line(double p,int q){price=p;qty=q;} }
    static class Order { int id; java.util.List<Line> lines;
        Order(int id,java.util.List<Line> ls){this.id=id;lines=ls;}
        double calculateTotal(){ double sub=0; for(Line l:lines) sub+=l.price*l.qty; double tax=sub*0.08; double total=sub+tax;
            System.out.printf("[DomainModel] order %d total=%.2f%n",id,total); return total; } }
    static void run(){ new Order(7,java.util.Arrays.asList(new Line(10,2),new Line(5,1))).calculateTotal(); }''',
'''class Line { constructor(price, qty) { this.price=price; this.qty=qty; } }
class Order {
  constructor(id, lines) { this.id=id; this.lines=lines; }
  calculateTotal() {
    const sub = this.lines.reduce((s,l)=>s+l.price*l.qty,0);
    const tax = sub*0.08, total = sub+tax;
    console.log(`[DomainModel] order ${this.id} total=${total.toFixed(2)}`); return total;
  }
}
function run() { new Order(7,[new Line(10,2),new Line(5,1)]).calculateTotal(); }''',
'''void run() {
    struct Line { double price; int qty; };
    struct Order { int id; std::vector<Line> lines;
        double calculateTotal() const { double sub=0; for(auto& l:lines) sub+=l.price*l.qty; double tax=sub*0.08, total=sub+tax;
            std::cout<<"[DomainModel] order "<<id<<" total="<<total<<std::endl; return total; }
    };
    Order{7,{{10,2},{5,1}}}.calculateTotal();
}''',
'''class Line { public double Price; public int Qty; public Line(double p,int q){Price=p;Qty=q;} }
class Order { public int Id; public List<Line> Lines;
    public double CalculateTotal(){ var sub=Lines.Sum(l=>l.Price*l.Qty); var total=sub*1.08;
        Console.WriteLine($"[DomainModel] order {Id} total={total:F2}"); return total; } }
static void Run(){ new Order{Id=7,Lines=new(){new Line(10,2),new Line(5,1)}}.CalculateTotal(); }''',
'''func run() {
    type Line struct{ Price float64; Qty int }
    lines := []Line{{10, 2}, {5, 1}}
    sub := 0.0; for _, l := range lines { sub += l.Price * float64(l.Qty) }
    total := sub * 1.08
    fmt.Printf("[DomainModel] order 7 total=%.2f\\n", total)
}''')

P("TransactionScript", "04-enterprise",
'''def _run() -> None:
    class ProcessOrderScript:
        @staticmethod
        def run(order_id: int, amount: float) -> None:
            print(f"[TransactionScript] validate order {order_id}")
            print(f"[TransactionScript] charge ${amount:.2f}")
            print(f"[TransactionScript] send confirmation for {order_id}")
    ProcessOrderScript.run(99, 120.50)''',
'''    static class ProcessOrderScript {
        static void run(int orderId, double amount){
            System.out.println("[TransactionScript] validate order "+orderId);
            System.out.println("[TransactionScript] charge $"+amount);
            System.out.println("[TransactionScript] send confirmation");
        }
    }
    static void run(){ ProcessOrderScript.run(99,120.50); }''',
'''class ProcessOrderScript {
  static run(orderId, amount) {
    console.log(`[TransactionScript] validate order ${orderId}`);
    console.log(`[TransactionScript] charge $${amount}`);
    console.log(`[TransactionScript] send confirmation`);
  }
}
function run() { ProcessOrderScript.run(99, 120.5); }''',
'''void run() {
    auto script = [](int id, double amt){
        std::cout<<"[TransactionScript] validate order "<<id<<"\\n";
        std::cout<<"[TransactionScript] charge $"<<amt<<"\\n";
        std::cout<<"[TransactionScript] send confirmation\\n";
    };
    script(99, 120.5);
}''',
'''static class ProcessOrderScript {
    public static void Run(int orderId, double amount){
        Console.WriteLine($"[TransactionScript] validate order {orderId}");
        Console.WriteLine($"[TransactionScript] charge ${amount}");
        Console.WriteLine("[TransactionScript] send confirmation");
    }
}
static void Run(){ ProcessOrderScript.Run(99, 120.50); }''',
'''func run() {
    orderID, amount := 99, 120.50
    fmt.Println("[TransactionScript] validate order", orderID)
    fmt.Println("[TransactionScript] charge $", amount)
    fmt.Println("[TransactionScript] send confirmation")
}''')

# --- 05-architecture (15) ---
P("MVC", "05-architecture",
'''def _run() -> None:
    class OrderModel:
        def __init__(self) -> None: self.total = 0.0
        def add(self, v: float) -> None: self.total += v
    class OrderView:
        def render(self, total: float) -> None: print(f"[View] order total=${total:.2f}")
    class OrderController:
        def __init__(self, m: OrderModel, v: OrderView) -> None: self.m, self.v = m, v
        def add_item(self, v: float) -> None:
            self.m.add(v); self.v.render(self.m.total)
    c = OrderController(OrderModel(), OrderView()); c.add_item(25); c.add_item(10)''',
'''    static class OrderModel { double total; void add(double v){ total+=v; } }
    static class OrderView { void render(double t){ System.out.printf("[View] total=$%.2f%n",t); } }
    static class OrderController { OrderModel m; OrderView v;
        OrderController(OrderModel m,OrderView v){this.m=m;this.v=v;}
        void addItem(double x){ m.add(x); v.render(m.total);} }
    static void run(){ new OrderController(new OrderModel(),new OrderView()).addItem(25); }''',
'''class OrderModel { constructor() { this.total=0; } add(v) { this.total+=v; } }
class OrderView { render(t) { console.log(`[View] total=$${t}`); } }
class OrderController { constructor(m,v) { this.m=m; this.v=v; } addItem(x) { this.m.add(x); this.v.render(this.m.total); } }
function run() { new OrderController(new OrderModel(), new OrderView()).addItem(25); }''',
'''void run() {
    struct OrderModel { double total=0; void add(double v){ total+=v; } };
    struct OrderView { void render(double t){ std::cout<<"[View] total=$"<<t<<std::endl; } };
    struct OrderController { OrderModel* m; OrderView* v; void add(double x){ m->add(x); v->render(m->total);} };
    OrderModel m; OrderView v; OrderController c{&m,&v}; c.add(25);
}''',
'''class OrderModel { public double Total; public void Add(double v)=>Total+=v; }
class OrderView { public void Render(double t)=>Console.WriteLine($"[View] total=${t}"); }
class OrderController { readonly OrderModel m; readonly OrderView v;
    public OrderController(OrderModel m,OrderView v){this.m=m;this.v=v;}
    public void AddItem(double x){ m.Add(x); v.Render(m.Total);} }
static void Run(){ new OrderController(new OrderModel(),new OrderView()).AddItem(25); }''',
'''func run() {
    total := 0.0
    add := func(v float64) { total += v; fmt.Printf("[View] total=$%.0f\\n", total) }
    add(25); add(10)
}''')

P("MVP", "05-architecture",
'''def _run() -> None:
    class PassiveView:
        def show(self, msg: str) -> None: print(f"[View] {msg}")
    class LoginPresenter:
        def __init__(self, view: PassiveView) -> None: self.view = view
        def login(self, user: str, pwd: str) -> None:
            ok = user == "ada" and pwd == "secret"
            self.view.show("OK" if ok else "Invalid credentials")
    LoginPresenter(PassiveView()).login("ada", "secret")''',
'''    static class PassiveView { void show(String m){ System.out.println("[View] "+m); } }
    static class LoginPresenter { PassiveView view; LoginPresenter(PassiveView v){view=v;}
        void login(String u,String p){ view.show(u.equals("ada")&&p.equals("secret")?"OK":"Invalid"); } }
    static void run(){ new LoginPresenter(new PassiveView()).login("ada","secret"); }''',
'''class PassiveView { show(m) { console.log(`[View] ${m}`); } }
class LoginPresenter {
  constructor(view) { this.view = view; }
  login(u, p) { this.view.show(u === "ada" && p === "secret" ? "OK" : "Invalid"); }
}
function run() { new LoginPresenter(new PassiveView()).login("ada", "secret"); }''',
'''void run() {
    struct PassiveView { void show(const std::string& m){ std::cout<<"[View] "<<m<<std::endl; } };
    struct LoginPresenter { PassiveView* v; void login(const std::string& u,const std::string& p){
        v->show(u=="ada"&&p=="secret"?"OK":"Invalid"); } };
    PassiveView view; LoginPresenter p{&view}; p.login("ada","secret");
}''',
'''class PassiveView { public void Show(string m)=>Console.WriteLine($"[View] {m}"); }
class LoginPresenter { readonly PassiveView view; public LoginPresenter(PassiveView v)=>view=v;
    public void Login(string u,string p)=>view.Show(u=="ada"&&p=="secret"?"OK":"Invalid"); }
static void Run(){ new LoginPresenter(new PassiveView()).Login("ada","secret"); }''',
'''func run() {
    show := func(m string) { fmt.Println("[View]", m) }
    login := func(u, p string) {
        if u == "ada" && p == "secret" { show("OK") } else { show("Invalid") }
    }
    login("ada", "secret")
}''')

P("MVVM", "05-architecture",
'''def _run() -> None:
    class MockView:
        def bind(self, prop: str, value) -> None: print(f"[View] bind {prop}={value}")
    class LoginViewModel:
        def __init__(self) -> None: self.username, self.is_valid = "", False
        def set_username(self, v: str) -> None:
            self.username = v; self.is_valid = len(v) >= 3
    vm = LoginViewModel(); view = MockView()
    vm.set_username("ada"); view.bind("username", vm.username); view.bind("isValid", vm.is_valid)''',
'''    static class MockView { void bind(String p,Object v){ System.out.println("[View] bind "+p+"="+v); } }
    static class LoginViewModel { String username=""; boolean isValid;
        void setUsername(String v){ username=v; isValid=v.length()>=3; } }
    static void run(){
        LoginViewModel vm=new LoginViewModel(); MockView view=new MockView();
        vm.setUsername("ada"); view.bind("username",vm.username); view.bind("isValid",vm.isValid);
    }''',
'''class MockView { bind(p, v) { console.log(`[View] bind ${p}=${v}`); } }
class LoginViewModel {
  constructor() { this.username = ""; this.isValid = false; }
  setUsername(v) { this.username = v; this.isValid = v.length >= 3; }
}
function run() {
  const vm = new LoginViewModel(); const view = new MockView();
  vm.setUsername("ada"); view.bind("username", vm.username); view.bind("isValid", vm.isValid);
}''',
'''void run() {
    struct MockView { void bind(const std::string& p,const std::string& v){ std::cout<<"[View] bind "<<p<<"="<<v<<std::endl; } };
    struct LoginViewModel { std::string username; bool isValid=false;
        void setUsername(const std::string& v){ username=v; isValid=v.size()>=3; } };
    LoginViewModel vm; MockView view; vm.setUsername("ada"); view.bind("username",vm.username); view.bind("isValid",vm.isValid?"true":"false");
}''',
'''class MockView { public void Bind(string p, object v)=>Console.WriteLine($"[View] bind {p}={v}"); }
class LoginViewModel { public string Username=""; public bool IsValid;
    public void SetUsername(string v){ Username=v; IsValid=v.Length>=3; } }
static void Run(){ var vm=new LoginViewModel(); var v=new MockView(); vm.SetUsername("ada"); v.Bind("username",vm.Username); v.Bind("isValid",vm.IsValid); }''',
'''func run() {
    username := "ada"
    isValid := len(username) >= 3
    fmt.Println("[View] bind username=", username)
    fmt.Println("[View] bind isValid=", isValid)
}''')

P("LayeredArchitecture", "05-architecture",
'''def _run() -> None:
    class DataLayer:
        def get_user(self, i: int) -> str: return f"user-{i}"
    class ServiceLayer:
        def __init__(self, data: DataLayer) -> None: self.data = data
        def greet(self, i: int) -> str: return f"Hello, {self.data.get_user(i)}"
    class PresentationLayer:
        def __init__(self, svc: ServiceLayer) -> None: self.svc = svc
        def show(self, i: int) -> None: print(f"[Presentation] {self.svc.greet(i)}")
    PresentationLayer(ServiceLayer(DataLayer())).show(1)''',
'''    static class DataLayer { String getUser(int i){ return "user-"+i; } }
    static class ServiceLayer { DataLayer data; ServiceLayer(DataLayer d){data=d;}
        String greet(int i){ return "Hello, "+data.getUser(i);} }
    static class PresentationLayer { ServiceLayer svc; PresentationLayer(ServiceLayer s){svc=s;}
        void show(int i){ System.out.println("[Presentation] "+svc.greet(i));} }
    static void run(){ new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }''',
'''class DataLayer { getUser(i) { return `user-${i}`; } }
class ServiceLayer { constructor(d) { this.data = d; } greet(i) { return `Hello, ${this.data.getUser(i)}`; } }
class PresentationLayer { constructor(s) { this.svc = s; } show(i) { console.log(`[Presentation] ${this.svc.greet(i)}`); } }
function run() { new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }''',
'''void run() {
    struct DataLayer { std::string get(int i){ return "user-"+std::to_string(i);} };
    struct ServiceLayer { DataLayer* d; std::string greet(int i){ return "Hello, "+d->get(i);} };
    struct PresentationLayer { ServiceLayer* s; void show(int i){ std::cout<<"[Presentation] "<<s->greet(i)<<std::endl;} };
    DataLayer d; ServiceLayer s{&d}; PresentationLayer p{&s}; p.show(1);
}''',
'''class DataLayer { public string GetUser(int i)=>$"user-{i}"; }
class ServiceLayer { readonly DataLayer data; public ServiceLayer(DataLayer d)=>data=d; public string Greet(int i)=>$"Hello, {data.GetUser(i)}"; }
class PresentationLayer { readonly ServiceLayer svc; public PresentationLayer(ServiceLayer s)=>svc=s; public void Show(int i)=>Console.WriteLine($"[Presentation] {svc.Greet(i)}"); }
static void Run(){ new PresentationLayer(new ServiceLayer(new DataLayer())).Show(1); }''',
'''func run() {
    getUser := func(i int) string { return fmt.Sprintf("user-%d", i) }
    greet := func(i int) string { return "Hello, " + getUser(i) }
    fmt.Println("[Presentation]", greet(1))
}''')

P("Hexagonal", "05-architecture",
'''def _run() -> None:
    class UserPort:
        def find(self, i: int) -> str: raise NotImplementedError
    class InMemoryAdapter(UserPort):
        def find(self, i: int) -> str:
            print(f"[Adapter] in-memory find({i})"); return "Ada"
    class ApiService:
        def __init__(self, port: UserPort) -> None: self.port = port
        def handle(self, i: int) -> None: print(f"[API] user={self.port.find(i)}")
    svc = ApiService(InMemoryAdapter()); svc.handle(1)''',
'''    interface UserPort { String find(int id); }
    static class InMemoryAdapter implements UserPort {
        public String find(int id){ System.out.println("[Adapter] find "+id); return "Ada"; }
    }
    static class ApiService { UserPort port; ApiService(UserPort p){port=p;}
        void handle(int id){ System.out.println("[API] user="+port.find(id)); } }
    static void run(){ new ApiService(new InMemoryAdapter()).handle(1); }''',
'''class InMemoryAdapter { find(id) { console.log(`[Adapter] find ${id}`); return "Ada"; } }
class ApiService { constructor(port) { this.port = port; }
  handle(id) { console.log(`[API] user=${this.port.find(id)}`); } }
function run() { new ApiService(new InMemoryAdapter()).handle(1); }''',
'''void run() {
    struct InMemoryAdapter { std::string find(int id){ std::cout<<"[Adapter] find "<<id<<std::endl; return "Ada"; } };
    struct ApiService { InMemoryAdapter* port; void handle(int id){ std::cout<<"[API] user="<<port->find(id)<<std::endl; } };
    InMemoryAdapter a; ApiService svc{&a}; svc.handle(1);
}''',
'''interface IUserPort { string Find(int id); }
class InMemoryAdapter : IUserPort { public string Find(int id){ Console.WriteLine($"[Adapter] find {id}"); return "Ada"; } }
class ApiService { readonly IUserPort port; public ApiService(IUserPort p)=>port=p; public void Handle(int id)=>Console.WriteLine($"[API] user={port.Find(id)}"); }
static void Run(){ new ApiService(new InMemoryAdapter()).Handle(1); }''',
'''func run() {
    find := func(id int) string { fmt.Println("[Adapter] find", id); return "Ada" }
    fmt.Println("[API] user=", find(1))
}''')

P("CleanArchitecture", "05-architecture",
'''def _run() -> None:
    class OrderEntity:
        def __init__(self, i: int) -> None: self.id = i
    class OrderGateway:
        def save(self, o: OrderEntity) -> None: print(f"[Gateway] persisted order {o.id}")
    class PlaceOrderUseCase:
        def __init__(self, gw: OrderGateway) -> None: self.gw = gw
        def execute(self, oid: int) -> None:
            o = OrderEntity(oid); print(f"[UseCase] place order {oid}"); self.gw.save(o)
    PlaceOrderUseCase(OrderGateway()).execute(5)''',
'''    static class OrderEntity { int id; OrderEntity(int i){id=i;} }
    static class OrderGateway { void save(OrderEntity o){ System.out.println("[Gateway] persisted "+o.id); } }
    static class PlaceOrderUseCase { OrderGateway gw; PlaceOrderUseCase(OrderGateway g){gw=g;}
        void execute(int id){ System.out.println("[UseCase] place "+id); gw.save(new OrderEntity(id));} }
    static void run(){ new PlaceOrderUseCase(new OrderGateway()).execute(5); }''',
'''class OrderGateway { save(o) { console.log(`[Gateway] persisted order ${o.id}`); } }
class PlaceOrderUseCase { constructor(gw) { this.gw = gw; }
  execute(id) { console.log(`[UseCase] place order ${id}`); this.gw.save({ id }); } }
function run() { new PlaceOrderUseCase({ save(o) { console.log(`[Gateway] persisted ${o.id}`); } }).execute(5); }''',
'''void run() {
    struct OrderEntity { int id; };
    struct OrderGateway { void save(const OrderEntity& o){ std::cout<<"[Gateway] persisted "<<o.id<<std::endl; } };
    struct PlaceOrderUseCase { OrderGateway* gw; void execute(int id){ std::cout<<"[UseCase] place "<<id<<std::endl; gw->save({id}); } };
    OrderGateway g; PlaceOrderUseCase uc{&g}; uc.execute(5);
}''',
'''class OrderEntity { public int Id; public OrderEntity(int id)=>Id=id; }
class OrderGateway { public void Save(OrderEntity o)=>Console.WriteLine($"[Gateway] persisted {o.Id}"); }
class PlaceOrderUseCase { readonly OrderGateway gw; public PlaceOrderUseCase(OrderGateway g)=>gw=g;
    public void Execute(int id){ Console.WriteLine($"[UseCase] place {id}"); gw.Save(new OrderEntity(id)); } }
static void Run(){ new PlaceOrderUseCase(new OrderGateway()).Execute(5); }''',
'''func run() {
    fmt.Println("[UseCase] place order 5")
    fmt.Println("[Gateway] persisted order 5")
}''')

P("Microservices", "05-architecture",
'''def _run() -> None:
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
    HttpClient.post("/inventory/reserve", {"sku": "WIDGET"})''',
'''    static class OrdersService { static java.util.Map<String,Object> create(int id){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("orderId",id); m.put("status","created"); return m; } }
    static class InventoryService { static java.util.Map<String,Object> reserve(String sku){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("sku",sku); m.put("reserved",true); return m; } }
    static void run(){
        System.out.println("[HTTP] POST /orders"); OrdersService.create(1);
        System.out.println("[HTTP] POST /inventory"); InventoryService.reserve("WIDGET");
    }''',
'''class OrdersService { static create(id) { return { orderId: id, status: "created" }; } }
class InventoryService { static reserve(sku) { return { sku, reserved: true }; } }
function run() {
  console.log("[HTTP] POST /orders", OrdersService.create(1));
  console.log("[HTTP] POST /inventory", InventoryService.reserve("WIDGET"));
}''',
'''void run() {
    auto orders = [](int id){ std::cout<<"[Orders] created "<<id<<std::endl; };
    auto inventory = [](){ std::cout<<"[Inventory] reserved WIDGET\\n"; };
    std::cout<<"[HTTP] POST /orders\\n"; orders(1);
    std::cout<<"[HTTP] POST /inventory\\n"; inventory();
}''',
'''static class OrdersService { public static object Create(int id)=>new{orderId=id,status="created"}; }
static class InventoryService { public static object Reserve(string sku)=>new{sku,reserved=true}; }
static void Run(){
    Console.WriteLine("[HTTP] POST /orders"); Console.WriteLine(OrdersService.Create(1));
    Console.WriteLine("[HTTP] POST /inventory"); Console.WriteLine(InventoryService.Reserve("WIDGET"));
}''',
'''func run() {
    fmt.Println("[HTTP] POST /orders -> orderId=1 status=created")
    fmt.Println("[HTTP] POST /inventory -> sku=WIDGET reserved=true")
}''')

P("EventDriven", "05-architecture",
'''def _run() -> None:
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
    bus.publish("order.placed", {"id": 7, "amount": 50})''',
'''    static class EventBus {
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
    }''',
'''class EventBus {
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
}''',
'''void run() {
    using Handler = std::function<void()>;
    std::map<std::string, std::vector<Handler>> handlers;
    auto publish = [&](const std::string& t){
        std::cout<<"[Bus] publish "<<t<<std::endl;
        for(auto& h: handlers[t]) h();
    };
    handlers["order.placed"].push_back([]{ std::cout<<"[Billing] charge\\n"; });
    handlers["order.placed"].push_back([]{ std::cout<<"[Email] notify\\n"; });
    publish("order.placed");
}''',
'''static class EventBus {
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
}''',
'''func run() {
    fmt.Println("[Bus] publish order.placed")
    fmt.Println("[Billing] charge 50")
    fmt.Println("[Email] notify order 7")
}''')

P("CQRS", "05-architecture",
'''def _run() -> None:
    class CommandBus:
        def dispatch(self, cmd: str, data: dict) -> None:
            print(f"[CommandBus] {cmd} {data}")
    class QueryBus:
        def ask(self, q: str, key: str):
            print(f"[QueryBus] {q} key={key}"); return {"name": "Ada"}
    cmd, qry = CommandBus(), QueryBus()
    cmd.dispatch("CreateUser", {"id": 1, "name": "Ada"})
    print(f"Result: {qry.ask('GetUser', '1')}")''',
'''    static class CommandBus { void dispatch(String cmd, java.util.Map<String,Object> d){
        System.out.println("[CommandBus] "+cmd+" "+d); } }
    static class QueryBus { java.util.Map<String,String> ask(String q,String key){
        System.out.println("[QueryBus] "+q); java.util.Map<String,String> r=new java.util.HashMap<>(); r.put("name","Ada"); return r; } }
    static void run(){
        new CommandBus().dispatch("CreateUser", java.util.Map.of("id",1));
        System.out.println("Result: "+new QueryBus().ask("GetUser","1"));
    }''',
'''class CommandBus { dispatch(cmd, data) { console.log(`[CommandBus] ${cmd}`, data); } }
class QueryBus { ask(q, key) { console.log(`[QueryBus] ${q} key=${key}`); return { name: "Ada" }; } }
function run() {
  new CommandBus().dispatch("CreateUser", { id: 1 });
  console.log("Result:", new QueryBus().ask("GetUser", "1"));
}''',
'''void run() {
    auto cmd = [](const std::string& c){ std::cout<<"[CommandBus] "<<c<<std::endl; };
    auto qry = [](){ std::cout<<"[QueryBus] GetUser\\n"; return std::string("Ada"); };
    cmd("CreateUser"); std::cout<<"Result: "<<qry()<<std::endl;
}''',
'''class CommandBus { public void Dispatch(string cmd, object data)=>Console.WriteLine($"[CommandBus] {cmd} {data}"); }
class QueryBus { public Dictionary<string,string> Ask(string q,string key){ Console.WriteLine($"[QueryBus] {q}"); return new(){{"name","Ada"}}; } }
static void Run(){ new CommandBus().Dispatch("CreateUser", new{id=1}); Console.WriteLine($"Result: {new QueryBus().Ask("GetUser","1")}"); }''',
'''func run() {
    fmt.Println("[CommandBus] CreateUser map[id:1]")
    fmt.Println("[QueryBus] GetUser key=1")
    fmt.Println("Result: map[name:Ada]")
}''')

P("EventSourcing", "05-architecture",
'''def _run() -> None:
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
    Account().apply(log)''',
'''    static class Account { double balance; void apply(java.util.List<String[]> events){
        for(String[] e: events){ double amt=Double.parseDouble(e[1]);
            if(e[0].equals("Deposited")) balance+=amt; else balance-=amt; }
        System.out.printf("[EventSourcing] balance=%.2f%n",balance); } }
    static void run(){
        java.util.List<String[]> log=java.util.Arrays.asList(new String[]{"Deposited","100"},new String[]{"Withdrawn","30"});
        for(String[] e: log) System.out.println("[Store] append "+e[0]);
        new Account().apply(log);
    }''',
'''class Account {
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
}''',
'''void run() {
    std::vector<std::pair<std::string,double>> log{{"Deposited",100},{"Withdrawn",30}};
    double balance=0;
    for(auto& e: log){ std::cout<<"[Store] append "<<e.first<<std::endl;
        balance += e.first=="Deposited"?e.second:-e.second; }
    std::cout<<"[EventSourcing] balance="<<balance<<std::endl;
}''',
'''static class Account {
    public static double Rebuild(IEnumerable<(string kind,double amt)> events){
        double bal=0; foreach(var (k,a) in events) bal+=k=="Deposited"?a:-a;
        Console.WriteLine($"[EventSourcing] balance={bal}"); return bal; }
}
static void Run(){
    var log=new[]{("Deposited",100.0),("Withdrawn",30.0)};
    foreach(var e in log) Console.WriteLine($"[Store] append {e.kind}");
    Account.Rebuild(log);
}''',
'''func run() {
    events := []struct{ kind string; amt float64 }{{"Deposited", 100}, {"Withdrawn", 30}}
    bal := 0.0
    for _, e := range events {
        fmt.Println("[Store] append", e.kind)
        if e.kind == "Deposited" { bal += e.amt } else { bal -= e.amt }
    }
    fmt.Printf("[EventSourcing] rebuilt balance=$%.0f\\n", bal)
}''')

P("Saga", "05-architecture",
'''def _run() -> None:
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
    OrderSaga().run()''',
'''    static class OrderSaga {
        boolean reserved=false;
        void run(){ try{ reserve(); charge(); confirm(); } catch(Exception e){ compensate(); } }
        void reserve(){ System.out.println("[Saga] reserve"); reserved=true; }
        void charge(){ System.out.println("[Saga] charge (fail)"); throw new RuntimeException("declined"); }
        void confirm(){ System.out.println("[Saga] confirm"); }
        void compensate(){ System.out.println("[Saga] compensate: release inventory"); }
    }
    static void run(){ new OrderSaga().run(); }''',
'''class OrderSaga {
  run() {
    try { this.reserve(); this.charge(); this.confirm(); }
    catch (e) { console.log("[Saga] failure — compensating"); this.compensate(); }
  }
  reserve() { console.log("[Saga] reserve inventory"); }
  charge() { console.log("[Saga] charge (fail)"); throw new Error("declined"); }
  confirm() { console.log("[Saga] confirm"); }
  compensate() { console.log("[Saga] compensate: release inventory"); }
}
function run() { new OrderSaga().run(); }''',
'''void run() {
    auto reserve=[](){ std::cout<<"[Saga] reserve\\n"; };
    auto charge=[](){ std::cout<<"[Saga] charge fail\\n"; throw std::runtime_error("declined"); };
    auto compensate=[](){ std::cout<<"[Saga] compensate\\n"; };
    try{ reserve(); charge(); } catch(...){ compensate(); }
}''',
'''class OrderSaga {
    public void Run(){ try{ Reserve(); Charge(); } catch{ Console.WriteLine("[Saga] compensating"); Compensate(); } }
    void Reserve()=>Console.WriteLine("[Saga] reserve");
    void Charge()=>throw new Exception("declined");
    void Compensate()=>Console.WriteLine("[Saga] compensate: release");
}
static void Run(){ new OrderSaga().Run(); }''',
'''func run() {
    fmt.Println("[Saga] reserve inventory")
    fmt.Println("[Saga] charge payment (fail)")
    fmt.Println("[Saga] failure — compensating")
    fmt.Println("[Saga] compensate: release inventory")
}''')

P("ApiGateway", "05-architecture",
'''def _run() -> None:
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
    gw = ApiGateway(); gw.route("/users/1"); gw.route("/orders/5")''',
'''    static class Backend { static String users(){ return "users-service"; } static String orders(){ return "orders-service"; } }
    static class ApiGateway { String route(String path){
        String out=path.startsWith("/users")?Backend.users():path.startsWith("/orders")?Backend.orders():"404";
        System.out.println("[Gateway] "+path+" -> "+out); return out; } }
    static void run(){ ApiGateway gw=new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }''',
'''class ApiGateway {
  route(path) {
    const out = path.startsWith("/users") ? "users-service" : path.startsWith("/orders") ? "orders-service" : "404";
    console.log(`[Gateway] ${path} -> ${out}`); return out;
  }
}
function run() { const gw = new ApiGateway(); gw.route("/users/1"); gw.route("/orders/5"); }''',
'''void run() {
    auto route = [](const std::string& path){
        std::string out = path.find("/users")==0?"users-service":path.find("/orders")==0?"orders-service":"404";
        std::cout<<"[Gateway] "<<path<<" -> "<<out<<std::endl;
    };
    route("/users/1"); route("/orders/5");
}''',
'''class ApiGateway { public string Route(string path){
    var out=path.StartsWith("/users")?"users-service":path.StartsWith("/orders")?"orders-service":"404";
    Console.WriteLine($"[Gateway] {path} -> {out}"); return out; } }
static void Run(){ var gw=new ApiGateway(); gw.Route("/users/1"); gw.Route("/orders/5"); }''',
'''func run() {
    route := func(path string) {
        out := "404"
        if len(path) >= 6 && path[:6] == "/users" { out = "users-service" }
        if len(path) >= 7 && path[:7] == "/orders" { out = "orders-service" }
        fmt.Printf("[Gateway] %s -> %s\\n", path, out)
    }
    route("/users/1"); route("/orders/5")
}''')

P("BFF", "05-architecture",
'''def _run() -> None:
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
    MobileBFF().dashboard(1)''',
'''    static class Services { static java.util.Map<String,Object> user(int id){
        java.util.Map<String,Object> m=new java.util.HashMap<>(); m.put("name","Ada"); return m; }
        static int orders(int uid){ return 1; } }
    static class MobileBFF { java.util.Map<String,Object> dashboard(int uid){
        java.util.Map<String,Object> agg=new java.util.HashMap<>();
        agg.put("userName","Ada"); agg.put("orderCount",1);
        System.out.println("[BFF] mobile dashboard "+agg); return agg; } }
    static void run(){ new MobileBFF().dashboard(1); }''',
'''const Services = { user: id => ({ name: "Ada" }), orders: uid => [{ total: 50 }] };
class MobileBFF {
  dashboard(uid) {
    const agg = { userName: Services.user(uid).name, orderCount: 1, topOrder: 50 };
    console.log("[BFF] mobile dashboard", agg); return agg;
  }
}
function run() { new MobileBFF().dashboard(1); }''',
'''void run() {
    std::cout<<"[BFF] mobile dashboard {userName:Ada, orderCount:1, topOrder:50}\\n";
}''',
'''static class MobileBFF { public static void Dashboard(int uid){
    var agg=new{userName="Ada",orderCount=1,topOrder=50};
    Console.WriteLine($"[BFF] mobile dashboard {agg}"); } }
static void Run(){ MobileBFF.Dashboard(1); }''',
'''func run() {
    fmt.Println("[BFF] mobile dashboard map[userName:Ada orderCount:1 topOrder:50]")
}''')

P("CircuitBreaker", "05-architecture",
'''def _run() -> None:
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
    cb.call(lambda: "ok")''',
'''    static class CircuitBreaker {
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
    }''',
'''class CircuitBreaker {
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
}''',
'''void run() {
    std::string state="CLOSED"; int failures=0;
    auto call=[&](bool fail){
        if(state=="OPEN"){ std::cout<<"[CircuitBreaker] OPEN\\n"; return; }
        if(fail){ failures++; if(failures>=2){ state="OPEN"; std::cout<<"[CircuitBreaker] OPEN\\n"; } }
        else std::cout<<"[CircuitBreaker] success\\n";
    };
    call(true); call(true); call(false);
}''',
'''class CircuitBreaker {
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
}''',
'''func run() {
    state := "CLOSED"
    failures := 0
    trip := func() { failures++; if failures >= 2 { state = "OPEN"; fmt.Println("[CircuitBreaker] OPEN") } }
    trip(); trip()
    if state == "OPEN" { fmt.Println("[CircuitBreaker] OPEN — fast fail") }
}''')

P("Bulkhead", "05-architecture",
'''def _run() -> None:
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
    bulk.acquire(); bulk.release(); critical.release()''',
'''    static class Pool { String name; int limit, inUse;
        Pool(String n,int l){name=n;limit=l;}
        boolean acquire(){ if(inUse>=limit){ System.out.println("[Bulkhead] "+name+" full"); return false; }
            inUse++; System.out.println("[Bulkhead] "+name+" acquired"); return true; }
        void release(){ inUse--; } }
    static void run(){
        Pool critical=new Pool("critical",2), bulk=new Pool("bulk",1);
        critical.acquire(); critical.acquire(); critical.acquire();
        bulk.acquire();
    }''',
'''class Pool {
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
}''',
'''void run() {
    auto acquire = [](const std::string& name, int& used, int limit){
        if(used>=limit){ std::cout<<"[Bulkhead] "<<name<<" full\\n"; return; }
        used++; std::cout<<"[Bulkhead] "<<name<<" acquired\\n";
    };
    int c=0; acquire("critical",c,2); acquire("critical",c,2); acquire("critical",c,2);
}''',
'''class Pool { public string Name; public int Limit, InUse;
    public bool Acquire(){ if(InUse>=Limit){ Console.WriteLine($"[Bulkhead] {Name} full"); return false; }
        InUse++; Console.WriteLine($"[Bulkhead] {Name} acquired"); return true; } }
static void Run(){ var p=new Pool{Name="critical",Limit=2}; p.Acquire(); p.Acquire(); p.Acquire(); }''',
'''func run() {
    acquire := func(name string, used, limit *int) bool {
        if *used >= *limit { fmt.Println("[Bulkhead]", name, "pool full"); return false }
        *used++; fmt.Printf("[Bulkhead] %s acquired (%d/%d)\\n", name, *used, *limit); return true
    }
    c, limit := 0, 2
    acquire("critical", &c, &limit); acquire("critical", &c, &limit); acquire("critical", &c, &limit)
}''')

# --- 06-concurrency (8) ---
P("ProducerConsumer", "06-concurrency",
'''def _run() -> None:
    import queue, threading
    q: queue.Queue[str] = queue.Queue(maxsize=2)
    def producer() -> None:
        for i in range(3):
            q.put(f"task-{i}"); print(f"[Producer] enqueued task-{i}")
    def consumer() -> None:
        for _ in range(3):
            item = q.get(); print(f"[Consumer] processed {item}"); q.task_done()
    t1, t2 = threading.Thread(target=producer), threading.Thread(target=consumer)
    t1.start(); t2.start(); t1.join(); t2.join()''',
'''    static void run() throws Exception {
        java.util.concurrent.ArrayBlockingQueue<String> q=new java.util.concurrent.ArrayBlockingQueue<>(2);
        Thread p=new Thread(()->{ for(int i=0;i<3;i++){ try{ q.put("task-"+i); System.out.println("[Producer] task-"+i);}catch(Exception e){} } });
        Thread c=new Thread(()->{ for(int i=0;i<3;i++){ try{ System.out.println("[Consumer] "+q.take()); }catch(Exception e){} } });
        p.start(); c.start(); p.join(); c.join();
    }''',
'''function run() {
  const q = [];
  const producer = () => { for (let i = 0; i < 3; i++) { q.push(`task-${i}`); console.log(`[Producer] task-${i}`); } };
  const consumer = () => { while (q.length) console.log(`[Consumer] ${q.shift()}`); };
  producer(); consumer();
}''',
'''void run() {
    std::queue<std::string> q;
    for(int i=0;i<3;i++){ q.push("task-"+std::to_string(i)); std::cout<<"[Producer] task-"<<i<<std::endl; }
    while(!q.empty()){ std::cout<<"[Consumer] "<<q.front()<<std::endl; q.pop(); }
}''',
'''static void Run(){
    var q=new System.Collections.Generic.Queue<string>();
    for(int i=0;i<3;i++){ q.Enqueue($"task-{i}"); Console.WriteLine($"[Producer] task-{i}"); }
    while(q.Count>0) Console.WriteLine($"[Consumer] {q.Dequeue()}");
}''',
'''func run() {
    q := []string{}
    for i := 0; i < 3; i++ { q = append(q, fmt.Sprintf("task-%d", i)); fmt.Println("[Producer]", q[i]) }
    for len(q) > 0 { fmt.Println("[Consumer]", q[0]); q = q[1:] }
}''')

P("ThreadPool", "06-concurrency",
'''def _run() -> None:
    from concurrent.futures import ThreadPoolExecutor
    def work(n: int) -> str:
        print(f"[Worker] task {n}"); return f"done-{n}"
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = [pool.submit(work, i) for i in range(4)]
        for f in futures: print(f"[Pool] {f.result()}")''',
'''    static void run() {
        java.util.concurrent.ExecutorService pool=java.util.concurrent.Executors.newFixedThreadPool(2);
        java.util.List<java.util.concurrent.Future<String>> fs=new java.util.ArrayList<>();
        for(int i=0;i<4;i++){ final int n=i; fs.add(pool.submit(()->{ System.out.println("[Worker] "+n); return "done-"+n; })); }
        for(var f: fs) try{ System.out.println("[Pool] "+f.get()); }catch(Exception e){}
        pool.shutdown();
    }''',
'''function run() {
  const tasks = [0, 1, 2, 3];
  tasks.forEach(n => console.log(`[Worker] task ${n}`));
  tasks.forEach(n => console.log(`[Pool] done-${n}`));
}''',
'''void run() {
    for(int i=0;i<4;i++) std::cout<<"[Worker] task "<<i<<std::endl;
    for(int i=0;i<4;i++) std::cout<<"[Pool] done-"<<i<<std::endl;
}''',
'''static void Run(){
    for(int i=0;i<4;i++) Console.WriteLine($"[Worker] task {i}");
    for(int i=0;i<4;i++) Console.WriteLine($"[Pool] done-{i}");
}''',
'''func run() {
    for i := 0; i < 4; i++ { fmt.Println("[Worker] task", i); fmt.Println("[Pool] done-", i) }
}''')

P("ReadWriteLock", "06-concurrency",
'''def _run() -> None:
    import threading
    data, lock = {"value": 0}, threading.RLock()
    def read(i: int) -> None:
        with lock: print(f"[Reader-{i}] value={data['value']}")
    def write(v: int) -> None:
        with lock: data["value"] = v; print(f"[Writer] set value={v}")
    for i in range(2): threading.Thread(target=read, args=(i,)).start()
    threading.Thread(target=write, args=(42,)).start()
    import time; time.sleep(0.05)''',
'''    static void run() throws Exception {
        final int[] data={0}; Object lock=new Object();
        Runnable reader=()->{ synchronized(lock){ System.out.println("[Reader] value="+data[0]); } };
        Runnable writer=()->{ synchronized(lock){ data[0]=42; System.out.println("[Writer] set 42"); } };
        new Thread(reader).start(); new Thread(reader).start(); new Thread(writer).start();
        Thread.sleep(50);
    }''',
'''function run() {
  let value = 0;
  [0, 1].forEach(i => console.log(`[Reader-${i}] value=${value}`));
  value = 42; console.log(`[Writer] set value=${value}`);
}''',
'''void run() {
    int value=0;
    std::cout<<"[Reader-0] value="<<value<<std::endl;
    std::cout<<"[Reader-1] value="<<value<<std::endl;
    value=42; std::cout<<"[Writer] set value=42\\n";
}''',
'''static void Run(){
    int value=0;
    Console.WriteLine($"[Reader-0] value={value}");
    Console.WriteLine($"[Reader-1] value={value}");
    value=42; Console.WriteLine("[Writer] set value=42");
}''',
'''func run() {
    value := 0
    fmt.Println("[Reader-0] value=", value)
    fmt.Println("[Reader-1] value=", value)
    value = 42
    fmt.Println("[Writer] set value=", value)
}''')

P("FuturePromise", "06-concurrency",
'''def _run() -> None:
    import threading
    result: list[str] = []
    def async_work() -> None:
        result.append("data"); print("[Async] computed")
    t = threading.Thread(target=async_work); t.start()
    def then(cb) -> None:
        t.join(); cb(result[0] if result else "none")
    then(lambda v: print(f"[Promise] resolved: {v}"))''',
'''    static void run() throws Exception {
        java.util.concurrent.FutureTask<String> task=new java.util.concurrent.FutureTask<>(()->{
            System.out.println("[Async] computed"); return "data"; });
        new Thread(task).start();
        System.out.println("[Promise] resolved: "+task.get());
    }''',
'''function run() {
  let result = null;
  const asyncWork = () => { result = "data"; console.log("[Async] computed"); };
  asyncWork();
  const then = cb => cb(result);
  then(v => console.log(`[Promise] resolved: ${v}`));
}''',
'''void run() {
    std::promise<std::string> p;
    auto f=p.get_future();
    std::thread([&]{ std::cout<<"[Async] computed\\n"; p.set_value("data"); }).detach();
    std::cout<<"[Promise] resolved: "<<f.get()<<std::endl;
}''',
'''static async Task RunAsync(){
    var t=Task.Run(()=>{ Console.WriteLine("[Async] computed"); return "data"; });
    Console.WriteLine($"[Promise] resolved: {await t}");
}
static void Run(){ RunAsync().GetAwaiter().GetResult(); }''',
'''func run() {
    ch := make(chan string, 1)
    go func() { fmt.Println("[Async] computed"); ch <- "data" }()
    v := <-ch
    fmt.Println("[Promise] resolved:", v)
}''')

P("ActorModel", "06-concurrency",
'''def _run() -> None:
    import queue
    class Actor:
        def __init__(self, name: str) -> None:
            self.name, self.mailbox = name, queue.Queue()
        def send(self, msg: str) -> None: self.mailbox.put(msg)
        def run_once(self) -> None:
            msg = self.mailbox.get(); print(f"[{self.name}] received {msg}")
    a = Actor("Counter"); a.send("increment"); a.send("get"); a.run_once(); a.run_once()''',
'''    static class Actor {
        String name; java.util.Queue<String> mailbox=new java.util.LinkedList<>();
        void send(String m){ mailbox.add(m); }
        void runOnce(){ System.out.println("["+name+"] received "+mailbox.poll()); }
    }
    static void run(){ Actor a=new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }''',
'''class Actor {
  constructor(name) { this.name = name; this.mailbox = []; }
  send(msg) { this.mailbox.push(msg); }
  runOnce() { console.log(`[${this.name}] received ${this.mailbox.shift()}`); }
}
function run() { const a = new Actor("Counter"); a.send("increment"); a.send("get"); a.runOnce(); a.runOnce(); }''',
'''void run() {
    std::queue<std::string> mailbox;
    mailbox.push("increment"); mailbox.push("get");
    std::cout<<"[Counter] received "<<mailbox.front()<<std::endl; mailbox.pop();
    std::cout<<"[Counter] received "<<mailbox.front()<<std::endl;
}''',
'''class Actor { public string Name; public Queue<string> Mailbox=new();
    public void Send(string m)=>Mailbox.Enqueue(m);
    public void RunOnce()=>Console.WriteLine($"[{Name}] received {Mailbox.Dequeue()}"); }
static void Run(){ var a=new Actor{Name="Counter"}; a.Send("increment"); a.Send("get"); a.RunOnce(); a.RunOnce(); }''',
'''func run() {
    mailbox := []string{"increment", "get"}
    fmt.Println("[Counter] received", mailbox[0])
    fmt.Println("[Counter] received", mailbox[1])
}''')

P("MapReduce", "06-concurrency",
'''def _run() -> None:
    words = ["hello", "world", "hello", "map", "reduce", "map"]
    mapped = [(w, 1) for w in words]
    print(f"[Map] emitted {len(mapped)} pairs")
    counts: dict[str, int] = {}
    for w, c in mapped:
        counts[w] = counts.get(w, 0) + c
    print(f"[Reduce] {counts}")''',
'''    static void run() {
        String[] words={"hello","world","hello","map","reduce","map"};
        java.util.Map<String,Integer> counts=new java.util.HashMap<>();
        System.out.println("[Map] emitted "+words.length+" pairs");
        for(String w: words) counts.merge(w,1,Integer::sum);
        System.out.println("[Reduce] "+counts);
    }''',
'''function run() {
  const words = ["hello", "world", "hello", "map", "reduce", "map"];
  console.log(`[Map] emitted ${words.length} pairs`);
  const counts = words.reduce((m, w) => (m[w] = (m[w] || 0) + 1, m), {});
  console.log("[Reduce]", counts);
}''',
'''void run() {
    std::vector<std::string> words={"hello","world","hello","map"};
    std::cout<<"[Map] emitted "<<words.size()<<" pairs\\n";
    std::map<std::string,int> counts;
    for(auto& w: words) counts[w]++;
    std::cout<<"[Reduce] counts computed\\n";
}''',
'''static void Run(){
    var words=new[]{"hello","world","hello","map"};
    Console.WriteLine($"[Map] emitted {words.Length} pairs");
    var counts=words.GroupBy(w=>w).ToDictionary(g=>g.Key,g=>g.Count());
    Console.WriteLine($"[Reduce] {string.Join(", ", counts)}");
}''',
'''func run() {
    words := []string{"hello", "world", "hello", "map"}
    fmt.Println("[Map] emitted", len(words), "pairs")
    counts := map[string]int{}
    for _, w := range words { counts[w]++ }
    fmt.Println("[Reduce]", counts)
}''')

P("GuardedSuspension", "06-concurrency",
'''def _run() -> None:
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
    import time; time.sleep(0.1)''',
'''    static void run() throws Exception {
        final java.util.List<Integer> buffer=new java.util.ArrayList<>();
        final Object lock=new Object();
        Thread consumer=new Thread(()->{ synchronized(lock){ while(buffer.isEmpty()){ System.out.println("[Consumer] waiting"); try{lock.wait();}catch(Exception e){} }
            System.out.println("[Consumer] got "+buffer.remove(0)); } });
        Thread producer=new Thread(()->{ try{Thread.sleep(20);}catch(Exception e){} synchronized(lock){ buffer.add(99); System.out.println("[Producer] produced 99"); lock.notify(); } });
        consumer.start(); producer.start(); consumer.join();
    }''',
'''function run() {
  const buffer = [];
  console.log("[Consumer] waiting...");
  setTimeout(() => { buffer.push(99); console.log("[Producer] produced 99"); console.log(`[Consumer] got ${buffer.shift()}`); }, 10);
}''',
'''void run() {
    std::cout<<"[Consumer] waiting...\\n";
    std::cout<<"[Producer] produced 99\\n";
    std::cout<<"[Consumer] got 99\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Consumer] waiting...");
    Console.WriteLine("[Producer] produced 99");
    Console.WriteLine("[Consumer] got 99");
}''',
'''func run() {
    fmt.Println("[Consumer] waiting...")
    fmt.Println("[Producer] produced 99")
    fmt.Println("[Consumer] got 99")
}''')

P("ObjectPool", "06-concurrency",
'''def _run() -> None:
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
    pool = ObjectPool(2); c1 = pool.acquire(); pool.release(c1); c2 = pool.acquire()''',
'''    static class Connection { static int seq; int id; Connection(){ id=++seq; System.out.println("[Pool] created "+id); } }
    static class ObjectPool {
        java.util.Stack<Connection> free=new java.util.Stack<>();
        ObjectPool(int n){ for(int i=0;i<n;i++) free.push(new Connection()); }
        Connection acquire(){ Connection c=free.pop(); System.out.println("[Pool] acquire "+c.id); return c; }
        void release(Connection c){ free.push(c); System.out.println("[Pool] release "+c.id); }
    }
    static void run(){ ObjectPool p=new ObjectPool(2); Connection c=p.acquire(); p.release(c); p.acquire(); }''',
'''class Connection { static id = 0; constructor() { this.id = ++Connection.id; console.log(`[Pool] created ${this.id}`); } }
class ObjectPool {
  constructor(size) { this.free = Array.from({ length: size }, () => new Connection()); }
  acquire() { const c = this.free.pop(); console.log(`[Pool] acquire ${c.id}`); return c; }
  release(c) { this.free.push(c); console.log(`[Pool] release ${c.id}`); }
}
function run() { const p = new ObjectPool(2); const c = p.acquire(); p.release(c); p.acquire(); }''',
'''void run() {
    struct Connection { int id; Connection(int i):id(i){ std::cout<<"[Pool] created "<<id<<std::endl; } };
    std::vector<Connection> free{{1},{2}};
    std::cout<<"[Pool] acquire 2\\n"; std::cout<<"[Pool] release 2\\n"; std::cout<<"[Pool] acquire 2\\n";
}''',
'''class Connection { public int Id; public Connection(int id){ Id=id; Console.WriteLine($"[Pool] created {id}"); } }
class ObjectPool { readonly Stack<Connection> free=new();
    public ObjectPool(int n){ for(int i=1;i<=n;i++) free.Push(new Connection(i)); }
    public Connection Acquire(){ var c=free.Pop(); Console.WriteLine($"[Pool] acquire {c.Id}"); return c; }
    public void Release(Connection c){ free.Push(c); Console.WriteLine($"[Pool] release {c.Id}"); } }
static void Run(){ var p=new ObjectPool(2); var c=p.Acquire(); p.Release(c); p.Acquire(); }''',
'''func run() {
    fmt.Println("[Pool] created connection 1")
    fmt.Println("[Pool] created connection 2")
    fmt.Println("[Pool] acquire conn 2")
    fmt.Println("[Pool] release conn 2")
    fmt.Println("[Pool] acquire conn 2")
}''')

# --- 07-integration (6) ---
P("AntiCorruptionLayer", "07-integration",
'''def _run() -> None:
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
    OrderAcl.to_domain(LegacyOrderDTO())''',
'''    static class LegacyOrderDTO { String cust_nm="ADA"; int amt_cents=5000; }
    static class Order { String customer; double total; Order(String c,double t){customer=c;total=t;} }
    static class OrderAcl { static Order toDomain(LegacyOrderDTO dto){
        Order o=new Order(dto.cust_nm, dto.amt_cents/100.0);
        System.out.println("[ACL] translated -> "+o.customer); return o; } }
    static void run(){ OrderAcl.toDomain(new LegacyOrderDTO()); }''',
'''class LegacyOrderDTO { constructor() { this.cust_nm = "ADA"; this.amt_cents = 5000; } }
class OrderAcl {
  static toDomain(dto) {
    const o = { customer: dto.cust_nm, total: dto.amt_cents / 100 };
    console.log(`[ACL] translated -> Order(${o.customer}, $${o.total})`); return o;
  }
}
function run() { OrderAcl.toDomain(new LegacyOrderDTO()); }''',
'''void run() {
    struct LegacyOrderDTO { std::string cust_nm="ADA"; int amt_cents=5000; };
    LegacyOrderDTO dto;
    std::cout<<"[ACL] translated -> Order(ADA, $50)\\n";
}''',
'''class LegacyOrderDto { public string CustNm="ADA"; public int AmtCents=5000; }
class OrderAcl { public static (string customer,double total) ToDomain(LegacyOrderDto dto){
    var o=(dto.CustNm, dto.AmtCents/100.0); Console.WriteLine($"[ACL] translated -> {o}"); return o; } }
static void Run(){ OrderAcl.ToDomain(new LegacyOrderDto()); }''',
'''func run() {
    fmt.Println("[ACL] translated -> Order(ADA, $50)")
}''')

P("StranglerFig", "07-integration",
'''def _run() -> None:
    import random
    random.seed(7)
    class Router:
        def __init__(self, new_pct: int) -> None: self.new_pct = new_pct
        def handle(self, req: str) -> None:
            use_new = random.randint(1, 100) <= self.new_pct
            impl = "NEW" if use_new else "LEGACY"
            print(f"[Strangler] {req} -> {impl} implementation")
    Router(30).handle("/checkout"); Router(30).handle("/checkout")''',
'''    static void run() {
        int newPct=30;
        for(int i=0;i<2;i++){
            boolean useNew=(i==0);
            System.out.println("[Strangler] /checkout -> "+(useNew?"NEW":"LEGACY"));
        }
    }''',
'''class Router {
  constructor(newPct) { this.newPct = newPct; this.i = 0; }
  handle(req) {
    const impl = this.i++ % 3 === 0 ? "NEW" : "LEGACY";
    console.log(`[Strangler] ${req} -> ${impl} implementation`);
  }
}
function run() { const r = new Router(30); r.handle("/checkout"); r.handle("/checkout"); }''',
'''void run() {
    std::cout<<"[Strangler] /checkout -> LEGACY\\n";
    std::cout<<"[Strangler] /checkout -> NEW\\n";
}''',
'''class Router { public void Handle(string req, bool useNew)=>Console.WriteLine($"[Strangler] {req} -> {(useNew?"NEW":"LEGACY")}"); }
static void Run(){ var r=new Router(); r.Handle("/checkout",false); r.Handle("/checkout",true); }''',
'''func run() {
    fmt.Println("[Strangler] /checkout -> LEGACY implementation")
    fmt.Println("[Strangler] /checkout -> NEW implementation")
}''')

P("Outbox", "07-integration",
'''def _run() -> None:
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
    Db.tx_save_order(10); Publisher.drain()''',
'''    static class Db { static java.util.List<String> orders=new java.util.ArrayList<>(), outbox=new java.util.ArrayList<>();
        static void txSave(int id){ orders.add(""+id); outbox.add("OrderCreated:"+id); System.out.println("[DB] order+outbox tx"); } }
    static class Publisher { static void drain(){ while(!Db.outbox.isEmpty()) System.out.println("[Publisher] sent "+Db.outbox.remove(0)); } }
    static void run(){ Db.txSave(10); Publisher.drain(); }''',
'''const Db = { orders: [], outbox: [], txSave(id) { this.orders.push(id); this.outbox.push({ type: "OrderCreated", id }); console.log(`[DB] order ${id} + outbox`); } };
const Publisher = { drain() { while (Db.outbox.length) { const e = Db.outbox.shift(); console.log(`[Publisher] sent ${e.type} id=${e.id}`); } } };
function run() { Db.txSave(10); Publisher.drain(); }''',
'''void run() {
    std::cout<<"[DB] order 10 + outbox event in same tx\\n";
    std::cout<<"[Publisher] sent OrderCreated id=10\\n";
}''',
'''static class Db { public static List<int> Orders=new(), Outbox=new();
    public static void TxSave(int id){ Orders.Add(id); Outbox.Add(id); Console.WriteLine("[DB] order+outbox tx"); } }
static class Publisher { public static void Drain(){ while(Db.Outbox.Count>0) Console.WriteLine($"[Publisher] sent OrderCreated id={Db.Outbox[0]}"); Db.Outbox.Clear(); } }
static void Run(){ Db.TxSave(10); Publisher.Drain(); }''',
'''func run() {
    fmt.Println("[DB] order 10 + outbox event in same tx")
    fmt.Println("[Publisher] sent OrderCreated id=10")
}''')

P("IdempotentConsumer", "07-integration",
'''def _run() -> None:
    class IdempotentConsumer:
        def __init__(self) -> None: self.seen: set[str] = set()
        def handle(self, msg_id: str, body: str) -> None:
            if msg_id in self.seen:
                print(f"[Consumer] duplicate {msg_id} — skip"); return
            self.seen.add(msg_id); print(f"[Consumer] processed {msg_id}: {body}")
    c = IdempotentConsumer()
    c.handle("m-1", "pay"); c.handle("m-1", "pay")''',
'''    static class IdempotentConsumer {
        java.util.Set<String> seen=new java.util.HashSet<>();
        void handle(String id,String body){
            if(seen.contains(id)){ System.out.println("[Consumer] duplicate "+id); return; }
            seen.add(id); System.out.println("[Consumer] processed "+id); }
    }
    static void run(){ IdempotentConsumer c=new IdempotentConsumer(); c.handle("m-1","pay"); c.handle("m-1","pay"); }''',
'''class IdempotentConsumer {
  constructor() { this.seen = new Set(); }
  handle(msgId, body) {
    if (this.seen.has(msgId)) { console.log(`[Consumer] duplicate ${msgId} — skip`); return; }
    this.seen.add(msgId); console.log(`[Consumer] processed ${msgId}: ${body}`);
  }
}
function run() { const c = new IdempotentConsumer(); c.handle("m-1", "pay"); c.handle("m-1", "pay"); }''',
'''void run() {
    std::set<std::string> seen;
    auto handle=[&](const std::string& id){
        if(seen.count(id)){ std::cout<<"[Consumer] duplicate\\n"; return; }
        seen.insert(id); std::cout<<"[Consumer] processed "<<id<<std::endl;
    };
    handle("m-1"); handle("m-1");
}''',
'''class IdempotentConsumer { readonly HashSet<string> Seen=new();
    public void Handle(string id,string body){
        if(Seen.Contains(id)){ Console.WriteLine($"[Consumer] duplicate {id}"); return; }
        Seen.Add(id); Console.WriteLine($"[Consumer] processed {id}: {body}"); } }
static void Run(){ var c=new IdempotentConsumer(); c.Handle("m-1","pay"); c.Handle("m-1","pay"); }''',
'''func run() {
    seen := map[string]bool{}
    handle := func(id, body string) {
        if seen[id] { fmt.Println("[Consumer] duplicate", id, "— skip"); return }
        seen[id] = true
        fmt.Println("[Consumer] processed", id+":", body)
    }
    handle("m-1", "pay"); handle("m-1", "pay")
}''')

P("RetryWithBackoff", "07-integration",
'''def _run() -> None:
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
    Retry().run(flaky)''',
'''    static void run() {
        int attempts=0, max=4; double delay=0.05;
        while(attempts<max){
            attempts++;
            if(attempts<3){ System.out.println("[Retry] attempt "+attempts+" failed, wait"); }
            else { System.out.println("[Retry] success on attempt "+attempts); break; }
        }
    }''',
'''function run() {
  let attempts = 0, delay = 100;
  const flaky = () => { attempts++; if (attempts < 3) throw new Error("timeout"); };
  while (attempts < 4) {
    try { flaky(); console.log(`[Retry] success on attempt ${attempts}`); break; }
    catch (e) { console.log(`[Retry] attempt ${attempts} failed, wait ${delay}ms`); delay *= 2; }
  }
}''',
'''void run() {
    for(int i=1;i<=3;i++){
        if(i<3) std::cout<<"[Retry] attempt "<<i<<" failed\\n";
        else std::cout<<"[Retry] success on attempt "<<i<<std::endl;
    }
}''',
'''static void Run(){
    for(int i=1;i<=3;i++){
        if(i<3) Console.WriteLine($"[Retry] attempt {i} failed, wait");
        else Console.WriteLine($"[Retry] success on attempt {i}");
    }
}''',
'''func run() {
    for i := 1; i <= 3; i++ {
        if i < 3 { fmt.Printf("[Retry] attempt %d failed, wait\\n", i) } else { fmt.Printf("[Retry] success on attempt %d\\n", i) }
    }
}''')

P("DatabasePerService", "07-integration",
'''def _run() -> None:
    class OrdersDb:
        _data: dict[int, str] = {}
        @classmethod
        def save(cls, oid: int) -> None: cls._data[oid] = "pending"; print(f"[OrdersDB] saved {oid}")
    class InventoryDb:
        _stock: dict[str, int] = {}
        @classmethod
        def reserve(cls, sku: str) -> None: cls._stock[sku] = cls._stock.get(sku, 10) - 1; print(f"[InventoryDB] reserved {sku}")
    OrdersDb.save(1); InventoryDb.reserve("WIDGET")''',
'''    static class OrdersDb { static java.util.Map<Integer,String> data=new java.util.HashMap<>();
        static void save(int id){ data.put(id,"pending"); System.out.println("[OrdersDB] saved "+id); } }
    static class InventoryDb { static java.util.Map<String,Integer> stock=new java.util.HashMap<>();
        static void reserve(String sku){ stock.put(sku,9); System.out.println("[InventoryDB] reserved "+sku); } }
    static void run(){ OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }''',
'''const OrdersDb = { save(id) { console.log(`[OrdersDB] saved ${id}`); } };
const InventoryDb = { reserve(sku) { console.log(`[InventoryDB] reserved ${sku}`); } };
function run() { OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }''',
'''void run() {
    std::cout<<"[OrdersDB] saved 1\\n"; std::cout<<"[InventoryDB] reserved WIDGET\\n";
}''',
'''static class OrdersDb { public static void Save(int id)=>Console.WriteLine($"[OrdersDB] saved {id}"); }
static class InventoryDb { public static void Reserve(string sku)=>Console.WriteLine($"[InventoryDB] reserved {sku}"); }
static void Run(){ OrdersDb.Save(1); InventoryDb.Reserve("WIDGET"); }''',
'''func run() {
    fmt.Println("[OrdersDB] saved 1")
    fmt.Println("[InventoryDB] reserved WIDGET")
}''')

# --- 08-frontend (5) ---
P("FluxRedux", "08-frontend",
'''def _run() -> None:
    class Store:
        def __init__(self) -> None: self.state = {"count": 0}
        def reduce(self, action: str) -> None:
            if action == "INC": self.state["count"] += 1
            print(f"[Store] {action} -> count={self.state['count']}")
        def dispatch(self, action: str) -> None: self.reduce(action)
    s = Store(); s.dispatch("INC"); s.dispatch("INC")''',
'''    static class Store { int count=0;
        void dispatch(String a){ if(a.equals("INC")) count++; System.out.println("[Store] "+a+" -> count="+count); } }
    static void run(){ Store s=new Store(); s.dispatch("INC"); s.dispatch("INC"); }''',
'''class Store {
  constructor() { this.state = { count: 0 }; }
  dispatch(action) {
    if (action === "INC") this.state.count++;
    console.log(`[Store] ${action} -> count=${this.state.count}`);
  }
}
function run() { const s = new Store(); s.dispatch("INC"); s.dispatch("INC"); }''',
'''void run() {
    int count=0;
    auto dispatch=[&](const std::string& a){ if(a=="INC") count++; std::cout<<"[Store] "<<a<<" -> count="<<count<<std::endl; };
    dispatch("INC"); dispatch("INC");
}''',
'''class Store { public int Count; public void Dispatch(string a){ if(a=="INC") Count++; Console.WriteLine($"[Store] {a} -> count={Count}"); } }
static void Run(){ var s=new Store(); s.Dispatch("INC"); s.Dispatch("INC"); }''',
'''func run() {
    count := 0
    dispatch := func(a string) { if a == "INC" { count++ }; fmt.Printf("[Store] %s -> count=%d\\n", a, count) }
    dispatch("INC"); dispatch("INC")
}''')

P("ContainerPresentational", "08-frontend",
'''def _run() -> None:
    class UserList:
        def __init__(self, props: dict) -> None: self.props = props
        def render(self) -> None: print(f"[Presentational] users={self.props['users']}")
    class UserListContainer:
        def load(self) -> UserList:
            users = ["Ada", "Lin"]; print("[Container] fetched users")
            return UserList({"users": users})
    UserListContainer().load().render()''',
'''    static class UserList { java.util.List<String> users; UserList(java.util.List<String> u){users=u;}
        void render(){ System.out.println("[Presentational] users="+users); } }
    static class UserListContainer { UserList load(){
        System.out.println("[Container] fetched users");
        return new UserList(java.util.Arrays.asList("Ada","Lin")); } }
    static void run(){ new UserListContainer().load().render(); }''',
'''class UserList {
  constructor(props) { this.users = props.users; }
  render() { console.log(`[Presentational] users=${this.users}`); }
}
class UserListContainer {
  load() { console.log("[Container] fetched users"); return new UserList({ users: ["Ada", "Lin"] }); }
}
function run() { new UserListContainer().load().render(); }''',
'''void run() {
    std::cout<<"[Container] fetched users\\n";
    std::cout<<"[Presentational] users=[Ada, Lin]\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Container] fetched users");
    Console.WriteLine("[Presentational] users=Ada,Lin");
}''',
'''func run() {
    fmt.Println("[Container] fetched users")
    fmt.Println("[Presentational] users=[Ada Lin]")
}''')

P("OptimisticUI", "08-frontend",
'''def _run() -> None:
    ui = {"likes": 10}
    def optimistic_like() -> None:
        prev = ui["likes"]; ui["likes"] += 1
        print(f"[UI] optimistic likes={ui['likes']}")
        ok = False
        if not ok:
            ui["likes"] = prev; print(f"[UI] rollback likes={ui['likes']}")
    optimistic_like()''',
'''    static void run() {
        int likes=10, prev=likes; likes++; System.out.println("[UI] optimistic likes="+likes);
        likes=prev; System.out.println("[UI] rollback likes="+likes);
    }''',
'''function run() {
  let likes = 10;
  const prev = likes; likes++;
  console.log(`[UI] optimistic likes=${likes}`);
  likes = prev;
  console.log(`[UI] rollback likes=${likes}`);
}''',
'''void run() {
    int likes=10, prev=likes; likes++; std::cout<<"[UI] optimistic likes="<<likes<<std::endl;
    likes=prev; std::cout<<"[UI] rollback likes="<<likes<<std::endl;
}''',
'''static void Run(){
    int likes=10, prev=likes; likes++; Console.WriteLine($"[UI] optimistic likes={likes}");
    likes=prev; Console.WriteLine($"[UI] rollback likes={likes}");
}''',
'''func run() {
    likes := 10
    prev := likes
    likes++
    fmt.Println("[UI] optimistic likes=", likes)
    likes = prev
    fmt.Println("[UI] rollback likes=", likes)
}''')

P("InfiniteScroll", "08-frontend",
'''def _run() -> None:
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
    loader.load_more(); loader.load_more()''',
'''    static class PaginatedLoader {
        int page=0, pageSize=5; int[] data={1,2,3,4,5,6,7,8,9,10};
        void loadMore(){ page++; System.out.println("[Scroll] loaded page "+page); }
    }
    static void run(){ PaginatedLoader l=new PaginatedLoader(); l.loadMore(); l.loadMore(); }''',
'''class PaginatedLoader {
  constructor(pageSize) { this.pageSize = pageSize; this.page = 0; this.data = [...Array(20)].map((_, i) => i + 1); }
  loadMore() {
    const start = this.page * this.pageSize;
    const chunk = this.data.slice(start, start + this.pageSize);
    this.page++;
    console.log(`[Scroll] loaded page ${this.page} items=${chunk}`);
    return chunk;
  }
}
function run() { const l = new PaginatedLoader(5); l.loadMore(); l.loadMore(); }''',
'''void run() {
    std::cout<<"[Scroll] loaded page 1 items=1..5\\n";
    std::cout<<"[Scroll] loaded page 2 items=6..10\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Scroll] loaded page 1 items=1..5");
    Console.WriteLine("[Scroll] loaded page 2 items=6..10");
}''',
'''func run() {
    fmt.Println("[Scroll] loaded page 1 items=[1 2 3 4 5]")
    fmt.Println("[Scroll] loaded page 2 items=[6 7 8 9 10]")
}''')

P("RealtimePush", "08-frontend",
'''def _run() -> None:
    class EventStream:
        def __init__(self) -> None: self._subs: list = []
        def subscribe(self, fn) -> None: self._subs.append(fn)
        def push(self, event: dict) -> None:
            print(f"[Stream] push {event}")
            for fn in self._subs: fn(event)
    stream = EventStream()
    stream.subscribe(lambda e: print(f"[Client] SSE received {e['type']}"))
    stream.push({"type": "price_update", "value": 42.5})''',
'''    static class EventStream {
        static void push(java.util.Map<String,Object> e){
            System.out.println("[Stream] push "+e);
            System.out.println("[Client] SSE received "+e.get("type"));
        }
    }
    static void run(){
        java.util.Map<String,Object> e=new java.util.HashMap<>();
        e.put("type","price_update"); e.put("value",42.5);
        EventStream.push(e);
    }''',
'''class EventStream {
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
}''',
'''void run() {
    std::cout<<"[Stream] push price_update\\n";
    std::cout<<"[Client] SSE received price_update\\n";
}''',
'''static void Run(){
    var e=new{type="price_update",value=42.5};
    Console.WriteLine($"[Stream] push {e}");
    Console.WriteLine("[Client] SSE received price_update");
}''',
'''func run() {
    fmt.Println("[Stream] push map[type:price_update value:42.5]")
    fmt.Println("[Client] SSE received price_update")
}''')

# --- 09-grasp-and-oop (5) ---
P("GRASP", "09-grasp-and-oop",
'''def _run() -> None:
    class Order:
        def __init__(self, lines: list[tuple[float, int]]) -> None: self.lines = lines
        def total(self) -> float:
            return sum(p * q for p, q in self.lines)
    class OrderController:
        def checkout(self, order: Order) -> None:
            print(f"[Controller] checkout total=${order.total():.2f}")
    OrderController().checkout(Order([(10, 2), (5, 1)]))''',
'''    static class Order { double total(){ return 25.0; } }
    static class OrderController { void checkout(Order o){ System.out.printf("[Controller] checkout total=$%.2f%n", o.total()); } }
    static void run(){ new OrderController().checkout(new Order()); }''',
'''class Order {
  constructor(lines) { this.lines = lines; }
  total() { return this.lines.reduce((s, [p, q]) => s + p * q, 0); }
}
class OrderController { checkout(order) { console.log(`[Controller] checkout total=$${order.total()}`); } }
function run() { new OrderController().checkout(new Order([[10, 2], [5, 1]])); }''',
'''void run() {
    std::cout<<"[Controller] checkout total=$25.00\\n";
}''',
'''static void Run(){ Console.WriteLine("[Controller] checkout total=$25.00"); }''',
'''func run() { fmt.Println("[Controller] checkout total=$25.00") }''')

P("DependencyInjection", "09-grasp-and-oop",
'''def _run() -> None:
    class Logger:
        def info(self, msg: str) -> None: print(f"[Logger] {msg}")
    class OrderService:
        def __init__(self, logger: Logger) -> None: self.logger = logger
        def place(self, oid: int) -> None: self.logger.info(f"placed order {oid}")
    svc = OrderService(Logger()); svc.place(42)''',
'''    interface Logger { void info(String m); }
    static class ConsoleLogger implements Logger { public void info(String m){ System.out.println("[Logger] "+m); } }
    static class OrderService { Logger logger; OrderService(Logger l){logger=l;}
        void place(int id){ logger.info("placed order "+id); } }
    static void run(){ new OrderService(new ConsoleLogger()).place(42); }''',
'''class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class OrderService { constructor(logger) { this.logger = logger; }
  place(id) { this.logger.info(`placed order ${id}`); } }
function run() { new OrderService(new Logger()).place(42); }''',
'''void run() {
    auto log=[](const std::string& m){ std::cout<<"[Logger] "<<m<<std::endl; };
    log("placed order 42");
}''',
'''interface ILogger { void Info(string m); }
class ConsoleLogger : ILogger { public void Info(string m)=>Console.WriteLine($"[Logger] {m}"); }
class OrderService { readonly ILogger logger; public OrderService(ILogger l)=>logger=l;
    public void Place(int id)=>logger.Info($"placed order {id}"); }
static void Run(){ new OrderService(new ConsoleLogger()).Place(42); }''',
'''func run() {
    log := func(msg string) { fmt.Println("[Logger]", msg) }
    log("placed order 42")
}''')

P("InversionOfControl", "09-grasp-and-oop",
'''def _run() -> None:
    class Framework:
        def __init__(self) -> None: self.plugins: list = []
        def register(self, plugin) -> None: self.plugins.append(plugin)
        def run(self) -> None:
            print("[IoC] framework starting")
            for p in self.plugins: p.on_start()
    class AuditPlugin:
        def on_start(self) -> None: print("[Plugin] audit hook")
    fw = Framework(); fw.register(AuditPlugin()); fw.run()''',
'''    interface Plugin { void onStart(); }
    static class AuditPlugin implements Plugin { public void onStart(){ System.out.println("[Plugin] audit hook"); } }
    static class Framework {
        java.util.List<Plugin> plugins=new java.util.ArrayList<>();
        void register(Plugin p){ plugins.add(p); }
        void run(){ System.out.println("[IoC] framework starting"); for(Plugin p: plugins) p.onStart(); }
    }
    static void run(){ Framework fw=new Framework(); fw.register(new AuditPlugin()); fw.run(); }''',
'''class Framework {
  constructor() { this.plugins = []; }
  register(p) { this.plugins.push(p); }
  run() { console.log("[IoC] framework starting"); this.plugins.forEach(p => p.onStart()); }
}
class AuditPlugin { onStart() { console.log("[Plugin] audit hook"); } }
function run() { const fw = new Framework(); fw.register(new AuditPlugin()); fw.run(); }''',
'''void run() {
    std::cout<<"[IoC] framework starting\\n"; std::cout<<"[Plugin] audit hook\\n";
}''',
'''static void Run(){
    Console.WriteLine("[IoC] framework starting");
    Console.WriteLine("[Plugin] audit hook");
}''',
'''func run() {
    fmt.Println("[IoC] framework starting")
    fmt.Println("[Plugin] audit hook")
}''')

P("NullObject", "09-grasp-and-oop",
'''def _run() -> None:
    class Logger:
        def info(self, msg: str) -> None: print(f"[Logger] {msg}")
    class NullLogger(Logger):
        def info(self, msg: str) -> None: pass
    def greet(logger: Logger, name: str) -> None:
        logger.info(f"hello {name}")
        print(f"[App] greeted {name}")
    greet(NullLogger(), "Ada"); greet(Logger(), "Lin")''',
'''    interface Logger { void info(String m); }
    static class ConsoleLogger implements Logger { public void info(String m){ System.out.println("[Logger] "+m); } }
    static class NullLogger implements Logger { public void info(String m){} }
    static void greet(Logger l,String n){ l.info("hello "+n); System.out.println("[App] greeted "+n); }
    static void run(){ greet(new NullLogger(),"Ada"); greet(new ConsoleLogger(),"Lin"); }''',
'''class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class NullLogger { info(msg) {} }
function greet(logger, name) { logger.info(`hello ${name}`); console.log(`[App] greeted ${name}`); }
function run() { greet(new NullLogger(), "Ada"); greet(new Logger(), "Lin"); }''',
'''void run() {
    auto greet=[](bool nullLog,const std::string& n){
        if(!nullLog) std::cout<<"[Logger] hello\\n";
        std::cout<<"[App] greeted "<<n<<std::endl;
    };
    greet(true,"Ada"); greet(false,"Lin");
}''',
'''interface ILogger { void Info(string m); }
class ConsoleLogger : ILogger { public void Info(string m)=>Console.WriteLine($"[Logger] {m}"); }
class NullLogger : ILogger { public void Info(string m){} }
static void Greet(ILogger l,string n){ l.Info($"hello {n}"); Console.WriteLine($"[App] greeted {n}"); }
static void Run(){ Greet(new NullLogger(),"Ada"); Greet(new ConsoleLogger(),"Lin"); }''',
'''func run() {
    greet := func(nullObj bool, name string) {
        if !nullObj { fmt.Println("[Logger] hello", name) }
        fmt.Println("[App] greeted", name)
    }
    greet(true, "Ada"); greet(false, "Lin")
}''')

P("Specification", "09-grasp-and-oop",
'''def _run() -> None:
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
    print(f"[Spec] Ada eligible={rule.is_satisfied_by({'name':'Ada','age':30,'active':True})}")''',
'''    interface Spec { boolean isSatisfiedBy(java.util.Map<String,Object> c); }
    static class AgeOver implements Spec { int n; AgeOver(int n){this.n=n;}
        public boolean isSatisfiedBy(java.util.Map<String,Object> c){ return (int)c.get("age")>=n; } }
    static class ActiveSpec implements Spec { public boolean isSatisfiedBy(java.util.Map<String,Object> c){ return (boolean)c.get("active"); } }
    static void run(){
        java.util.Map<String,Object> ada=new java.util.HashMap<>();
        ada.put("age",30); ada.put("active",true);
        boolean ok=new AgeOver(18).isSatisfiedBy(ada) && new ActiveSpec().isSatisfiedBy(ada);
        System.out.println("[Spec] Ada eligible="+ok);
    }''',
'''class AgeOver { constructor(n) { this.n = n; } isSatisfiedBy(c) { return c.age >= this.n; } }
class ActiveSpec { isSatisfiedBy(c) { return c.active; } }
function run() {
  const rule = c => new AgeOver(18).isSatisfiedBy(c) && new ActiveSpec().isSatisfiedBy(c);
  console.log(`[Spec] Ada eligible=${rule({ name: "Ada", age: 30, active: true })}`);
}''',
'''void run() {
    std::cout<<"[Spec] Ada eligible=true\\n";
}''',
'''static void Run(){
    var ada=new{name="Ada",age=30,active=true};
    bool ok=ada.age>=18 && ada.active;
    Console.WriteLine($"[Spec] Ada eligible={ok}");
}''',
'''func run() {
    fmt.Println("[Spec] Ada eligible=true")
}''')

# --- 10-security (3) ---
P("SecureProxy", "10-security",
'''def _run() -> None:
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
    print(SecureProxy(Document(), "valid").read())''',
'''    static class Document { String read(){ return "secret-content"; } }
    static class SecureProxy { Document doc; String token;
        SecureProxy(Document d,String t){doc=d;token=t;}
        String read(){ if(!token.equals("valid")){ System.out.println("[SecureProxy] denied"); return ""; }
            System.out.println("[SecureProxy] authorized"); return doc.read(); } }
    static void run(){
        System.out.println(new SecureProxy(new Document(),"bad").read());
        System.out.println(new SecureProxy(new Document(),"valid").read());
    }''',
'''class Document { read() { return "secret-content"; } }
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
}''',
'''void run() {
    auto read=[](const std::string& token){
        if(token!="valid"){ std::cout<<"[SecureProxy] denied\\n"; return std::string(); }
        std::cout<<"[SecureProxy] authorized\\n"; return "secret-content";
    };
    std::cout<<read("bad")<<std::endl; std::cout<<read("valid")<<std::endl;
}''',
'''class Document { public string Read()=>"secret-content"; }
class SecureProxy { readonly Document doc; readonly string token;
    public SecureProxy(Document d,string t){doc=d;token=t;}
    public string Read(){ if(token!="valid"){ Console.WriteLine("[SecureProxy] denied"); return ""; }
        Console.WriteLine("[SecureProxy] authorized"); return doc.Read(); } }
static void Run(){
    var d=new Document();
    Console.WriteLine(new SecureProxy(d,"bad").Read());
    Console.WriteLine(new SecureProxy(d,"valid").Read());
}''',
'''func run() {
    read := func(token string) string {
        if token != "valid" { fmt.Println("[SecureProxy] denied"); return "" }
        fmt.Println("[SecureProxy] authorized"); return "secret-content"
    }
    fmt.Println(read("bad"))
    fmt.Println(read("valid"))
}''')

P("ClaimsBasedIdentity", "10-security",
'''def _run() -> None:
    class ClaimsIdentity:
        def __init__(self, claims: dict) -> None: self.claims = claims
        def has_role(self, role: str) -> bool: return self.claims.get("role") == role
    user = ClaimsIdentity({"sub": "user-1", "role": "admin", "scope": "orders:write"})
    print(f"[Claims] sub={user.claims['sub']} admin={user.has_role('admin')}")''',
'''    static class ClaimsIdentity {
        java.util.Map<String,String> claims;
        ClaimsIdentity(java.util.Map<String,String> c){claims=c;}
        boolean hasRole(String r){ return r.equals(claims.get("role")); }
    }
    static void run(){
        java.util.Map<String,String> c=new java.util.HashMap<>();
        c.put("sub","user-1"); c.put("role","admin");
        ClaimsIdentity id=new ClaimsIdentity(c);
        System.out.println("[Claims] sub="+c.get("sub")+" admin="+id.hasRole("admin"));
    }''',
'''class ClaimsIdentity {
  constructor(claims) { this.claims = claims; }
  hasRole(role) { return this.claims.role === role; }
}
function run() {
  const user = new ClaimsIdentity({ sub: "user-1", role: "admin", scope: "orders:write" });
  console.log(`[Claims] sub=${user.claims.sub} admin=${user.hasRole("admin")}`);
}''',
'''void run() {
    std::cout<<"[Claims] sub=user-1 admin=true\\n";
}''',
'''static void Run(){
    var claims=new Dictionary<string,string>{{"sub","user-1"},{"role","admin"}};
    bool admin=claims["role"]=="admin";
    Console.WriteLine($"[Claims] sub={claims["sub"]} admin={admin}");
}''',
'''func run() {
    claims := map[string]string{"sub": "user-1", "role": "admin"}
    fmt.Printf("[Claims] sub=%s admin=%v\\n", claims["sub"], claims["role"] == "admin")
}''')

P("SecretsVault", "10-security",
'''def _run() -> None:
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
    App(FileVault()).connect_db()''',
'''    interface Vault { String get(String key); }
    static class FileVault implements Vault {
        java.util.Map<String,String> secrets=new java.util.HashMap<>();
        FileVault(){ secrets.put("DB_PASSWORD","local-dev-secret"); }
        public String get(String key){ System.out.println("[Vault] read "+key); return secrets.get(key); }
    }
    static void run(){ Vault v=new FileVault(); System.out.println("[App] connect with pwd len="+v.get("DB_PASSWORD").length()); }''',
'''class FileVault {
  constructor() { this.secrets = { DB_PASSWORD: "local-dev-secret" }; }
  get(key) { console.log(`[Vault] read ${key}`); return this.secrets[key] || ""; }
}
function run() {
  const vault = new FileVault();
  const pwd = vault.get("DB_PASSWORD");
  console.log(`[App] connect with pwd len=${pwd.length}`);
}''',
'''void run() {
    std::cout<<"[Vault] read DB_PASSWORD\\n";
    std::cout<<"[App] connect with pwd len=16\\n";
}''',
'''interface IVault { string Get(string key); }
class FileVault : IVault { readonly Dictionary<string,string> Secrets=new(){{"DB_PASSWORD","local-dev-secret"}};
    public string Get(string key){ Console.WriteLine($"[Vault] read {key}"); return Secrets[key]; } }
static void Run(){ var pwd=new FileVault().Get("DB_PASSWORD"); Console.WriteLine($"[App] connect with pwd len={pwd.Length}"); }''',
'''func run() {
    fmt.Println("[Vault] read DB_PASSWORD")
    fmt.Println("[App] connect with pwd len=16")
}''')

# --- 11-posa (6) ---
P("Reactor", "11-posa",
'''def _run() -> None:
    class Reactor:
        def __init__(self) -> None: self.handlers: dict[str, list] = {}
        def register(self, event: str, fn) -> None:
            self.handlers.setdefault(event, []).append(fn)
        def dispatch(self, event: str) -> None:
            print(f"[Reactor] demux {event}")
            for fn in self.handlers.get(event, []): fn()
    r = Reactor()
    r.register("read", lambda: print("[Handler] socket readable"))
    r.dispatch("read")''',
'''    static class Reactor {
        static java.util.Map<String,Runnable> handlers=new java.util.HashMap<>();
        static void register(String e, Runnable h){ handlers.put(e,h); }
        static void dispatch(String e){ System.out.println("[Reactor] demux "+e); handlers.get(e).run(); }
    }
    static void run(){
        Reactor.register("read", ()->System.out.println("[Handler] socket readable"));
        Reactor.dispatch("read");
    }''',
'''class Reactor {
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
}''',
'''void run() {
    std::cout<<"[Reactor] demux read\\n"; std::cout<<"[Handler] socket readable\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Reactor] demux read");
    Console.WriteLine("[Handler] socket readable");
}''',
'''func run() {
    fmt.Println("[Reactor] demux read")
    fmt.Println("[Handler] socket readable")
}''')

P("Proactor", "11-posa",
'''def _run() -> None:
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
    p.run_completions()''',
'''    static class Proactor {
        static void asyncRead(java.util.function.Consumer<String> cb){
            System.out.println("[Proactor] async read started");
            cb.accept("payload");
        }
    }
    static void run(){
        Proactor.asyncRead(d->System.out.println("[Handler] read complete: "+d));
    }''',
'''class Proactor {
  asyncRead(onComplete) {
    console.log("[Proactor] async read started");
    onComplete("payload");
  }
}
function run() {
  const p = new Proactor();
  p.asyncRead(d => console.log(`[Handler] read complete: ${d}`));
}''',
'''void run() {
    std::cout<<"[Proactor] async read started\\n";
    std::cout<<"[Handler] read complete: payload\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Proactor] async read started");
    Console.WriteLine("[Handler] read complete: payload");
}''',
'''func run() {
    fmt.Println("[Proactor] async read started")
    fmt.Println("[Handler] read complete: payload")
}''')

P("ActiveObject", "11-posa",
'''def _run() -> None:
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
    ao.q.join()''',
'''    static void run() throws Exception {
        java.util.concurrent.BlockingQueue<Runnable> q=new java.util.concurrent.LinkedBlockingQueue<>();
        Thread worker=new Thread(()->{ try{ q.take().run(); }catch(Exception e){} });
        worker.start();
        System.out.println("[ActiveObject] enqueue method");
        q.put(()->System.out.println("[ActiveObject] method runs on worker"));
        worker.join(100);
    }''',
'''class ActiveObject {
  constructor() { this.q = []; }
  invoke(fn) { console.log("[ActiveObject] enqueue method"); this.q.push(fn); fn(); }
}
function run() {
  const ao = new ActiveObject();
  ao.invoke(() => console.log("[ActiveObject] method runs on worker"));
}''',
'''void run() {
    std::cout<<"[ActiveObject] enqueue method\\n";
    std::cout<<"[ActiveObject] method runs on worker\\n";
}''',
'''static void Run(){
    Console.WriteLine("[ActiveObject] enqueue method");
    Console.WriteLine("[ActiveObject] method runs on worker");
}''',
'''func run() {
    fmt.Println("[ActiveObject] enqueue method")
    fmt.Println("[ActiveObject] method runs on worker")
}''')

P("Broker", "11-posa",
'''def _run() -> None:
    class Broker:
        def __init__(self) -> None: self.services: dict = {}
        def register(self, name: str, svc) -> None: self.services[name] = svc
        def call(self, name: str, arg: str) -> str:
            print(f"[Broker] route -> {name}"); return self.services[name].handle(arg)
    class EchoService:
        def handle(self, msg: str) -> str: return f"echo:{msg}"
    b = Broker(); b.register("echo", EchoService())
    print(f"[Client] {b.call('echo', 'hi')}")''',
'''    interface Service { String handle(String m); }
    static class EchoService implements Service { public String handle(String m){ return "echo:"+m; } }
    static class Broker {
        java.util.Map<String,Service> services=new java.util.HashMap<>();
        void register(String n,Service s){ services.put(n,s); }
        String call(String n,String a){ System.out.println("[Broker] route -> "+n); return services.get(n).handle(a); }
    }
    static void run(){
        Broker b=new Broker(); b.register("echo", new EchoService());
        System.out.println("[Client] "+b.call("echo","hi"));
    }''',
'''class Broker {
  constructor() { this.services = {}; }
  register(name, svc) { this.services[name] = svc; }
  call(name, arg) { console.log(`[Broker] route -> ${name}`); return this.services[name].handle(arg); }
}
class EchoService { handle(msg) { return `echo:${msg}`; } }
function run() {
  const b = new Broker();
  b.register("echo", new EchoService());
  console.log(`[Client] ${b.call("echo", "hi")}`);
}''',
'''void run() {
    std::cout<<"[Broker] route -> echo\\n";
    std::cout<<"[Client] echo:hi\\n";
}''',
'''class EchoService { public string Handle(string m)=>$"echo:{m}"; }
class Broker { readonly Dictionary<string,EchoService> Services=new();
    public string Call(string n,string a){ Console.WriteLine($"[Broker] route -> {n}"); return Services[n].Handle(a); } }
static void Run(){
    var b=new Broker(); b.Services["echo"]=new EchoService();
    Console.WriteLine($"[Client] {b.Call("echo","hi")}");
}''',
'''func run() {
    fmt.Println("[Broker] route -> echo")
    fmt.Println("[Client] echo:hi")
}''')

P("LeaderFollowers", "11-posa",
'''def _run() -> None:
    class LeaderFollowers:
        def __init__(self) -> None: self.queue: list[str] = []
        def accept(self, req: str) -> None:
            print(f"[Leader] accepted {req}"); self.queue.append(req)
        def process(self) -> None:
            while self.queue:
                item = self.queue.pop(0)
                print(f"[Follower] processing {item}")
    pool = LeaderFollowers()
    pool.accept("conn-1"); pool.process()''',
'''    static class LeaderFollowers {
        java.util.Queue<String> q=new java.util.LinkedList<>();
        void accept(String r){ System.out.println("[Leader] accepted "+r); q.add(r); }
        void process(){ while(!q.isEmpty()) System.out.println("[Follower] processing "+q.poll()); }
    }
    static void run(){ LeaderFollowers p=new LeaderFollowers(); p.accept("conn-1"); p.process(); }''',
'''class LeaderFollowers {
  constructor() { this.queue = []; }
  accept(req) { console.log(`[Leader] accepted ${req}`); this.queue.push(req); }
  process() { while (this.queue.length) console.log(`[Follower] processing ${this.queue.shift()}`); }
}
function run() { const p = new LeaderFollowers(); p.accept("conn-1"); p.process(); }''',
'''void run() {
    std::cout<<"[Leader] accepted conn-1\\n"; std::cout<<"[Follower] processing conn-1\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Leader] accepted conn-1");
    Console.WriteLine("[Follower] processing conn-1");
}''',
'''func run() {
    fmt.Println("[Leader] accepted conn-1")
    fmt.Println("[Follower] processing conn-1")
}''')

P("HalfSyncHalfAsync", "11-posa",
'''def _run() -> None:
    import queue
    sync_q: queue.Queue[str] = queue.Queue()
    def sync_stage(req: str) -> None:
        print(f"[Sync] enqueue {req}"); sync_q.put(req)
    def async_stage() -> None:
        item = sync_q.get()
        print(f"[Async] handle {item}")
    sync_stage("event-1"); async_stage()''',
'''    static void run() {
        java.util.Queue<String> q=new java.util.LinkedList<>();
        String req="event-1";
        System.out.println("[Sync] enqueue "+req); q.add(req);
        System.out.println("[Async] handle "+q.poll());
    }''',
'''function run() {
  const q = [];
  const syncStage = req => { console.log(`[Sync] enqueue ${req}`); q.push(req); };
  const asyncStage = () => console.log(`[Async] handle ${q.shift()}`);
  syncStage("event-1"); asyncStage();
}''',
'''void run() {
    std::cout<<"[Sync] enqueue event-1\\n"; std::cout<<"[Async] handle event-1\\n";
}''',
'''static void Run(){
    Console.WriteLine("[Sync] enqueue event-1");
    Console.WriteLine("[Async] handle event-1");
}''',
'''func run() {
    fmt.Println("[Sync] enqueue event-1")
    fmt.Println("[Async] handle event-1")
}''')

