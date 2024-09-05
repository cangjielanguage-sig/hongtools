package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTBuilder
@HTSerializable
@HTHashable
@HTEquatable
@HTToString
class UnionClassA {
    UnionClassA(
        let a: String,
        var b: ?Int,
        let `let`: ???Int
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
        var b: ?Int,
        let `let`: ???Int
    ) {}
}

@Test
class UnionTest {
    @TestCase
    func forward() {
        let a1 = UnionClassA.builder().a("aaa").build()
        let newA1 = UnionClassA.deserialize(a1.serialize())
        @Assert(a1.a, "aaa")
        @Assert(a1.b.isNone())
        @Assert(a1.`let`.isNone())
        @Assert(a1 == a1)
        @Assert(a1 != a1, false)
        @Assert(a1.hashCode(), 3806204625801823286)
        @Assert(a1 == newA1)

        let a2 = UnionClassA.builder().a("aaa").b(1).build()
        let newA2 = UnionClassA.deserialize(a2.serialize())
        @Assert(a2.a, "aaa")
        @Assert(a2.b, 1)
        @Assert(a2.`let`.isNone())
        @Assert(a2 == a2)
        @Assert(a2 != a2, false)
        @Assert(a2.hashCode(), 3806204625801823351)
        @Assert(a2 == newA2)

        let a3 = UnionClassA.builder().a("aaa").b(1).`let`(514).build()
        let newA3 = UnionClassA.deserialize(a3.serialize())
        @Assert(a3.a, "aaa")
        @Assert(a3.b, 1)
        @Assert(a3.`let`, 514)
        @Assert(a3 == a3)
        @Assert(a3 != a3, false)
        @Assert(a3.hashCode(), 3806204625801823861)
        @Assert(a3 == newA3)
    }

    @TestCase
    func backward() {
        let b1 = UnionClassB.builder().a("aaa").build()
        let newB1 = UnionClassB.deserialize(b1.serialize())
        @Assert(b1.a, "aaa")
        @Assert(b1.b.isNone())
        @Assert(b1.`let`.isNone())
        @Assert(b1 == b1)
        @Assert(b1 != b1, false)
        @Assert(b1.hashCode(), 3806204625801823286)
        @Assert(b1 == newB1)

        let b2 = UnionClassB.builder().a("aaa").b(1).build()
        let newB2 = UnionClassB.deserialize(b2.serialize())
        @Assert(b2.a, "aaa")
        @Assert(b2.b, 1)
        @Assert(b2.`let`.isNone())
        @Assert(b2 == b2)
        @Assert(b2 != b2, false)
        @Assert(b2.hashCode(), 3806204625801823351)
        @Assert(b2 == newB2)

        let b3 = UnionClassB.builder().a("aaa").b(1).`let`(514).build()
        let newB3 = UnionClassB.deserialize(b3.serialize())
        @Assert(b3.a, "aaa")
        @Assert(b3.b, 1)
        @Assert(b3.`let`, 514)
        @Assert(b3 == b3)
        @Assert(b3 != b3, false)
        @Assert(b3.hashCode(), 3806204625801823861)
        @Assert(b3 == newB3)
    }
}

