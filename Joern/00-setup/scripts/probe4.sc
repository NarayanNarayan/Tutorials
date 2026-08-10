importCode.c("/sample/c")

println("=== val reused twice (the trap) ===")
val src = cpg.method.name("ping_host").parameter.name("host")
val snk = cpg.call.name("system").argument
println("first  use: " + snk.reachableBy(src).size)
println("second use: " + snk.reachableBy(src).size)   // same objects, already consumed

println("=== def re-evaluated each time (the fix) ===")
def src2 = cpg.method.name("ping_host").parameter.name("host")
def snk2 = cpg.call.name("system").argument
println("first  use: " + snk2.reachableBy(src2).size)
println("second use: " + snk2.reachableBy(src2).size)

println("=== flows printed from a fresh traversal ===")
def s3 = cpg.method.name("ping_host").parameter.name("host")
def k3 = cpg.call.name("system").argument
println(k3.reachableByFlows(s3).map(_.elements.map(e => e.label + ":" + e.lineNumber.getOrElse(0)).mkString(" -> ")).l.mkString("\n"))
