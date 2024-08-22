package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTHashable
class HashClassA {
    private let d: Int32

    HashClassA(
        _d: Int32,
        private let a: Int64,
        private let b: String,
        private let c: Float64
    ) {
        this.d = _d
    }
}

@HTHashable
class HashClassB {
    private let d: HashClassA

    HashClassB(
        _d: HashClassA,
        private let a: Int64,
        private let b: String,
        private let c: Float64
    ) {
        this.d = _d
    }
}

@HTHashable
class HashClassC {

}

@Test
class TestHashable {
    @TestCase
    func normalHash() {
        let a = HashClassA(1, 1, "1", 1.0)
        let b = HashClassA(1, 1, "1", 1.0)

        println(a.hashCode())

        @Assert(
            a.hashCode(),
            b.hashCode()
        )
    }

    @TestCase
    func nestedHash() {
        let a = HashClassB(HashClassA(1, 1, "1", 1.0), 1, "1", 1.0)
        let b = HashClassB(HashClassA(1, 1, "1", 1.0), 1, "1", 1.0)

        @Assert(
            a.hashCode(),
            b.hashCode()
        )
    }

    @TestCase
    func nestedHashNotEqual() {
        let a = HashClassB(HashClassA(1, 1, "1", 1.0), 1, "1", 1.0)
        let b = HashClassB(HashClassA(2, 1, "1", 1.0), 1, "1", 1.0)

        @Assert(
            a.hashCode() != b.hashCode(),
            true
        )
    }

    @TestCase
    func hashZero() {
        let a = HashClassC()

        @Assert(
            a.hashCode(),
            0
        )
    }
}
