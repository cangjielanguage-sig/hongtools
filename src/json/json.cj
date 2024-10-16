package hongtools.json

public import encoding.json.*
public import serialization.serialization.*

public func fromJson<T>(json: String): T where T <: Serializable<T> {
    return json |> JsonString.fromStr |> DataModel.fromJson |> T.deserialize
}

public func toJson<T>(data: T): String where T <: Serializable<T> {
    return data.serialize().toJson().toJsonString()
}