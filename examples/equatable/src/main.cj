package hongtools_examples_equatable

import hongtools.macros.*

@HTEquatable
class CustomClass {
    CustomClass(
        var a: String,
        let b: Int
    ) {}
}

main() {
    // true
    println(CustomClass("114", 514) == CustomClass("114", 514))
    // false
    println(CustomClass("114", 514) != CustomClass("114", 514))
    // false
    println(CustomClass("114", 514) == CustomClass("114", 1919810))
    // true
    println(CustomClass("114", 514) != CustomClass("114", 1919810))
}