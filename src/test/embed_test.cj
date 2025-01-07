package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@Test
class EmbedStringTest {
    // 本用例会导致引用方无法通过单元测试
    // @TestCase
    // func embedString_noModuleName() {
    //     let str = @EmbedString("src/test/res/embed_string.txt")
    //     @Assert(str, "test string")
    // }
    
    @TestCase
    func embedString_moduleName() {
        let str = @EmbedString["hongtools"]("src/test/res/embed_string.txt")
        @Assert(str, "test string")
    }
}

@Test
class EmbedBytesTest {
    // 本用例会导致引用方无法通过单元测试
    // @TestCase
    // func embedBytes_noModuleName() {
    //     let bytes = @EmbedBytes("src/test/res/embed_bin")
    //     @Assert(bytes, [0x11, 0x45, 0x14, 0x19, 0x19, 0x81, 0x0])
    // }

    @TestCase
    func embedBytes_moduleName() {
        let bytes = @EmbedBytes["hongtools"]("src/test/res/embed_bin")
        @Assert(bytes, [0x11, 0x45, 0x14, 0x19, 0x19, 0x81, 0x0])
    }
}