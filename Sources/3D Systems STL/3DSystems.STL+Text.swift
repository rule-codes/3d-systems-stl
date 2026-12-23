public import Byte
import Point
import Vector
public import _D_Systems

extension `3DSystems`.STL {

    public init(text bytes: some Swift.Collection<Byte>) throws(Error) {
        var scanner = Scanner(bytes)
        try scanner.expect("solid")
        let name = scanner.rest()
        var facets: [Facet] = []
        while try scanner.either("facet", or: "endsolid") {
            facets.append(try scanner.facet())
        }
        _ = scanner.rest()
        guard scanner.word() == nil else { throw .expected("end", line: scanner.line) }
        self.init(name: name, facets: facets)
    }

    public func text() throws(Error) -> [Byte] {
        guard name.utf8.allSatisfy({ $0 != 0x0A && $0 != 0x0D }), name == Self.trimmed(name) else { throw .name }
        let label = name.isEmpty ? "" : " " + name
        var text = "solid\(label)\n"
        for (index, facet) in facets.enumerated() {
            guard facet.isFinite else { throw .nonfinite(facet: index) }
            text += "  facet normal \(Self.triple(facet.normal))\n    outer loop\n"
            for corner in [facet.first, facet.second, facet.third] {
                text += "      vertex \(Self.triple(corner.coordinates))\n"
            }
            text += "    endloop\n  endfacet\n"
        }
        text += "endsolid\(label)\n"
        return [Byte](utf8: text)
    }

    static func triple(_ vector: Vector<3, Float>) -> String {
        "\(vector.x) \(vector.y) \(vector.z)"
    }

    static func trimmed(_ name: String) -> String {
        var scanner = Scanner([Byte](utf8: name))
        return scanner.rest()
    }
}

extension `3DSystems`.STL.Facet {

    var isFinite: Bool {
        [normal, first.coordinates, second.coordinates, third.coordinates].allSatisfy {
            $0.x.isFinite && $0.y.isFinite && $0.z.isFinite
        }
    }
}
