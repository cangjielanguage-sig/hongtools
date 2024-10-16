package hongtools.macros.derive

public class ClassInfo {
    public ClassInfo(
        public let className: Identifier,
        public let ctorMembers: ArrayList<ClassCtorMember>
    ) {}

    public static func from(token: Tokens): ClassInfo {
        let classDecl = if (let Some(v) <- parseDecl(token) as ClassDecl) {
            v
        } else {
            throw IllegalArgumentException("请将宏修饰在类上")
        }

        let className = Identifier.from(classDecl.identifier)
        let ctorMembers = ArrayList<ClassCtorMember>()

        var primaryCtorDecl = None<PrimaryCtorDecl>
        for (decl in classDecl.body.decls) {
            match (decl) {
                case pcd: PrimaryCtorDecl =>
                    primaryCtorDecl = pcd
                case _ => ()
            }
        }

        if (let Some(pcd) <- primaryCtorDecl) {
            for (funcParam in pcd.funcParams) {
                ctorMembers.append(ClassCtorMember(
                    funcParam.paramType,
                    Identifier.from(funcParam.identifier),
                    funcParam
                ))
            }
        }
        return ClassInfo(
            className,
            ctorMembers
        )
    }
}