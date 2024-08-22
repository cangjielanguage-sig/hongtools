package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTEquals
class EqualClassA {
    EqualClassA(
        private let a: Int64,
        private let b: String,
        private let c: Float64
    ){}
}

@HTEquals
class EqualClassB {
    EqualClassB(
        private let a: EqualClassA,
        private let b: String,
        private let c: Float64
    ){}
}

@Test
class TestEquals {
    @TestCase
    func normalEqual() {
        let a = EqualClassA(1, "1", 1.0)
        let b = EqualClassA(1, "1", 1.0)

        @Assert(
            a == b,
            true
        )
    }

    @TestCase
    func nestedEqual() {
        let a = EqualClassB(EqualClassA(1, "1", 1.0), "1", 1.0)
        let b = EqualClassB(EqualClassA(1, "1", 1.0), "1", 1.0)

        @Assert(
            a == b,
            true
        )
    }
}