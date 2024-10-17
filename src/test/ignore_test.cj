package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTSerializable
private class DataClass {
    public let memberB: Int
    @HTIgnore public let memberA: Int
    public DataClass(
        memberA: Int,
        memberB: Int,
        @HTIgnore public let password: String
    ) {
        this.memberA = memberA
        this.memberB = memberB
    }
}

@Test
class IgnoreTest {
    @TestCase
    func serialize_success() {
        let dms = (DataClass(
            1,
            2,
            "password"
        ).serialize() as DataModelStruct).getOrThrow()

        @Assert(Option<Int>.deserialize(dms.get("memberA")), None)
        @Assert(Int.deserialize(dms.get("memberB")), 2)
        @Assert(Option<String>.deserialize(dms.get("password")), None)
    }

}