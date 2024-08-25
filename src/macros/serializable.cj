macro package hongtools.macros

public import serialization.serialization.*
public import encoding.json.*

public macro HTSerializable(input: Tokens): Tokens {
    let classDecl = assertModifyClass(input)
    let classEndPos = classDecl.endPos
    let classMember = ClassMember.classifyMembers(classDecl)

    // 添加接口
    let refTypeOfSerializable = RefType(
        quote(Serializable<$(classDecl.identifier)>)
    )
    
    classDecl.superTypes.append(refTypeOfSerializable)

    // 添加序列化方法
    var quoteOfSerialize = quote(
        public func serialize(): DataModel {
            DataModelStruct()
    )

    for (i in classMember.memberVar) {
        quoteOfSerialize += quote(
            .add(field<$(i.declType)>(
                $(buildTokenWithQuotation(removeAllBackquote(i.identifier.value))),
                $(i.identifier)
            ))
        )
    }
    
    for (i in classMember.memberVarInPrimaryCtor) {
        quoteOfSerialize += quote(
            .add(field<$(i.paramType)>(
                $(buildTokenWithQuotation(removeAllBackquote(i.identifier.value))),
                $(i.identifier)
            ))
        )
    }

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
    
    var firstDot = true
    for (i in classMember.memberVar) {
        if (firstDot) {
            firstDot = false
        } else {
            quoteOfDeserialize += quote(,)
        }
        quoteOfDeserialize += quote(
            $(i.declType).deserialize(dms.get($(
                buildTokenWithQuotation(removeAllBackquote(i.identifier.value))
            )))
        )
    }

    for (i in classMember.memberVarInPrimaryCtor) {
        if (firstDot) {
            firstDot = false
        } else {
            quoteOfDeserialize += quote(,)
        }
        quoteOfDeserialize += quote(
            $(i.paramType).deserialize(dms.get($(
                buildTokenWithQuotation(removeAllBackquote(i.identifier.value))
            )))
        )
    }

    quoteOfDeserialize += quote(\)})
    
    classMember.staticMemberFunc.append(FuncDecl(quoteOfDeserialize))

    // 重新构造类
    classDecl.body.decls = classMember.decls()

    deleteTokensBefore(input, classEndPos)

    classDecl.toTokens() + quote(
    ) + input
}