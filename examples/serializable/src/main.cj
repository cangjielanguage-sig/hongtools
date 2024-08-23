package hongtools_examples_serializable

import hongtools.macros.*
import encoding.json.*

@HTSerializable
class CustomClass {
    CustomClass(
        var a: String,
        let b: Int
    ) {}
}

main() {
    let obj = CustomClass("test", 114)
    let json = obj.serialize().toJson().toJsonString()
    // serialized json: {
    //   "a": "test",
    //   "b": 114
    // }
    println("serialized json: ${json}")
    let dm = DataModel.fromJson(JsonValue.fromStr(json))
    let deserializedObj = CustomClass.deserialize(dm)
    // deserialized obj:
    //     a = test
    //     b = 114
    println("deserialized obj:")
    println("    a = ${deserializedObj.a}")
    println("    b = ${deserializedObj.b}")
}