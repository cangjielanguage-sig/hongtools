macro package hongtools.macros

protected const PROPERTY_KEY = "ht_property"

public macro HTProperty(attr: Tokens, input: Tokens): Tokens {
    let decl = parseDecl(input)
    setItem(PROPERTY_KEY, decl.identifier.value + "\n" + attr.toString())
    input
}