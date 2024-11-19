package hongtools.macros.derive

public struct Identifier {
    public Identifier(
        // 包括反引号的值
        // 如: a `b` `let`
        public let rawValue: String
    ) {}

    // 不包括反引号的值
    // 如: a b let
    public prop value: String {
        get() {
            return rawValue.trimLeft("`").trimRight("`")
        }
    }

    public prop token: Token {
        get() {
            return Token(IDENTIFIER, rawValue)
        }
    }

    public static func from(token: Token): Identifier {
        return Identifier(token.value)
    }
}