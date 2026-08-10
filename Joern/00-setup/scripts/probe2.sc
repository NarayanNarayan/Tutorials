// Data-flow probe: taint from argv into dangerous sinks.
importCode.c("/sample/c")

println("=== 1. does argv reach system()? ===")
val src1 = cpg.method.name("main").parameter.name("argv")
val snk1 = cpg.call.name("system").argument
println(snk1.reachableBy(src1).size)

println("=== 2. the actual flows ===")
println(snk1.reachableByFlows(src1).p.mkString("\n"))

println("=== 3. does argv reach strcpy? ===")
val snk2 = cpg.call.name("strcpy").argument
println(snk2.reachableBy(src1).size)

println("=== 4. literal -> sink (should be 0 for a constant) ===")
println(cpg.call.name("system").argument.reachableBy(cpg.literal.code("32")).size)

println("=== 5. parameter of ping_host reaching system ===")
val src5 = cpg.method.name("ping_host").parameter.name("host")
println(cpg.call.name("system").argument.reachableByFlows(src5).p.mkString("\n"))

println("=== 6. does the SAFE variant still flow? ===")
val src6 = cpg.method.name("ping_host_safe").parameter.name("host")
println("flows through sanitize: " + cpg.call.name("system").argument.reachableBy(src6).size)
