public import Byte
public import _D_Systems

extension `3DSystems`.STL {

    public struct Header: Hashable, Sendable {

        public let bytes: [Byte]

        init(checked bytes: [Byte]) {
            self.bytes = bytes
        }
    }
}

extension `3DSystems`.STL.Header {

    static let length = 80

    public init() {
        self.init(checked: [Byte](repeating: Byte(0), count: Self.length))
    }

    public init(_ bytes: some Swift.Collection<Byte>) throws(`3DSystems`.STL.Error) {
        guard bytes.count <= Self.length else { throw .header(bytes.count) }
        var padded = [Byte](bytes)
        padded.append(contentsOf: repeatElement(Byte(0), count: Self.length - padded.count))
        self.init(checked: padded)
    }
}
