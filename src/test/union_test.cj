package hongtools.test

import hongtools.macros.*

@HTBuilder
@HTSerializable
@HTHashable
@HTEquatable
@HTToString
class UnionClassA {
    UnionClassA(
        let a: String,
        var b: Int
    ) {}
}
@HTToString
@HTEquatable
@HTHashable
@HTSerializable
@HTBuilder
class UnionClassB {
    UnionClassB(
        let a: String,
        var b: Int
    ) {}
}

@Test
func union() {

}

