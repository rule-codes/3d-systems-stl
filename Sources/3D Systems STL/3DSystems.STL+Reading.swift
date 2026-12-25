import Binary
public import Byte
public import _D_Systems

extension `3DSystems`.STL {

    public init(
        _ bytes: some Swift.Collection<Byte>,
        isCancelled: () -> Bool = { false }
    ) throws(Error) {
        let data = [Byte](bytes)
        if Self.isText(data) {
            try self.init(text: data, isCancelled: isCancelled)
        } else {
            try self.init(binary: data, isCancelled: isCancelled)
        }
    }

    public static func isText(_ bytes: some Swift.Collection<Byte>) -> Bool {
        let start = [Byte](bytes.prefix(prologue))
        if start.count == prologue, let stated = UInt32(bytes: start[Header.length..<prologue]),
            isExact(bytes.count, stated: stated)
        {
            return false
        }
        guard !start.contains(Byte(0)) else { return false }
        var scanner = Scanner(bytes)
        guard let word = scanner.word() else { return false }
        return Scanner.matches(word, "solid")
    }
}
