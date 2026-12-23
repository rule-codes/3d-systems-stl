import Binary
public import Byte
public import _D_Systems

extension `3DSystems`.STL {

    public init(_ bytes: some Swift.Collection<Byte>) throws(Error) {
        let data = [Byte](bytes)
        if Self.isText(data) {
            try self.init(text: data)
        } else {
            try self.init(binary: data)
        }
    }

    static func isText(_ data: [Byte]) -> Bool {
        if data.count >= prologue, let stated = UInt32(bytes: data[Header.length..<prologue]),
            isExact(data, stated: stated)
        {
            return false
        }
        guard !data.prefix(prologue).contains(Byte(0)) else { return false }
        var scanner = Scanner(data)
        guard let word = scanner.word() else { return false }
        return Scanner.matches(word, "solid")
    }
}
