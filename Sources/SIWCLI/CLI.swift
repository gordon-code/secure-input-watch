public enum CLI {
    public static func run(_ args: [String], out: inout some TextOutputStream) -> Int32 {
        out.write("usage: secure-input-watch [status|incidents|ignore|login]\n")
        return 64
    }
}
