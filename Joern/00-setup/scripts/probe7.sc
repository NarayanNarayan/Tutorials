println("=== JAVA ===")
importCode.java("/sample/java")
println("methods: " + cpg.method.internal.name.l)
println("execs:   " + cpg.call.name("exec|executeQuery").map(c => c.name + "@" + c.lineNumber.getOrElse(0)).l)
def jsrc = cpg.method.name("handle").parameter.name("args")
def jsnk = cpg.call.name("executeQuery").argument
println("args -> executeQuery: " + jsnk.reachableBy(jsrc).size)

println("=== PYTHON ===")
importCode.python("/sample/python")
println("methods: " + cpg.method.internal.name.l)
println("calls:   " + cpg.call.name("system|eval|execute").map(c => c.name + "@" + c.lineNumber.getOrElse(0)).l)
def psrc = cpg.method.name("main").ast.isCall.name("argv").l
println("literals: " + cpg.literal.code.l.take(5))
