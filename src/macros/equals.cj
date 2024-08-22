macro package hongtools.macros

import std.ast.*

public macro HTEquals(input: Tokens): Tokens {
    let classDecl = assertModifyClass(input)

    let classMember = ClassMember.classifyMembers(classDecl)
    
    // 添加接口
    let refTypeOfEqual = RefType(
        quote(Equal<$(classDecl.identifier)>)
    )
    
    classDecl.superTypes.append(refTypeOfEqual)

    // 添加方法
    var quoteOfEqual = quote(
        public operator func ==(rhs: $(classDecl.identifier)): Bool {
            return 
    )

    var firstMember = true

    for (i in classMember.memberVar) {
        if (firstMember) {
            firstMember = false
        } else {
            quoteOfEqual += quote(&&)
        }
        quoteOfEqual += quote(
            ( $(i.identifier) == rhs.$(i.identifier))
        )
    }

    for (i in classMember.memberVarInPrimaryCtor) {
        if (firstMember) {
            firstMember = false
        } else {
            quoteOfEqual += quote(&&)
        }
        quoteOfEqual += quote(
            ( $(i.identifier) == rhs.$(i.identifier))
        )
    }

    quoteOfEqual += quote(})

    classMember.memberFunc.append(FuncDecl(quoteOfEqual))

    // 重新构造类
    classDecl.body.decls = classMember.decls()

    return classDecl.toTokens()
}