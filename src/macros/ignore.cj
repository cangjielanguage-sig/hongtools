macro package hongtools.macros

protected const IGNORE_KEY = "ht_ignore"

public macro HTIgnore(input: Tokens): Tokens {
    let decl = parseDecl(input)
    setItem(IGNORE_KEY, decl.identifier.value)
    input
}