importCode.c("/sample/c")

println("=== A. argv as source, ALL sinks in greet ===")
val argv = cpg.method.name("main").parameter.name("argv")
println("to strcpy args: " + cpg.call.name("strcpy").argument.reachableBy(argv).size)
println("to greet args : " + cpg.call.name("greet").argument.reachableBy(argv).size)
println("to system args: " + cpg.call.name("system").argument.reachableBy(argv).size)

println("=== B. what flow WAS found argv -> system ===")
println(cpg.call.name("system").argument.reachableByFlows(argv).map(_.elements.map(_.label).mkString(" -> ")).l)

println("=== C. greet's parameter -> strcpy (intraprocedural) ===")
val nameParam = cpg.method.name("greet").parameter.name("name")
println("size: " + cpg.call.name("strcpy").argument.reachableBy(nameParam).size)
println(cpg.call.name("strcpy").argument.reachableByFlows(nameParam).p.mkString("\n"))

println("=== D. call sites of greet and their arguments ===")
println(cpg.call.name("greet").argument.code.l)

println("=== E. is the call edge to greet resolved? ===")
println(cpg.call.name("greet").callee.name.l)
println("callers of greet: " + cpg.method.name("greet").caller.name.l)
