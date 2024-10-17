package hongtools.macros.serializable

public abstract class AbstractSerializable <: Derivable {
    public AbstractSerializable(
        let serializeMap: Map<String, String>,
        let ignoreSet: Set<String>
    ) {
    }

    public override func generate(classInfo: ClassInfo): Tokens {
        let className = classInfo.className.token
        let filteredMembers = classInfo.ctorMembers |> filter { member =>
            return !ignoreSet.contains(member.identifier.rawValue)
        } |> collectArrayList

        return quote(
            extend $(className) <: Serializable<$(className)> {
        ) +
        generateSerializeFunc(filteredMembers) +
        generateDeserializeFunc(classInfo.ctorMembers, classInfo.className) +
        quote(}) +
        generateSuppress(classInfo.className)
    }

    public func generateSerializeFunc(
        ctorMembers: Iterable<ClassCtorMember>
    ): Tokens {
        return quote(
            public func serialize(): DataModel {
                DataModelStruct()
        ) +
        (ctorMembers |> map { member =>
            let identifier = member.identifier
            return generateSerializeMember(
                member,
                serializeMap.get(identifier.rawValue) ?? identifier.value
            )
        } |> collectTokens(delimiter: quote(
        ))) + quote(})
    }

    public func generateSerializeMember(
        ctorMember: ClassCtorMember,
        serializeName: String
    ): Tokens {
        let varName = Token(STRING_LITERAL, serializeName)
        return if (isDataModel(ctorMember.typeNode)) {
            quote(
                .add(Field($(varName), $(ctorMember.identifier.token)))
            )
        } else {
            quote(
                .add(field($(varName), $(ctorMember.identifier.token)))
            )
        }
    }

    public func generateDeserializeFunc(
        ctorMembers: Iterable<ClassCtorMember>,
        className: Identifier
    ): Tokens {
        return quote(
            public static func deserialize(
                dm: DataModel
            ): $(className.token) {
                let dms = match (dm) {
                    case d: DataModelStruct => d
                    case _ => throw Exception(
                        "this data is not DataModelStruct"
                    )
                }
                return $(className.token)\(
        ) +
        (ctorMembers |> map { member =>
            let identifier = member.identifier
            return generateDeserializeMember(
                member,
                serializeMap.get(identifier.rawValue) ?? identifier.value
            )
        } |> collectTokens(delimiter: quote(,))) +
        quote(\)})
    }

    public open func generateDeserializeMember(
        ctorMember: ClassCtorMember,
        serializeName: String
    ): Tokens

    private func generateSuppress(className: Identifier): Tokens {
        return quote(
            let _ = { =>
                try {
                    $(className.token).deserialize(DataModelStruct())
                } catch (_: Exception) {}
                return ()
            }()
        )
    }
}