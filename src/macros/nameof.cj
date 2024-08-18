macro package hongtools.macros

import std.ast.*

public macro Nameof(input: Tokens): Tokens {
    if (input.size < 1) {
        diagReport(
            ERROR, input,
            "The identifier decorated by the Nameof macro cannot be empty.",
            "Use @Nameof(v)"
        )
    }
    let varName = input[input.size - 1]
    if (varName.kind != IDENTIFIER) {
        diagReport(
            ERROR, input,
            "The Nameof macro can only be used for identifiers.",
            "Use @Nameof(v)"
        )
    }
    Tokens(
        Token(STRING_LITERAL, varName.value)
    )
}