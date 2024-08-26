macro package hongtools.macros

import std.ast.*
import std.collection.*

public macro HTBuilder(input: Tokens): Tokens {
    let classDecl = assertModifyClass(input)
    let classEndPos = classDecl.endPos
    let classMember = ClassMember.classifyMembers(classDecl)
    let className = classDecl.identifier.value
    let classIdentifier = classDecl.identifier
    let builderClassIdentifier = Token(IDENTIFIER, className + "Builder")

    classMember.staticMemberFunc.append(FuncDecl(quote(
        public static func builder() {
            $(builderClassIdentifier)()
        }
    )))

    var builder = quote()
    builder += quote(
        public class $(builderClassIdentifier) {
    )

    builder += (classMember.memberVarInPrimaryCtor |> map { v: FuncParam =>
        let varIdentifier = Token(IDENTIFIER, "__builder_" + removeAllBackquote(v.identifier.value))
        if (let Some(prefixType) <- v.paramType as PrefixType) {
            quote(
                protected var $(varIdentifier): $(v.paramType) = None
                public func $(v.identifier)($(v.identifier): $(prefixType.baseType)) {
                    this.$(varIdentifier) = Some($(v.identifier))
                    this
                }
            )
        } else {
            quote(
                protected var $(varIdentifier): ?$(v.paramType) = None
                public func $(v.identifier)($(v.identifier): $(v.paramType)) {
                    this.$(varIdentifier) = Some($(v.identifier))
                    this
                }
            )
        }
   } |> reduce { a: Tokens, b: Tokens =>
        a + b
    }).getOrDefault { quote() }

    builder += quote(
        $(classDecl.modifiers) func build() {
            $(classIdentifier)\(
    )
    builder += (classMember.memberVarInPrimaryCtor |> map { v: FuncParam =>
        let varIdentifier = Token(IDENTIFIER, "__builder_" + removeAllBackquote(v.identifier.value))
        if (let Some(_) <- v.paramType as PrefixType) {
            quote(
                $(varIdentifier)
            )
        } else {
            quote(
                $(varIdentifier).getOrThrow()
            )
        }
    } |> reduce { a: Tokens, b: Tokens =>
        a + quote(,) + b
    }).getOrDefault { quote() }
    builder += quote(
            \)
        }
    )
    builder += quote(})

    classDecl.body.decls = classMember.decls()

    deleteTokensBefore(input, classEndPos)

    classDecl.toTokens() + quote(
    ) + builder + quote(

    ) + input
}
