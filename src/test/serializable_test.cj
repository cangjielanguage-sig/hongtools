package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTSerializable
private class DataClass {
    public let memberB: Int
    public let memberA: Int
    public DataClass(
        memberA: Int,
        memberB: Int,
        public let number: Int,
        public var string: String,
        public let option: ?String,
        public let optionOfOption: ??String,
        public let `type`: String,
        public let dataModel: DataModel
    ) {
        this.memberA = memberA
        this.memberB = memberB
    }
}

@HTSerializable[strict = false]
private class NonStrictDataClass {
    public NonStrictDataClass(
        public let nonStrictMember: String
    ) {}
}

@Test
class SerializableTest {
    @TestCase
    func serialize_success() {
        let dms = (DataClass(
            1,
            2,
            3,
            "test",
            "nullable",
            "nullableOfNullable",
            "keyword",
            DataModelString("any type")
        ).serialize() as DataModelStruct).getOrThrow()

        @Assert(Int.deserialize(dms.get("memberA")), 1)
        @Assert(Int.deserialize(dms.get("memberB")), 2)
        @Assert(Int.deserialize(dms.get("number")), 3)
        @Assert(String.deserialize(dms.get("string")), "test")
        @Assert(Option<String>.deserialize(dms.get("option")), "nullable")
        @Assert(Option<Option<String>>.deserialize(
            dms.get("optionOfOption")), "nullableOfNullable")
        @Assert(String.deserialize(dms.get("type")), "keyword")
        @Assert(String.deserialize(dms.get("dataModel")), "any type")
    }

    @TestCase
    func serialize_option() {
        let dms = (DataClass(
            1,
            2,
            3,
            "test",
            None,
            None,
            "keyword",
            DataModelString("any type")
        ).serialize() as DataModelStruct).getOrThrow()

        @Assert(Int.deserialize(dms.get("memberA")), 1)
        @Assert(Int.deserialize(dms.get("memberB")), 2)
        @Assert(Int.deserialize(dms.get("number")), 3)
        @Assert(String.deserialize(dms.get("string")), "test")
        @Assert(Option<String>.deserialize(dms.get("option")), None)
        @Assert(Option<Option<String>>.deserialize(
            dms.get("optionOfOption")), None)
        @Assert(String.deserialize(dms.get("type")), "keyword")
        @Assert(String.deserialize(dms.get("dataModel")), "any type")
    }
    
    @TestCase
    func deserialize_success() {
        let dataClass = fromJson<DataClass>("""
            {
                "memberA": 1,
                "memberB": 2,
                "number": 3,
                "string": "test",
                "option": "nullable",
                "optionOfOption": "nullableOfNullable",
                "type": "keyword",
                "dataModel": "any type"
            }
        """)
        @Assert(dataClass.memberA, 1)
        @Assert(dataClass.memberB, 2)
        @Assert(dataClass.number, 3)
        @Assert(dataClass.string, "test")
        @Assert(dataClass.option, "nullable")
        @Assert(dataClass.optionOfOption, "nullableOfNullable")
        @Assert(dataClass.`type`, "keyword")
        @Assert(String.deserialize(dataClass.dataModel), "any type")
    }

    @TestCase
    func deserialize_option() {
        let dataClass = fromJson<DataClass>("""
            {
                "memberA": 1,
                "memberB": 2,
                "number": 3,
                "string": "test",
                "optionOfOption": null,
                "type": "keyword",
                "dataModel": "any type"
            }
        """)
        @Assert(dataClass.memberA, 1)
        @Assert(dataClass.memberB, 2)
        @Assert(dataClass.number, 3)
        @Assert(dataClass.string, "test")
        @Assert(dataClass.option, None)
        @Assert(dataClass.optionOfOption, None)
        @Assert(dataClass.`type`, "keyword")
        @Assert(String.deserialize(dataClass.dataModel), "any type")
    }

    @TestCase
    func deserialize_nonstrict() {
        @Assert(fromJson<NonStrictDataClass>("""
            {
                "nonStrictMember": "lowerCamel"
            }
        """).nonStrictMember, "lowerCamel")

        @Assert(fromJson<NonStrictDataClass>("""
            {
                "NonStrictMember": "PascalCamel"
            }
        """).nonStrictMember, "PascalCamel")

        @Assert(fromJson<NonStrictDataClass>("""
            {
                "non_strict_member": "snake_case"
            }
        """).nonStrictMember, "snake_case")
    }

    @TestCase
    func deserialize_missingFields() {
        @AssertThrows(fromJson<DataClass>("""
            {
                "memberB": 2,
                "number": 3,
                "string": "test",
                "option": "nullable",
                "optionOfOption": "nullableOfNullable",
                "type": "keyword",
                "dataModel": "any type"
            }
        """))
    }

}