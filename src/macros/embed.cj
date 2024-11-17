macro package hongtools.macros

import std.fs.*
import std.process.*
import toml4cj.decoders.*

// 参考项目 https://gitcode.com/zhangyin_gitcode/resembed/overview
public macro EmbedBytes(input: Tokens): Tokens {
    if (input.size != 1) {
        diagReport(
            ERROR, input,
            "missing file path",
            "use @EmbedBytes(\"path/to/your/file\")"
        )
        return quote([])
    }

    if (input[0].kind != STRING_LITERAL) {
        diagReport(
            ERROR, input,
            "invalid file path",
            "use @EmbedBytes(\"path/to/your/file\")"
        )
        return quote([])
    }

    let filePath = input[0].value
    let fileData = try {
        readFromFile(filePath)
    } catch (e: FSException | IllegalStateException) {
        diagReport(
            ERROR, input,
            "cannot read from path: ${filePath}",
            "Does this file really exist? Note: If this project is a third-party library (to be referenced by other projects), please specify the module name."
        )
        return quote([])
    }
    
    return fileData.toTokens()
}

public macro EmbedString(input: Tokens): Tokens {
    if (input.size != 1) {
        diagReport(
            ERROR, input,
            "missing file path",
            "use @EmbedString(\"path/to/your/file\")"
        )
        return quote("")
    }

    if (input[0].kind != STRING_LITERAL) {
        diagReport(
            ERROR, input,
            "invalid file path",
            "use @EmbedString(\"path/to/your/file\")"
        )
        return quote("")
    }

    let filePath = input[0].value
    let fileData = try {
        readFromFile(filePath)
    } catch (e: FSException | IllegalStateException) {
        diagReport(
            ERROR, input,
            "cannot read from path: ${filePath}",
            "Does this file really exist? Note: If this project is a third-party library (to be referenced by other projects), please specify the module name."
        )
        return quote("")
    }
    try {
        String.fromUtf8(fileData)
    } catch (e: IllegalArgumentException) {
        diagReport(
            ERROR, input,
            "cannot convert binary data to string",
            "Is the file encoded in UTF-8?"
        )
        return quote("")
    }
    
    return quote(String.fromUtf8\() + fileData.toTokens() + quote(\))
}

public macro EmbedBytes(attr: Tokens, input: Tokens): Tokens {
    if (input.size != 1) {
        diagReport(
            ERROR, input,
            "missing file path",
            "use @EmbedBytes[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote([])
    }

    if (input[0].kind != STRING_LITERAL) {
        diagReport(
            ERROR, input,
            "invalid file path",
            "use @EmbedBytes[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote([])
    }

    if (attr.size != 1) {
        diagReport(
            ERROR, attr,
            "missing module name",
            "use @EmbedBytes[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote([])       
    }

    if (attr[0].kind != STRING_LITERAL) {
        diagReport(
            ERROR, attr,
            "invalid module name",
            "use @EmbedBytes[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote([])
    }

    if (attr[0].value == "") {
        diagReport(
            ERROR, attr,
            "module name cannot be empty",
            "use @EmbedBytes[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote([])
    }

    let filePath = input[0].value
    let moduleName = attr[0].value
    let fileData = try {
        readFromFile(filePath, module: moduleName)
    } catch (e: FSException | IllegalStateException) {
        diagReport(
            ERROR, input,
            "cannot read from path: ${filePath}",
            "Does this file really exist?"
        )
        return quote([])
    }
    
    return fileData.toTokens()
}

public macro EmbedString(attr: Tokens, input: Tokens): Tokens {
    if (input.size != 1) {
        diagReport(
            ERROR, input,
            "missing file path",
            "use @EmbedString[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote("")
    }

    if (input[0].kind != STRING_LITERAL) {
        diagReport(
            ERROR, input,
            "invalid file path",
            "use @EmbedString[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote("")
    }

    if (attr.size != 1) {
        diagReport(
            ERROR, attr,
            "missing module name",
            "use @EmbedString[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote("")       
    }

    if (attr[0].kind != STRING_LITERAL) {
        diagReport(
            ERROR, attr,
            "invalid module name",
            "use @EmbedString[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote("")
    }

    if (attr[0].value == "") {
        diagReport(
            ERROR, attr,
            "module name cannot be empty",
            "use @EmbedString[\"your_module_name\"](\"path/to/your/file\")"
        )
        return quote("")
    }

    let filePath = input[0].value
    let moduleName = attr[0].value
    let fileData = try {
        readFromFile(filePath, module: moduleName)
    } catch (e: FSException | IllegalStateException) {
        diagReport(
            ERROR, input,
            "cannot read from path: ${filePath}",
            "Does this file really exist?"
        )
        return quote("")
    }
    try {
        String.fromUtf8(fileData)
    } catch (e: IllegalArgumentException) {
        diagReport(
            ERROR, input,
            "cannot convert binary data to string",
            "Is the file encoded in UTF-8?"
        )
        return quote("")
    }
    
    return quote(String.fromUtf8\() + fileData.toTokens() + quote(\))
}

func getCjpmPath(module: String): Path {
    // toml4cj 仅支持读取扩展名为 .toml 的文件
    let commitId = try {
        copy("cjpm.lock", to: "cjpm.lock.toml", overwrite: true)
        let decoder = Decoder()
        decoder.load("cjpm.lock.toml")
        let cjpm = decoder.decode()

        JsonObject.fromStr(
            cjpm["requires"].asObject()[module].asString().getValue()
        ).asObject()["commitId"].asString().getValue()
    } finally {
        remove("cjpm.lock.toml")
    }
    return Process.current.homeDirectory
        .join(".cjpm").join("git")
        .join(module).join(commitId)
}

func readFromFile(path: String, module!: String = ""): Array<UInt8> {
    // 仅从当前目录获取文件
    if (module == "") {
        return File.readFrom(path)
    }

    // 根据 cjpm.lock 内的源码目录获取文件，如获取不到则从当前目录获取
    try {
        return File.readFrom(getCjpmPath(module).join(path))
    } catch (e: Exception) {
        return File.readFrom(path)
    }
}