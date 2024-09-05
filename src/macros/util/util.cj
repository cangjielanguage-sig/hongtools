package hongtools.macros.util

import std.collection.*
import std.ast.*

/**
 * class的描述类
 */
public class ClassMember {
    // 主构造函数
    public let primaryCtor = ArrayList<PrimaryCtorDecl>()

    // 主构造函数中定义的成员变量
    public var memberVarInPrimaryCtor = ArrayList<FuncParam>()

    // 成员变量
    public let memberVar = ArrayList<VarDecl>()

    // 静态成员变量
    public let staticMemberVar = ArrayList<VarDecl>()

    // 成员函数
    public let memberFunc = ArrayList<FuncDecl>()

    // 静态成员函数
    public let staticMemberFunc = ArrayList<FuncDecl>()

    // 其他 暂未解析的成员
    public let unknown = ArrayList<Decl>()

    /**
      * 解析类成员
      */
    public static func classifyMembers(classDecl: ClassDecl): ClassMember {
        let classMember = ClassMember()

        for (i in classDecl.body.decls) {
            match(i) {
                case varDecl: VarDecl => 
                    if (isStaticVarDecl(varDecl)) {
                        classMember.staticMemberVar.append(varDecl)
                    } else {
                        classMember.memberVar.append(varDecl)
                    }      
                case funcDecl: FuncDecl => 
                    if (isStaticFuncDecl(funcDecl)) {
                        classMember.staticMemberFunc.append(funcDecl)
                    } else {
                        classMember.memberFunc.append(funcDecl)
                    }
                case primaryCtorDecl: PrimaryCtorDecl => classMember.primaryCtor.append(primaryCtorDecl)
                case _ => classMember.unknown.append(i)
            }
        }

        // 解析类中成员
        if (!classMember.primaryCtor.isEmpty()) {
            classMember.memberVarInPrimaryCtor = parseMemberVarInPriCtor(classMember.primaryCtor[0])
        }

        return classMember
    }

    /**
     * 解析为Decl
     */
    public func decls(){
        let declList = ArrayList<Decl>()
        
        for (i in primaryCtor) { declList.append(i) }
        for (i in memberVar) { declList.append(i) }
        for (i in staticMemberVar) { declList.append(i) }
        for (i in memberFunc) { declList.append(i) }
        for (i in staticMemberFunc) { declList.append(i) }
        for (i in unknown) { declList.append(i) }
        
        return declList
    }
}


// ——————————————————————————————————————
/**
 * 分类小工具
 */
public func isStaticVarDecl(varDecl: VarDecl): Bool {
    for (i in varDecl.modifiers) {
        if (i.keyword.kind == STATIC) {
            return true
        }
    }
    return false
}

public func isStaticFuncDecl(funcDecl: FuncDecl): Bool {
    for (i in funcDecl.modifiers) {
        if (i.keyword.kind == STATIC) {
            return true
        }
    }
    return false
}

public func isMemberVarInPriCtor(funcParam: FuncParam): Bool {
    !funcParam.keyword.value.isEmpty()
}


// ——————————————————————————————————————
/**
 * 构建小工具
 */

public func buildTokenWithQuotation(value: String) {
    Token(STRING_LITERAL, value)
}

public func removeAllBackquote(value: String) {
    let builder = StringBuilder()
    
    for (i in value) {
        if (Rune(i) != r'`') {
            builder.append(Rune(i))
        }
    }

    return builder.toString()
}

// ——————————————————————————————————————
/**
 * 解析小工具
 */
public func parseMemberVarInPriCtor(primaryCtorDecl: PrimaryCtorDecl) {
    let memberList = ArrayList<FuncParam>()
    for (i in primaryCtorDecl.funcParams) {
        if (isMemberVarInPriCtor(i)) {
            memberList.append(i)
        }
    }
    return memberList
}

