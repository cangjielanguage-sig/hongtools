package hongtools.test

import std.unittest.testmacro.*
import hongtools.macros.*

@HTSerializable
class A {
    private let a: Int64
    
    A (
        _a: Int64,
        private let b: Int64
    ) {
        this.a = _a
    }
}

@HTSerializable
class B {
    B (
        private let a: A,
        private let b: Int64
    ) {}
}

@HTSerializable
class SerializableWithOption {
    SerializableWithOption(
        let a: String,
        var b: ?Int
    ) {}
}

@HTSerializable
class `type` {
    `type`(
        public let `const`: Int64,
        public let `let`: Int64,
        public let `var`: Int64
    ){}
}

@HTSerializable
class Type {
    Type(
        public let `const`: Int64,
        public let `let`: Int64,
        public let `var`: Int64,
        public let aaa: Int64
    ){}
}

@HTSerializable
class ComplexClass {
    private let a: Int64
    ComplexClass(
        _a: Int64,
        private let b: Int64
    ) {
        this.a = _a
    }
}

@HTSerializable
class SerializableWithIgnore {
    @HTIgnore public let a: Int
    public var b: String
    SerializableWithIgnore(
        a: Int,
        b: String,
        @HTIgnore public var c: ?Int,
        public let d: ?Int
    ) {
        this.a = a
        this.b = b
    }
}

@HTSerializable
class SerializableWithProperty {
    @HTProperty[b] public let a: Int
    SerializableWithProperty(
        a: Int,
        @HTProperty[a] public var b: Int
    ) {
        this.a = a
    }
}

@HTSerializable[strict = false]
class NonStrictSerializable {
    NonStrictSerializable(
        public let hello: Int,
        public let helloWorld: Int,
        public var helloHongtools: ?Int,
        public var helloWorldHongtools: ?Int
    ) {}
}

@HTSerializable
class SerializableWithDataModel {
    SerializableWithDataModel(
        public let dataModel: DataModel
    ) {}
}

extend String {
    public func removeAllBlank(): String {
        let builder = StringBuilder()
        for (i in this.toString()) {
            if (Rune(i) != r'\n' && Rune(i) != r' ') {
                builder.append(Rune(i))
            }
        }
        return builder.toString()
    }
}

@Test
class TestSerializable {

    @TestCase
    func normalJson() {
        let jsonStr = """
            {
              "a": 1,
              "b": 1
            }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)

        let result = ComplexClass.deserialize(dataModel)
        let newDataModel = result.serialize()

        @Assert(
            jsonStr.removeAllBlank(),
            newDataModel.toJson().toJsonString().removeAllBlank()
        )
    }
    
    @TestCase
    func normalJson2() {
        let jsonStr = """
            {
              "a": 1,
              "b": 1
            }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)

        let result = A.deserialize(dataModel)
        let newDataModel = result.serialize()

