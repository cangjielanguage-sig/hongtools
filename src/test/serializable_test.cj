package hongtools.test

import hongtools.macros.*

import std.unittest.*
import std.unittest.testmacro.*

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
    
}