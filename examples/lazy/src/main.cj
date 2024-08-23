package hongtools_examples_lazy

import hongtools.macros.*

func getC() {
    "c"
}

class CustomClass {
    // 默认线程安全
    @Lazy[factory = { => 1}] var a: Int
    @Lazy[factory = { => "b"}, threadSafe = false] var b: String
    @Lazy[factory = getC] static var c: String
}

main() {
    let c = CustomClass()
    // 1
    println(c.a)
    // b
    println(c.b)
    // c
    println(CustomClass.c)
}