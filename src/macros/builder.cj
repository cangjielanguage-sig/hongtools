macro package hongtools.macros

import std.ast.*
import std.collection.*

private func genBuilderClassVarIdentifier(identifier: Token) {
    Token(IDENTIFIER, "__builder_" + removeAllBackquote(identifier.value))
}
private func genBuilderClassParam(
    typeNode: TypeNode,
    identifier: Token
): Tokens {
    let varIdentifier = genBuilderClassVarIdentifier(identifier)
    if (let Some(prefixType) <- typeNode as PrefixType) {
        quote(
            protected var $(varIdentifier): $(typeNode) = None
            public func $(identifier)($(identifier): $(prefixType.baseType)) {
                this.$(varIdentifier) = Some($(identifier))
                this
            }
        )
    } else {
        quote(
            protected var $(varIdentifier): ?$(typeNode) = None
            public func $(identifier)($(identifier): $(typeNode)) {
                this.$(varIdentifier) = Some($(identifier))
                this
            }
        )
    }
}

private func genBuilderClassBuildParam(
    typeNode: TypeNode,
    identifier: Token
): Tokens {
    let varIdentifier = genBuilderClassVarIdentifier(identifier)
    if (let Some(_) <- typeNode as PrefixType) {
        quote(
            $(varIdentifier)
        )
    } else {
        quote(
            $(varIdentifier).getOrThrow()
        )
    }
}

private func genBuilderClass(
    classMember: ClassMember,
    classIdentifier: Token,
    builderClassIdentifier: Token,
    modifier: Tokens
): Tokens {
    var builder = quote()
    builder += quote(
        $(modifier) class $(builderClassIdentifier) {
    )

    builder += classMember.memberVar |> map { v =>
        genBuilderClassParam(v.declType, v.identifier)
    } |> collectTokens()
    builder += classMember.memberVarInPrimaryCtor |> map { v =>
        genBuilderClassParam(v.paramType, v.identifier)
    } |> collectTokens()

    builder += quote(
        $(modifier) func build() {
            $(classIdentifier)\(
    )
    let memberVar = classMember.memberVar |> map { v =>
        genBuilderClassBuildParam(v.declType, v.identifier)
    }
    let PrimaryCtorVar = classMember.memberVarInPrimaryCtor |> map { v =>
        genBuilderClassBuildParam(v.paramType, v.identifier)
    }
    builder += memberVar |> concat(PrimaryCtorVar) |> collectTokens(delimiter: quote(,))

    builder += quote(
            \)
        }
    })

    builder
}

public macro HTBuilder(input: Tokens): Tokens {
    let classDecl = assertModifyClass(input)
    let classEndPos = classDecl.endPos
    let classMember = ClassMember.classifyMembers(classDecl)
    let builderClassIdentifier = Token(
        IDENTIFIER,
        removeAllBackquote(classDecl.identifier.value) + "Builder"
    )

    classMember.staticMemberFunc.append(FuncDecl(quote(
        public static func builder() {
            $(builderClassIdentifier)()
        }
    )))
    classDecl.body.decls = classMember.decls()
    deleteTokensBefore(input, classEndPos)

    let builder = genBuilderClass(
        classMember,
        classDecl.identifier,
        builderClassIdentifier,
        classDecl.modifiers.toTokens()
    )

    classDecl.toTokens() + quote(
    ) + builder + quote(
    ) + input
}
