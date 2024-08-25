package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTBuilder
class BuilderClassA {
    BuilderClassA(
        let a: String,
        var b: Int,
        var c: ?String
    ) {}
}

@HTBuilder
class BuilderClassEmpty {
}

@Test
class TestBuilder {
    @TestCase
    func builder_valid() {
        let t = BuilderClassA.builder().a("a").b(114).c("c").build()
        @Assert(t.a, "a")
        @Assert(t.b, 114)
        @Assert(t.c, "c")
    }

    @TestCase
    func builder_optionalParam() {
        let t = BuilderClassA.builder().a("a").b(114).build()
        @Assert(t.a, "a")
        @Assert(t.b, 114)
        @Assert(t.c.isNone())
    }

    @TestCase
    func builder_emptyClass() {
        BuilderClassEmpty.builder().build()
    }
}