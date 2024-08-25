package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTToString
class ToStringClassA {
    private let a: Int64

    ToStringClassA(
        _a: Int64,
        private let b: Int64
    ){
        this.a = _a
    }
}

@HTToString
class ToStringClassB {
    private let a: Int64

    ToStringClassB(
        _a: Int64,
        private let b: Int64,
        private let c: ToStringClassA
    ){
        this.a = _a
    }
}


@Test
class TestToString { 
    @TestCase
    func normalToString() {
        let expectedStr = "ToStringClassA{a=10, b=20}"

        let testInstance = ToStringClassA(10,20)

        @Assert(
            expectedStr,
            testInstance.toString()
        )
    }

    @TestCase
    func nestedToString() {
        let expectedStr = "ToStringClassB{a=10, b=20, c=ToStringClassA{a=10, b=20}}"

        let testInstance = ToStringClassB(10,20,ToStringClassA(10,20))

        @Assert(
            expectedStr,
            testInstance.toString()
        )
    }
}