/**
 * Parameter list for the parse macro
 *
 * Example of a parsed macro call:
 * @ Ma[a = 1, b = "2"]
 *
 * @param attr Tokens of the macro's attributes
 * @return A map with keys as parameter names and values as corresponding Expr
*/
public func parseParamList(attr: Tokens): Map<String, Expr> {
    let assignMap = HashMap<String, Expr>()

    while (attr.size != 0) {
        let expr = parseExpr(attr)
        var endPos = 0
        do {
            endPos++
        } while (endPos < attr.size && attr[endPos].pos != expr.endPos)

        let exprTokens = expr.toTokens()

        for (_ in 0..endPos) {
            attr.remove(0)
        }
        
        // trim new lines
        while (attr.size > 0 && attr[0].kind == NL) {
            attr.remove(0)
        }

        let assignExpr = expr as AssignExpr

        if (assignExpr.isNone()) {
            diagReport(DiagReportLevel.ERROR, exprTokens,
                "The attribute list of a macro cannot contain non assignment expressions",
                "Expected an assignment expression")
        }

        if (assignMap.contains(exprTokens[0].value)) {
            diagReport(DiagReportLevel.ERROR, exprTokens,
                "The attribute list of a macro cannot have duplicate attributes", "Expected delete this attribute")
        }

        if (attr.size != 0 && attr[0].kind != COMMA) {
           diagReport(DiagReportLevel.ERROR, attr[0].toTokens(),
                "The attribute list of a macro must be separated by commas", "Expected comma")
        }

        if (attr.size != 0) {
            attr.remove(0)
        }

        // trim new lines
        while (attr.size > 0 && attr[0].kind == NL) {
            attr.remove(0)
        }

        assignMap.put(exprTokens[0].value, assignExpr.getOrThrow().rightExpr)
    }

    return assignMap
}

// ——————————————————————————————————————
/**
 * 自定义异常类
 */
public class MacroPositionException <: Exception {
    init(message: String) {
        super(message)
    }
}


// ——————————————————————————————————————
/**
 * 断言宏类型并解析
 */
public func assertModifyClass(input: Tokens): ClassDecl {
    try{
        (parseDecl(input) as ClassDecl).getOrThrow()
    } catch (e: ASTException) {
        diagReport(DiagReportLevel.ERROR, input,
            "The macro must be with Class",
            "Expected with class")

        throw MacroPositionException("Macro without modifier class")
    }
}

/**
 * Delete tokens before (not inclusive of) the end position.
 * 
 * @param input input tokens
 * @param endPos 
 */
public func deleteTokensBefore(input: Tokens, endPos: Position) {
    let end = Position(endPos.fileID, endPos.line, endPos.column - 1)
    while (input.size > 0 && input[0].pos != end) {
        input.remove(0)
    }
    if (input.size > 0) {
        input.remove(0)
    }
}

public func collectTokens(delimiter!: Tokens = quote()): (Iterable<Tokens>) -> Tokens {
    { iter => 
        (iter |> reduce { a, b =>
            a + delimiter + b
        }).getOrDefault {
            quote()
        }
    }
}

public func splitIdentifierName(name: String): Iterable<String> {
    let result = ArrayList<String>()
    let currentWord = StringBuilder()
    let nameRunes = name.toRuneArray()
    for (i in 0..nameRunes.size) {
        let char = name[i]
        if ((char.isAsciiUpperCase() && char != name[0]) || char == b'_') {
            result.append(currentWord.toString())
            currentWord.reset()

            if (char == b'_') {
                continue
            }
        }

        currentWord.appendFromUtf8(char.toAsciiLowerCase())
    }
    
    if (currentWord.size != 0) {
        result.append(currentWord.toString())
    }

    result
}

public func collectLowerCamelCase(name: Iterable<String>): String {
    name |> enumerate |> map { args: (Int64, String) => 
        let (i, v) = args
        if (i == 0) {
            v
        } else if (v.size < 1) {
            ""
        } else {
            String.fromUtf8(
                [v[0].toAsciiUpperCase()] |> concat(v |> skip(1)) |> collectArray
            )
        }
    } |> collectString<String>()
}

public func collectPascalCamelCase(name: Iterable<String>): String {
    name |> map { v => 
        if (v.size < 1) {
            ""
        } else {
            String.fromUtf8(
                [v[0].toAsciiUpperCase()] |> concat(v |> skip(1)) |> collectArray
            )
        }
    } |> collectString<String>()
}

public func collectSnakeCase(name: Iterable<String>): String {
    name |> collectString<String>(delimiter: "_")
}