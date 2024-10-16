package hongtools.macros.serializable

protected func isDataModel(typeNode: TypeNode): Bool {
    match (typeNode) {
        case t: RefType => match (t.identifier.value) {
            case "DataModel" | "DataModelBool" | "DataModelFloat" | "DataModelNull" | "DataModelSeq" | "DataModelString" | "DataModelStruct" => true
            case _ => false
        }
        case _ => false
    }
}