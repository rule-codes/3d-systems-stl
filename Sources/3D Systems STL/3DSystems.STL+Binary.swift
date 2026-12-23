import Binary
public import Byte
import Point
import Vector
public import _D_Systems

extension `3DSystems`.STL {

    static let prologue = Header.length + 4

    public init(binary bytes: some Swift.Collection<Byte>) throws(Error) {
        let data = [Byte](bytes)
        guard data.count >= Self.prologue, let stated = UInt32(bytes: data[Header.length..<Self.prologue]) else {
            throw .short(data.count)
        }
        guard Self.isExact(data, stated: stated) else {
            throw .count(stated: stated, remaining: data.count - Self.prologue)
        }
        var facets: [Facet] = []
        facets.reserveCapacity((data.count - Self.prologue) / Facet.length)
        for start in stride(from: Self.prologue, to: data.count, by: Facet.length) {
            guard let facet = Facet(binary: data[start..<(start + Facet.length)]) else {
                throw .short(data.count)
            }
            facets.append(facet)
        }
        self.init(header: Header(checked: [Byte](data[..<Header.length])), facets: facets)
    }

    public var binary: [Byte] {
        var bytes: [Byte] = []
        bytes.reserveCapacity(Self.prologue + facets.count * Facet.length)
        bytes.append(contentsOf: header.bytes)
        bytes.append(contentsOf: UInt32(facets.count).bytes(endianness: .little))
        for facet in facets { facet.write(to: &bytes) }
        return bytes
    }

    static func isExact(_ data: [Byte], stated: UInt32) -> Bool {
        UInt64(data.count - prologue) == UInt64(stated) * UInt64(Facet.length)
    }
}

extension `3DSystems`.STL.Facet {

    static let length = 50

    init?(binary bytes: ArraySlice<Byte>) {
        let start = bytes.startIndex
        var values = InlineArray<12, Float>(repeating: 0)
        for index in 0..<12 {
            let offset = start + index * 4
            guard let value = Float(bytes: bytes[offset..<(offset + 4)]) else { return nil }
            values[index] = value
        }
        guard let attribute = UInt16(bytes: bytes[(start + 48)..<(start + 50)]) else { return nil }
        self.init(
            normal: Vector(x: values[0], y: values[1], z: values[2]),
            Point(x: values[3], y: values[4], z: values[5]),
            Point(x: values[6], y: values[7], z: values[8]),
            Point(x: values[9], y: values[10], z: values[11]),
            attribute: attribute
        )
    }

    func write(to bytes: inout [Byte]) {
        for vector in [normal, first.coordinates, second.coordinates, third.coordinates] {
            vector.x.bytes(into: &bytes, endianness: .little)
            vector.y.bytes(into: &bytes, endianness: .little)
            vector.z.bytes(into: &bytes, endianness: .little)
        }
        bytes.append(contentsOf: attribute.bytes(endianness: .little))
    }
}
