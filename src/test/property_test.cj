package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTSerializable
private class DataClass {
    public let memberB: Int
    @HTProperty[memberC] public let memberA: Int
    public DataClass(
        memberA: Int,
        memberB: Int,
        @HTProperty[type] public let dataType: String
    ) {
        this.memberA = memberA
        this.memberB = memberB
    }
}

@Test
class PropertyTest {
    @TestCase
    func serialize_success() {
        let dms = (DataClass(
            1,
            2,
            "alias"
        ).serialize() as DataModelStruct).getOrThrow()

        @Assert(Option<Int>.deserialize(dms.get("memberA")), None)
        @Assert(Int.deserialize(dms.get("memberB")), 2)
        @Assert(Int.deserialize(dms.get("memberC")), 1)
        @Assert(Option<String>.deserialize(dms.get("dataType")), None)
        @Assert(String.deserialize(dms.get("type")), "alias")
    }

      
    @TestCase
    func deserialize_success() {
        let dataClass = fromJson<DataClass>("""
            {
                "memberC": 1,
                "memberB": 2,
                "type": "alias"
            }
        """)
        @Assert(dataClass.memberA, 1)
        @Assert(dataClass.memberB, 2)
        @Assert(dataClass.dataType, "alias")
    }
}