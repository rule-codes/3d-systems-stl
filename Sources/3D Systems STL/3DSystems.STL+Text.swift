public import Byte
import Point
import Vector
public import _D_Systems

extension `3DSystems`.STL {

    public init(
        text bytes: some Swift.Collection<Byte>,
        isCancelled: () -> Bool = { false }
    ) throws(Error) {
        var scanner = Scanner(bytes)
        self = try scanner.solid(isCancelled: isCancelled)
        guard scanner.word() == nil else { throw .expected("end", line: scanner.line) }
    }

    public static func solids(
        text bytes: some Swift.Collection<Byte>,
        isCancelled: () -> Bool = { false }
    ) throws(Error) -> [Self] {
        var scanner = Scanner(bytes)
        var solids = [try scanner.solid(isCancelled: isCancelled)]
        while !scanner.isAtEnd { solids.append(try scanner.solid(isCancelled: isCancelled)) }
        return solids
    }

    public func text(
        layout: Layout = Layout(),
        isCancelled: () -> Bool = { false },
        number: (Double) -> String = { "\($0)" }
    ) throws(Error) -> [Byte] {
        guard name.utf8.allSatisfy({ $0 != 0x0A && $0 != 0x0D }), name == Self.trimmed(name) else { throw .name }
        let label = name.isEmpty ? "" : " " + name
        var text = "solid\(label)\n"
        func append(_ keyword: String, _ vector: Vector<3, Double>) {
            text += keyword
            text += number(vector.x)
            text += " "
            text += number(vector.y)
            text += " "
            text += number(vector.z)
            text += "\n"
        }
        let (start, vertex) = (layout.facet + "facet normal ", layout.vertex + "vertex ")
        let (open, close) = (layout.loop + "outer loop\n", layout.loop + "endloop\n" + layout.facet + "endfacet\n")
        for (index, facet) in facets.enumerated() {
            if index.isMultiple(of: Self.pace), isCancelled() { throw .cancelled }
            guard facet.isFinite else { throw .nonfinite(facet: index) }
            append(start, facet.normal)
            text += open
            append(vertex, facet.first.coordinates)
            append(vertex, facet.second.coordinates)
            append(vertex, facet.third.coordinates)
            text += close
        }
        text += "endsolid\(label)\n"
        return [Byte](utf8: text)
    }

    static func trimmed(_ name: String) -> String {
        var scanner = Scanner([Byte](utf8: name))
        return scanner.rest()
    }
}

extension `3DSystems`.STL.Scanner {

    var isAtEnd: Bool {
        var ahead = self
        return ahead.word() == nil
    }

    mutating func solid(isCancelled: () -> Bool) throws(`3DSystems`.STL.Error) -> `3DSystems`.STL {
        try expect("solid")
        let name = rest()
        var facets: [`3DSystems`.STL.Facet] = []
        while try either("facet", or: "endsolid") {
            if facets.count.isMultiple(of: `3DSystems`.STL.pace), isCancelled() { throw .cancelled }
            facets.append(try facet())
        }
        _ = rest()
        return `3DSystems`.STL(name: name, facets: facets)
    }
}

extension `3DSystems`.STL.Facet {

    var isFinite: Bool {
        func isFinite(_ vector: Vector<3, Double>) -> Bool {
            vector.x.isFinite && vector.y.isFinite && vector.z.isFinite
        }
        return isFinite(normal) && isFinite(first.coordinates) && isFinite(second.coordinates)
            && isFinite(third.coordinates)
    }
}
