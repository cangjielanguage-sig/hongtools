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
class BuilderClassB {
    let a: String
    var b: ?Int

    BuilderClassB(
        a: String,
        b: ?Int,
        let c: Int
    ) {
        this.a = a
        this.b = b
    }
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
    func builder_regularParams() {
        let t = BuilderClassB.builder().a("aaa").b(514).c(1919).build()
        @Assert(t.a, "aaa")
        @Assert(t.b, 514)
        @Assert(t.c, 1919)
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