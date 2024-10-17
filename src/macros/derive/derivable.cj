package hongtools.macros.derive

public interface Derivable {
    // 生成可拼接在类后方的派生代码
    func generate(classInfo: ClassInfo): Tokens
}