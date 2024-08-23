package hongtools_examples_hashable

import hongtools.macros.*

@HTHashable
class CustomClass {
    CustomClass(
        var a: String,
        let b: Int
    ) {}
}

main() {
    // -6942042951886088022
    println(CustomClass("114", 514).hashCode())
}