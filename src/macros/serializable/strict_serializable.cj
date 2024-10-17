package hongtools.macros.serializable

public class StrictSerializable <: AbstractSerializable {
    public StrictSerializable(
        serializeMap: Map<String, String>,
        ignoreSet: Set<String>
    ) {
        super(serializeMap, ignoreSet)
    }

    public func generateDeserializeMember(
        ctorMember: ClassCtorMember,
        serializeName: String
    ): Tokens {
        let name = Token(
            STRING_LITERAL,
            serializeName
        )
        if (isDataModel(ctorMember.typeNode)) {
            return quote(
                dms.get($(name))
            )
        }

        return quote(
            $(ctorMember.typeNode).deserialize(dms.get($(name)))
        )
    }
}