macro package hongtools.macros

public import serialization.serialization.*
public import encoding.json.*

import hongtools.macros.serializable.*

private func htSerializable(input: Tokens, strict!: Bool): Tokens {
    // 获取忽略信息
    let ignoreSet = getChildMessages("HTIgnore") |> map { m =>
        m.getString(IGNORE_KEY)
    } |> collectHashSet

    // 获取自定义名称对应关系
    let propertyMap = getChildMessages("HTProperty") |> map { m =>
        let t = m.getString(PROPERTY_KEY).split("\n")
        (t[0], t[1])
    } |> collectHashMap

    let classInfo = ClassInfo.from(input)
    let derivable = if (strict) {
        StrictSerializable(propertyMap, ignoreSet)
    } else {
        NonStrictSerializable(propertyMap, ignoreSet)
    }

    return input + quote(
    ) + derivable.generate(classInfo)
}

public macro HTSerializable(input: Tokens): Tokens {
    htSerializable(input, strict: true)
}

public macro HTSerializable(attr: Tokens, input: Tokens): Tokens {
    let params = parseParamList(attr)
    let strict = if (let Some(s) <- params.get("strict")) {
        s.toTokens()[0].value == "true"
    } else {
        true
    }
    htSerializable(
        input,
        strict: strict
    )
}