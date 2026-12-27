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

    static var length: Int { 80 }

    public init() {
        self.init(checked: [Byte](repeating: Byte(0), count: Self.length))
    }

    public init(_ bytes: some Swift.Collection<Byte>) throws(`3DSystems`.STL.Error) {
        _ = try `3DSystems`.STL.size(bytes.count, upTo: UInt32(Self.length), or: .header(bytes.count))
        var padded: [Byte] = []
        padded.reserveCapacity(Self.length)
        padded.append(contentsOf: bytes)
        while padded.count < Self.length { padded.append(Byte(0)) }
        self.init(checked: padded)
    }
}
