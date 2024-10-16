package hongtools.macros.derive

public class ClassCtorMember {
    public let typeNode: TypeNode
    public let unboxedTypeNode: TypeNode
    public let isOption: Bool

    public ClassCtorMember(
        typeNode: TypeNode,
        public let identifier: Identifier,
        public let rawFuncParam: FuncParam
    ) {
        // 将 ?T 转换成为 Option<T>
        this.typeNode = match (typeNode) {
            case prefixType: PrefixType =>
                isOption = true
                unboxedTypeNode = prefixType.baseType
                var newType = unboxedTypeNode.toTokens()
                for (op in prefixType.prefixOps) {
                    newType = quote(Option<$(newType)>)
                }
                RefType(newType)
            case v => 
                isOption = false
                unboxedTypeNode = typeNode
                v
        }
        typeNode.dump()
        this.typeNode.dump()
    }
}