macro package fluent_cj_macros

import std.ast.*

public macro Nameof(input: Tokens): Tokens {
    Tokens(
        Token(STRING_LITERAL, input[0].value)
    )
}