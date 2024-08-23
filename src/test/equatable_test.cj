package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTEquatable
class EqualClassA {
    EqualClassA(
        private let a: Int64,
        private let b: String,
        private let c: Float64
    ) {}
}

@HTEquatable
class ComplexClass1 {
    private let a: Int64
    ComplexClass1(
        _a: Int64,
        private let b: Int64
    ) {
        this.a = _a
    }
}

@HTEquatable
class EqualClassB {
    EqualClassB(
        private let a: EqualClassA,
        private let b: String,
        private let c: Float64
    ) {}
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
    func normalEqual2() {
        let a = ComplexClass1(1, 2)
        let b = ComplexClass1(1, 2)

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

    @TestCase
    func notEqual() {
        let a = EqualClassA(1, "1", 1.0)
        let b = EqualClassA(2, "1", 1.0)

        @Assert(
            a != b,
            true
        )
    }

    @TestCase
    func nestedNotEqual() {
        let a = EqualClassB(EqualClassA(2, "1", 1.0), "1", 1.0)
        let b = EqualClassB(EqualClassA(1, "1", 1.0), "1", 1.0)

        @Assert(
            a != b,
            true
        )
    }
}
