package hongtools_examples_nameof

import hongtools.macros.*

class CustomClass {
    CustomClass(
        var a: String
    ) {}
    prop p: String {
        get() {
            "p"
        }
    }
}
func f() {}
var v = 1

main() {
    // class name: CustomClass
    println("class name: ${@Nameof(CustomClass)}")
    // member name: a
    println("member name: ${@Nameof(CustomClass.a)}")
    // prop name: p
    println("prop name: ${@Nameof(CustomClass.p)}")
    // func name: f
    println("func name: ${@Nameof(f)}")
    // var name: v
    println("var name: ${@Nameof(v)}")

}