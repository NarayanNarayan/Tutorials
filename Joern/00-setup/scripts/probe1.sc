// First probe: import the C sample and run basic structural queries.
importCode.c("/sample/c")

println("=== methods ===")
println(cpg.method.name.l)

println("=== calls (first 15) ===")
println(cpg.call.name.dedup.l.take(15))

println("=== literals ===")
println(cpg.literal.code.l.take(10))

println("=== parameters of greet ===")
println(cpg.method.name("greet").parameter.name.l)

println("=== files ===")
println(cpg.file.name.l)

println("=== callers of strcpy ===")
println(cpg.call.name("strcpy").method.name.l)
