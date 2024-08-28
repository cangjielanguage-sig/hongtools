macro package hongtools.macros

public import serialization.serialization.*
public import encoding.json.*

private func genSerializeFunc(typeNode: TypeNode, identifier: Token) {
    let varNameStr = Token(
        STRING_LITERAL, 
        removeAllBackquote(identifier.value)
    )
    quote(
        .add(field<$(typeNode)>(
            $(varNameStr),
            $(identifier)
        ))
    )
}

private func genDeserializeFunc(typeNode: TypeNode, identifier: Token) {
    let varNameStr = Token(
        STRING_LITERAL, 
        removeAllBackquote(identifier.value)
    )
    if (let Some(prefixType) <- typeNode as PrefixType) {
        quote(
            try {
                $(prefixType.baseType).deserialize(dms.get(
                    $(varNameStr)
                ))
            } catch (_) {
                None
            }
        )
    } else {
        quote(
            $(typeNode).deserialize(dms.get(
                $(varNameStr)
            ))
        )
    }
}

public macro HTSerializable(input: Tokens): Tokens {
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

    // 添加序列化方法
    var quoteOfSerialize = quote(
        public func serialize(): DataModel {
            DataModelStruct()
    )
    quoteOfSerialize += classMember.memberVar |> filter { v =>
        !ignoreSet.contains(v.identifier.value)
    } |> map { v =>
        genSerializeFunc(v.declType, v.identifier)
    } |> collectTokens()
    quoteOfSerialize += classMember.memberVarInPrimaryCtor |> filter { v =>
        !ignoreSet.contains(v.identifier.value)
    } |> map { v =>
        genSerializeFunc(v.paramType, v.identifier)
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
        genDeserializeFunc(v.declType, v.identifier)
    }
    let deserializePrimaryCtorVar = classMember.memberVarInPrimaryCtor |> map { v =>
        genDeserializeFunc(v.paramType, v.identifier)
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