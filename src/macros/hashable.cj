macro package hongtools.macros

import std.ast.*

public macro HTHashable(input: Tokens): Tokens {
    let classDecl = assertModifyClass(input)
    let classEndPos = classDecl.endPos

    let classMember = ClassMember.classifyMembers(classDecl)

    // 添加接口
    let refTypeOfHash = RefType(quote(Hashable))

    classDecl.superTypes.append(refTypeOfHash)

    // 添加hash方法
    var quoteOfHash = quote(
        public func hashCode(): Int64 {
            var hasher = DefaultHasher()
            
    )

    for (i in classMember.memberVar) {
        quoteOfHash += quote(
            hasher.write($(i.identifier).hashCode())

        )
    }

    for (i in classMember.memberVarInPrimaryCtor) {
        quoteOfHash += quote(
            hasher.write($(i.identifier).hashCode())

        )
    }

    quoteOfHash += quote(
        return hasher.finish()
    }
    )

    classMember.memberFunc.append(FuncDecl(quoteOfHash))

    // 重新构造类
    classDecl.body.decls = classMember.decls()

    deleteTokensBefore(input, classEndPos)

    classDecl.toTokens() + quote(
    ) + input
}
