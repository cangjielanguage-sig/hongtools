macro package hongtools.macros

public import serialization.serialization.*
public import encoding.json.*

private func isDataModel(typeNode: TypeNode): Bool {
    match (typeNode) {
        case t: RefType => match (t.identifier.value) {
            case "DataModel" | "DataModelBool" | "DataModelFloat" | "DataModelNull" | "DataModelSeq" | "DataModelString" | "DataModelStruct" => true
            case _ => false
        }
        case _ => false
    }
}

private func genSerializeFunc(
    typeNode: TypeNode,
    identifier: Token,
    serializeName: String
) {
    let varNameStr = Token(
        STRING_LITERAL, 
        serializeName
    )
    let typeUnboxed = if (let Some(prefixType) <- typeNode as PrefixType) {
        prefixType.baseType
    } else {
        typeNode
    }
    if (typeUnboxed |> isDataModel) {
        quote(
            .add(Field($(varNameStr), $(identifier)))
        )
    } else {
        quote(
            .add(field<$(typeNode)>(
                $(varNameStr),
                $(identifier)
            ))
        )
    }
}

private func genDeserializeFunc(
    typeNode: TypeNode,
    deserializeName: String,
    strict: Bool
) {
    let varName = splitIdentifierName(deserializeName)
    let typeUnboxed = if (let Some(prefixType) <- typeNode as PrefixType) {
        prefixType.baseType
    } else {
        typeNode
    }

    let isDataModel = typeUnboxed |> isDataModel

    if (strict) {
        let name = Token(
            STRING_LITERAL,
            deserializeName
        )
        if (isDataModel) {
            // let str = (typeUnboxed as RefType).getOrThrow().identifier.value
            // let debug = Token(STRING_LITERAL, str + "?")
            return quote(
                dms.get($(name))
            )
        }
        if (let Some(_) <- typeNode as PrefixType) {
            quote(
                match(dms.get($(name))) {
                    case _: DataModelNull => None
                    case v => $(typeUnboxed).deserialize(v)
                }
            )
        } else {
            let msg = Token(STRING_LITERAL, "field ${deserializeName} is empty")
            quote(
                match(dms.get($(name))) {
                    case _: DataModelNull => throw Exception($(msg))
                    case v => $(typeUnboxed).deserialize(v)
                }
            )
        }
    } else {
        var result = quote({ =>
        )
        result += [
            collectLowerCamelCase,
            collectPascalCamelCase,
            collectSnakeCase
        ] |> map { f =>
            Token(
                STRING_LITERAL,
                varName |> f
            )
        } |> map { name =>
            if (isDataModel) {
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
                        case v => return $(typeUnboxed).deserialize(v)
                    }
                )
            }
        } |> collectTokens(delimiter: quote(
        ))

        result += if (isDataModel) {
            quote(DataModelNull)
        } else {
            if (let Some(_) <- typeNode as PrefixType) {
                quote(None<$(typeUnboxed)>)
            } else {
                let msg = Token(STRING_LITERAL, "field ${deserializeName} is empty")
                quote(throw Exception($(msg)))
            }
        }
        
        result += quote(}())
        result
    }
}

private func htSerializable(input: Tokens, strict!: Bool): Tokens {
    let classDecl = assertModifyClass(input)
    let classEndPos = classDecl.endPos
    let classMember = ClassMember.classifyMembers(classDecl)

    // 添加接口
    let refTypeOfSerializable = RefType(
        quote(Serializable<$(classDecl.identifier)>)
    )
    
    classDecl.superTypes.append(refTypeOfSerializable)

    // 获取忽略信息
    let ignoreSet = getChildMessages("HTIgnore") |> map { m =>
        m.getString(IGNORE_KEY)
    } |> collectHashSet

    // 获取自定义名称对应关系
    let propertyMap = getChildMessages("HTProperty") |> map { m =>
        let t = m.getString(PROPERTY_KEY).split("\n")
        (t[0], t[1])
    } |> collectHashMap

    // 添加序列化方法
    var quoteOfSerialize = quote(
        public func serialize(): DataModel {
            DataModelStruct()
    )
    quoteOfSerialize += classMember.memberVar |> filter { v =>
        !ignoreSet.contains(v.identifier.value)
    } |> map { v =>
        let varName = removeAllBackquote(v.identifier.value)
        genSerializeFunc(
            v.declType,
            v.identifier,
            propertyMap.get(varName) ?? varName
        )
    } |> collectTokens()
    quoteOfSerialize += classMember.memberVarInPrimaryCtor |> filter { v =>
        !ignoreSet.contains(v.identifier.value)
    } |> map { v =>
        let varName = removeAllBackquote(v.identifier.value)
        genSerializeFunc(
            v.paramType,
            v.identifier,
            propertyMap.get(varName) ?? varName
        )
    } |> collectTokens()
    quoteOfSerialize += quote(})
    classMember.memberFunc.append(FuncDecl(quoteOfSerialize))

    // 添加反序列化方法
    var quoteOfDeserialize = quote(
        public static func deserialize(dm: DataModel): $(
            classDecl.identifier
        ) {
            let dms = match (dm) {
                case d: DataModelStruct => d
                case _ => throw Exception("this data is not DataModelStruct")
            }
        $(classDecl.identifier)\(
    )
    let deserializeMemberVar = classMember.memberVar |> map { v =>
        let varName = removeAllBackquote(v.identifier.value)
        genDeserializeFunc(
            v.declType,
            propertyMap.get(varName) ?? varName,
            strict
        )
    }
    let deserializePrimaryCtorVar = classMember.memberVarInPrimaryCtor |> map { v =>
        let varName = removeAllBackquote(v.identifier.value)
        genDeserializeFunc(
            v.paramType,
            propertyMap.get(varName) ?? varName,
            strict
        )
    }
    quoteOfDeserialize += deserializeMemberVar |> concat(deserializePrimaryCtorVar) |> collectTokens(delimiter: quote(,))
    quoteOfDeserialize += quote(\)})
    classMember.staticMemberFunc.append(FuncDecl(quoteOfDeserialize))

    // 重新构造类
    classDecl.body.decls = classMember.decls()

    deleteTokensBefore(input, classEndPos)

    classDecl.toTokens() + quote(
    ) + input

}

public macro HTSerializable(input: Tokens): Tokens {
    htSerializable(input, strict: true)
}

public macro HTSerializable(attr: Tokens, input: Tokens): Tokens {
    let params = parseParamList(attr)
    let strict = if (let Some(s) <- params.get("strict")) {
        s.toTokens()[0].value == "true"
    } else {
        true
    }
    htSerializable(
        input,
        strict: strict
    )
}