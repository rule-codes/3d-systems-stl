import Binary
public import Byte
import Point
import Vector
public import _D_Systems

extension `3DSystems`.STL {

    static var pace: Int { 512 }

    static var prologue: Int { Header.length + 4 }

    public init(
        binary bytes: some Swift.Collection<Byte>,
        isCancelled: () -> Bool = { false }
    ) throws(Error) {
        let data = [Byte](bytes)
        guard let stated = UInt32(bytes: data.dropFirst(Header.length).prefix(4)) else {
            throw .short(data.count)
        }
        guard Self.isExact(data.count, stated: stated) else {
            throw .count(stated: stated, remaining: data.count - Self.prologue)
        }
        var facets: [Facet] = []
        facets.reserveCapacity((data.count - Self.prologue) / Facet.length)
        var rest = data.span.part(from: Self.prologue)
        while let facet = Facet(binary: rest.part(count: Facet.length)) {
            if facets.count.isMultiple(of: Self.pace), isCancelled() { throw .cancelled }
            facets.append(facet)
            rest = rest.part(from: Facet.length)
        }
        self.init(header: Header(checked: [Byte](data.prefix(Header.length))), facets: facets)
    }

    public var binary: [Byte] {
        get throws(Error) {
            let count = try Self.size(facets.count, or: .facets(facets.count))
            var bytes: [Byte] = []
            bytes.reserveCapacity(Int(clamping: UInt64(Self.prologue) + UInt64(count) * UInt64(Facet.length)))
            bytes.append(contentsOf: header.bytes)
            count.bytes(into: &bytes, endianness: .little)
            for facet in facets { facet.write(to: &bytes) }
            return bytes
        }
    }

    static func size(_ count: Int, upTo limit: UInt32 = .max, or error: Self.Error) throws(Error) -> UInt32 {
        guard let size = UInt32(exactly: count), size <= limit else { throw error }
        return size
    }

    static func isExact(_ length: Int, stated: UInt32) -> Bool {
        UInt64(exactly: length) == UInt64(prologue) + UInt64(stated) * UInt64(Facet.length)
    }
}

extension `3DSystems`.STL.Facet {

    static var length: Int { 50 }

    init?(binary bytes: borrowing Swift.Span<Byte>) {
        func vector(_ bytes: borrowing Swift.Span<Byte>) -> Vector<3, Double>? {
            guard let x = UInt32(bytes.part(count: 4)),
                let y = UInt32(bytes.part(from: 4, count: 4)),
                let z = UInt32(bytes.part(from: 8, count: 4))
            else { return nil }
            return Vector(
                x: Double(Float(bitPattern: x)),
                y: Double(Float(bitPattern: y)),
                z: Double(Float(bitPattern: z))
            )
        }
        guard let normal = vector(bytes), let first = vector(bytes.part(from: 12)),
            let second = vector(bytes.part(from: 24)),
            let third = vector(bytes.part(from: 36)),
            let attribute = UInt16(bytes.part(from: 48))
        else { return nil }
        self.init(
            normal: normal,
            Point(coordinates: first),
            Point(coordinates: second),
            Point(coordinates: third),
            attribute: attribute
        )
    }

    func write(to bytes: inout [Byte]) {
        func append(_ vector: Vector<3, Double>) {
            Float(vector.x).bytes(into: &bytes, endianness: .little)
            Float(vector.y).bytes(into: &bytes, endianness: .little)
            Float(vector.z).bytes(into: &bytes, endianness: .little)
        }
        append(normal)
        append(first.coordinates)
        append(second.coordinates)
        append(third.coordinates)
        attribute.bytes(into: &bytes, endianness: .little)
    }
}
