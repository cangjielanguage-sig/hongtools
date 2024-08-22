macro package hongtools.macros

public import std.sync.ReentrantMutex

private func lazy(
    decl: VarDecl, factory: Tokens, isThreadSafe: Bool
): Tokens {
    let identifier = decl.identifier
    let dataStore = Token(IDENTIFIER, "__lazy_" + identifier.value)
    let modifiers = decl.modifiers
    var staticModifier = Tokens()
    for (m in modifiers) {
        if (m.keyword.toTokens().toString() == "static") {
            staticModifier = m.keyword.toTokens()
            break
        }
    }

    var r = quote(
        private $(staticModifier) var $(dataStore): ?$(decl.declType) = None
    )
    
    r += if (isThreadSafe) {
        let mutex = Token(IDENTIFIER, "__lazy_mutex_" + identifier.value)
        mutex.dump()
        quote(
            private $(staticModifier) let $(mutex) = ReentrantMutex()
            $(modifiers.toTokens()) prop $(identifier): $(decl.declType) {
                get() {
                    if ($(dataStore).isNone()) {
                        synchronized ($(mutex)) {
                            if ($(dataStore).isNone()) {
                                let f = $(factory)
                                $(dataStore) = Some(f())
                            }
                        }
                    }
                    $(dataStore).getOrThrow()
                }
            }
        )
    } else {
        quote(
            $(modifiers.toTokens()) prop $(identifier): $(decl.declType) {
                get() {
                    if ($(dataStore).isNone()) {
                        let f = $(factory)
                        $(dataStore) = Some(f())
                    }
                    $(dataStore).getOrThrow()
                }
            }
        )
    }
    r
}

public macro Lazy(attr: Tokens, input: Tokens): Tokens {
    let decl = parseDecl(input)
    if (let None <- decl as VarDecl) {
        diagReport(
            ERROR, attr,
            "The expression must be a variable declaration",
            "Use @Lazy[{ => 1 }] var varName: Int"
        )
    }
    let varDecl = (decl as VarDecl).getOrThrow()
    let identifier = varDecl.identifier.value
    let modifiers = decl.modifiers.toTokens().toString()
    let declType = varDecl.declType.toTokens().toString()
    if (attr.size < 1) {
        diagReport(
            ERROR, attr,
            "The first parameter \"factoryFunction\" can not be empty",
            "Use @Lazy[{ => 1 }] ${modifiers} var ${identifier}: ${declType}"
        )
    }
    let expr = parseExpr(attr)
    var leftAttr = Token().toTokens()
    var leftIndex = attr.size
    for (i in 0..attr.size-1) {
        if (attr[i].pos == expr.endPos) {
            leftIndex = i + 1
            break
        }
    }
    for (i in leftIndex..attr.size) {
        leftAttr += attr[i]
    }
    if (let None <- expr as LambdaExpr) {
        diagReport(
            ERROR, input,
            "The first parameter \"factoryFunction\" must be a LambdaExpr value",
            "Use @Lazy[{ => 1 }] ${modifiers} var ${identifier}: ${declType}"
        )
    }
    if (leftAttr.size < 2) {
        return lazy(varDecl, expr.toTokens(), true)
    }
    if (leftAttr[1].kind != BOOL_LITERAL) {
        diagReport(
            ERROR, input,
            "The second parameter \"isThreadSafe\" must be a Bool value",
            "Use @Lazy[${expr.toTokens().toString()}, false] " +
                "${modifiers} var ${identifier}: ${declType}"
        )
    }
    let isThreadSafe = leftAttr[1].value == "true"
    lazy(varDecl, expr.toTokens(), isThreadSafe)
}