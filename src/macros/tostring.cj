macro package hongtools.macros

public macro HTToString(input: Tokens): Tokens {
    let classDecl = assertModifyClass(input)
    let classEndPos = classDecl.endPos

    let classMember = ClassMember.classifyMembers(classDecl)

    // 添加接口
    let refTypeOfToString = RefType(quote(ToString))

    classDecl.superTypes.append(refTypeOfToString)

    // 添加方法
    var quoteOfToString = quote(
        public func toString(): String {
            let builder = StringBuilder()
            builder.append( $(buildTokenWithQuotation(classDecl.identifier.value)) )
            builder.append("{")
        ) // 注:务必在quote中添加换行 此处默认换行都在每条语句最后

    var firstField = true
    for (i in classMember.memberVar) {
        if (firstField) {
            firstField = false
        } else {
            quoteOfToString += quote(builder.append(", ")
            )
        }

        let str = "${i.identifier.value}=\${${i.identifier.value}}"
        quoteOfToString += quote(builder.append( $(buildTokenWithQuotation(str) ))
        )
    }

    for (i in classMember.memberVarInPrimaryCtor) {
        if (firstField) {
            firstField = false
        } else {
            quoteOfToString += quote(builder.append(", ")
            )
        }

        let str = "${i.identifier.value}=\${${i.identifier.value}}"
        quoteOfToString += quote(builder.append( $(buildTokenWithQuotation(str) ))
        )
    }

    quoteOfToString += quote(builder.append("}")
    )

    quoteOfToString += quote(return builder.toString() 
    })

    classMember.staticMemberFunc.append(FuncDecl(quoteOfToString))

    // 重新构造类
    classDecl.body.decls = classMember.decls()

    deleteTokensBefore(input, classEndPos)

    classDecl.toTokens() + quote(
    ) + input
}
