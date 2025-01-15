macro package hongtools.macros

import std.fs.*
import std.process.*
import cangjie_toml.cangjie_toml.*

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
    } catch (_: FSException | IllegalStateException) {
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
    } catch (_: FSException | IllegalStateException) {
        diagReport(
            ERROR, input,
            "cannot read from path: ${filePath}",
            "Does this file really exist? Note: If this project is a third-party library (to be referenced by other projects), please specify the module name."
        )
        return quote("")
    }
    try {
        String.fromUtf8(fileData)
    } catch (_: IllegalArgumentException) {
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
    } catch (_: FSException | IllegalStateException) {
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
    } catch (_: FSException | IllegalStateException) {
        diagReport(
            ERROR, input,
            "cannot read from path: ${filePath}",
            "Does this file really exist?"
        )
        return quote("")
    }
    try {
        String.fromUtf8(fileData)
    } catch (_: IllegalArgumentException) {
        diagReport(
            ERROR, input,
            "cannot convert binary data to string",
            "Is the file encoded in UTF-8?"
        )
        return quote("")
    }
    
    return quote(String.fromUtf8\() + fileData.toTokens() + quote(\))
}

class CjpmLock <: Serializable<CjpmLock> {
    public CjpmLock(
        public var version: Int64,
        public var requires: HashMap<String, Require>
    ) {}
    public func serialize(): DataModel {
        DataModelStruct()
            .add(field("version", version))
            .add(field("requires", requires))
    }
    public static func deserialize(dm: DataModel): CjpmLock {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        CjpmLock(
            Int64.deserialize(dms.get("version")),
            HashMap<String, Require>.deserialize(dms.get("requires"))
        )
    }
}

class Require <: Serializable<Require> {
    public Require(
        public var commitId: String,
        public var git: String
    ) {}
    public func serialize(): DataModel {
        DataModelStruct()
            .add(field<String>("commitId", commitId))
            .add(field<String>("git", git))
    }
    public static func deserialize(dm: DataModel): Require {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        Require(
            String.deserialize(dms.get("commitId")),
            String.deserialize(dms.get("git"))
        )
    }
}


func getCjpmPath(module: String): Path {
    // toml4cj 仅支持读取扩展名为 .toml 的文件
    let cjpmLock = DataModel.fromTomlFile("cjpm.lock") |> CjpmLock.deserialize
    let commitId = cjpmLock.requires[module].commitId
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
    } catch (_: Exception) {
        return File.readFrom(path)
    }
}