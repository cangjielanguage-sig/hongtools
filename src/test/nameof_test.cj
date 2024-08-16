package hongtools.test

import hongtools.Nameof

import std.unittest.*
import std.unittest.testmacro.*

class MyClass {
    public MyClass(
        var v: String
    ) {}
}

@Test
class TestNameof {

    @TestCase
    func nameof_var() {
        let a = 0
        @Assert(@Nameof(a), "a")
        let _ = a
    }

    @TestCase
    func nameof_objectProp() {
        let obj = MyClass("1")
        @Assert(@Nameof(obj.v), "v")
        let _ = obj
    }

    @TestCase
    func nameof_classProp() {
        @Assert(@Nameof(MyClass.v), "v")
    }

}