        @Assert(
            jsonStr.removeAllBlank(),
            newDataModel.toJson().toJsonString().removeAllBlank()
        )
    }

    @TestCase
    func nestedJson() {
        let jsonStr = """
            {
              "a": {
                "a": 1,
                "b": 1
              },
              "b": 1
            }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)

        let result = B.deserialize(dataModel)
        let newDataModel = result.serialize()

        @Assert(
            jsonStr.removeAllBlank(),
            newDataModel.toJson().toJsonString().removeAllBlank()
        )
    }

    @TestCase
    func backquoteJson() {
        let jsonStr = """
        {
            "const":111,
            "let":222,
            "var":333
        }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)

        let result = `type`.deserialize(dataModel)
        let newDataModel = result.serialize()

        @Assert(
            jsonStr.removeAllBlank(),
            newDataModel.toJson().toJsonString().removeAllBlank()
        )
    }

    @TestCase
    func nestedBackquoteJson() {
        let jsonStr = """
        {
            "const":111,
            "let":222,
            "var":333,
            "aaa":444
        }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)

        let result = Type.deserialize(dataModel)
        let newDataModel = result.serialize()

        @Assert(
            jsonStr.removeAllBlank(),
            newDataModel.toJson().toJsonString().removeAllBlank()
        )
    }

    @TestCase
    func serialize_withSomeOption() {
        let jsonStr = """
        {
            "a": "aaa",
            "b": 1
        }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)
        let r = SerializableWithOption.deserialize(dataModel)
        @Assert(r.a, "aaa")
        @Assert(r.b, 1)
    }

    @TestCase
    func serialize_withNoneOption_notExists() {
        let jsonStr = """
        {
            "a": "aaa"
        }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)
        let r = SerializableWithOption.deserialize(dataModel)
        @Assert(r.a, "aaa")
        @Assert(r.b.isNone())
    }

    @TestCase
    func serialize_withNoneOption_exists() {
        let jsonStr = """
        {
            "a": "aaa",
            "b": null
        }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)
        let r = SerializableWithOption.deserialize(dataModel)
        @Assert(r.a, "aaa")
        @Assert(r.b.isNone())
    }

    @TestCase
    func seralize_withIgnore() {
        let r = SerializableWithIgnore(1, "b", 3, 4)
        @Assert(r.a, 1)
        @Assert(r.b, "b")
        @Assert(r.c, 3)
        @Assert(r.d, 4)
        
        let dms = (r.serialize() as DataModelStruct).getOrThrow()
        @AssertThrows[DataModelException](Int.deserialize(dms.get("a")))
        @Assert(String.deserialize(dms.get("b")), "b")
        @Assert(Option<Int>.deserialize(dms.get("c")).isNone())
        @Assert(Int.deserialize(dms.get("d")), 4)
    }

    @TestCase
    func serialize_withProperty() {
        let r = SerializableWithProperty(1, 2)
        @Assert(r.a, 1)
        @Assert(r.b, 2)

        let dms = (r.serialize() as DataModelStruct).getOrThrow()
        @Assert(Int.deserialize(dms.get("b")), 1)
        @Assert(Int.deserialize(dms.get("a")), 2)
    }

    @TestCase
    func deserialize_withProperty() {
        let jsonStr = """
        {
            "a": 2,
            "b": 1
        }
        """

        let jsonValue = JsonValue.fromStr(jsonStr)
        let dataModel = DataModel.fromJson(jsonValue)
        let r = SerializableWithProperty.deserialize(dataModel)
        @Assert(r.a, 1)
        @Assert(r.b, 2)
    }

    @TestCase
    func deserialize_nonStrict() {
        let lowerCamelCase = deserializeJson<NonStrictSerializable>("""
            {
                "hello": 1,
                "helloWorld": 2,
                "helloHongtools": 3
            }
        """)
        @Assert(lowerCamelCase.hello, 1)
        @Assert(lowerCamelCase.helloWorld, 2)
        @Assert(lowerCamelCase.helloHongtools, 3)
        @Assert(lowerCamelCase.helloWorldHongtools.isNone())

        let pascalCase = deserializeJson<NonStrictSerializable>("""
            {
                "Hello": 1,
                "HelloWorld": 2,
                "HelloHongtools": 3
            }
        """)
        @Assert(pascalCase.hello, 1)
        @Assert(pascalCase.helloWorld, 2)
        @Assert(pascalCase.helloHongtools, 3)
        @Assert(pascalCase.helloWorldHongtools.isNone())

        let snakeCase = deserializeJson<NonStrictSerializable>("""
            {
                "hello": 1,
                "hello_world": 2,
                "hello_hongtools": 3
            }
        """)
        @Assert(snakeCase.hello, 1)
        @Assert(snakeCase.helloWorld, 2)
        @Assert(snakeCase.helloHongtools, 3)
        @Assert(snakeCase.helloWorldHongtools.isNone())

        @AssertThrows({
            deserializeJson<NonStrictSerializable>("""
                {
                    "hello": 1,
                    "helloworld": 2
                }
            """)
        })
    }

    @TestCase
    func serialize_withDataModel() {
        let r = SerializableWithDataModel("test".serialize())
        let dms = (r.serialize() as DataModelStruct).getOrThrow()
        @Assert(String.deserialize(dms.get("dataModel")), "test")
    }

    @TestCase
    func deserialize_withDataModel() {
        let jsonStr = """
        {
            "dataModel": 114
        }
        """

        let r = deserializeJson<SerializableWithDataModel>(jsonStr)
        @Assert(Int.deserialize(r.dataModel), 114)
    }
}

private func deserializeJson<T>(json: String): T where T <: Serializable<T> {
    json |> JsonValue.fromStr |> DataModel.fromJson |> T.deserialize
}