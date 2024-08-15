package fluent_cj_macros.test

import fluent_cj_macros.Nameof

import std.unittest.*
import std.unittest.testmacro.*

@Test
class TestNameof {

    @TestCase
    func nameof_var() {
        let a = 0
        @Assert(@Nameof(a), "a")
        let _ = a
    }

}