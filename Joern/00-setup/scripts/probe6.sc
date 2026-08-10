importCode.c("/sample/c")

println("=== node types ===")
println("methods:    " + cpg.method.size)
println("calls:      " + cpg.call.size)
println("literals:   " + cpg.literal.size)
println("identifiers:" + cpg.identifier.size)
println("locals:     " + cpg.local.size)
println("params:     " + cpg.parameter.size)
println("ctrl struct:" + cpg.controlStructure.size)
println("typeDecl:   " + cpg.typeDecl.size)

println("=== regex + filter ===")
println(cpg.call.name("str.*").name.dedup.l)
println(cpg.method.filter(_.lineNumber.getOrElse(0) > 50).name.l)

println("=== traversals ===")
println("callers of strcpy: " + cpg.call.name("strcpy").method.name.l)
println("callees of main:   " + cpg.method.name("main").call.name.dedup.l)
println("ast children of greet: " + cpg.method.name("greet").ast.label.dedup.l)

println("=== control structures ===")
println(cpg.controlStructure.controlStructureType.dedup.l)
println(cpg.method.name("read_entry_checked").controlStructure.code.l)

println("=== control flow ===")
println("controlledBy: " + cpg.method.name("read_entry_checked").ast.isReturn.controlledBy.code.l.take(3))

println("=== map to tuples ===")
println(cpg.call.name("system").map(c => (c.name, c.lineNumber.getOrElse(0))).l)

println("=== location ===")
println(cpg.call.name("strcpy").location.map(l => l.filename + ":" + l.lineNumber.getOrElse(0)).l)
