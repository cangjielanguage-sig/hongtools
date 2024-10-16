package hongtools.macros.serializable

public class NonStrictSerializable <: AbstractSerializable {
    public NonStrictSerializable(
        serializeMap: Map<String, String>,
        ignoreSet: Set<String>
    ) {
        super(serializeMap, ignoreSet)
    }

    public func generateDeserializeMember(
        ctorMember: ClassCtorMember,
        serializeName: String
    ): Tokens {
        let isDataModel = isDataModel(ctorMember.typeNode)
        var result = quote({ =>
        )
        let varName = splitIdentifierName(serializeName)
        result += [
            collectLowerCamelCase,
            collectPascalCamelCase,
            collectSnakeCase
        ] |> map { f =>
            return Token(
                STRING_LITERAL,
                varName |> f
            )
        } |> map { name =>
            return if (isDataModel) {
                quote(
                    match (dms.get($(name))) {
                        case _: DataModelNull => ()
                        case v => return v
                    }
                )
            } else {
                quote(
                    match (dms.get($(name))) {
                        case _: DataModelNull => ()
                        case v => return $(ctorMember.typeNode).deserialize(v)
                    }
                )
            }
        } |> collectTokens(delimiter: quote(
        ))

        result += if (isDataModel) {
            quote(return DataModelNull)
        } else {
            if (ctorMember.isOption) {
                quote(return None<$(ctorMember.unboxedTypeNode)>)
            } else {
                let msg = Token(STRING_LITERAL, "field ${serializeName} is empty")
                quote(throw Exception($(msg)))
            }
        }
        
        result += quote(}())
        return result
    }
}