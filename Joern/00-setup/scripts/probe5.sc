importCode.c("/sample/c")

// Every source/sink is a `def`, so each query gets a fresh traversal.
def argv    = cpg.method.name("main").parameter.name("argv")
def sysArg  = cpg.call.name("system").argument
def cpyArg  = cpg.call.name("strcpy").argument
def idxArg  = cpg.call.name("<operator>.indirectIndexAccess").argument

println("argv -> strcpy  : " + cpyArg.reachableBy(argv).size)
println("argv -> system  : " + sysArg.reachableBy(argv).size)
println("argv -> index   : " + idxArg.reachableBy(argv).size)

println("=== argv -> strcpy flow ===")
println(cpyArg.reachableByFlows(argv)
  .map(_.elements.map(e => s"${e.label}@${e.lineNumber.getOrElse(0)}").mkString(" -> ")).l.mkString("\n"))

println("=== argv -> system flow ===")
println(sysArg.reachableByFlows(argv)
  .map(_.elements.map(e => s"${e.label}@${e.lineNumber.getOrElse(0)}").mkString(" -> ")).l.mkString("\n"))

println("=== unsafe vs safe: ping_host ===")
def hostU = cpg.method.name("ping_host").parameter.name("host")
def hostS = cpg.method.name("ping_host_safe").parameter.name("host")
println("ping_host      -> system: " + cpg.call.name("system").argument.reachableBy(hostU).size)
println("ping_host_safe -> system: " + cpg.call.name("system").argument.reachableBy(hostS).size)
