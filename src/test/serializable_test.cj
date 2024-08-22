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

}