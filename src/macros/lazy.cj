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
    let params = parseParamList(attr)
    if (!params.contains("factory")) {
        diagReport(
            ERROR, attr,
            "The parameter \"facotory\" cannot be empty",
            "Use @Lazy[factory = { => 1}] var varName: varType"
        )
    }
    let factory = params["factory"]
    let isThreadSafe = if (params.contains("threadSafe")) {
        let expr = params["threadSafe"]
        expr.toTokens()[0].value == "true"
    } else {
        true
    }
    let decl = parseDecl(input)
    if (let None <- decl as VarDecl) {
        diagReport(
            ERROR, attr,
            "The expression must be a variable declaration",
            "Use @Lazy[{ => 1 }] var varName: Int"
        )
    }
    let varDecl = (decl as VarDecl).getOrThrow()
    lazy(varDecl, factory.toTokens(), isThreadSafe)
}