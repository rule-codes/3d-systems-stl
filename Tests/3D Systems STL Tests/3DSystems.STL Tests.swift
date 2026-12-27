import Byte
import Point
import Testing
import Vector
import _D_Systems
import _D_Systems_STL

@Suite struct `3DSystems.STL Tests` {
    typealias STL = `3DSystems`.STL

    static let facet = STL.Facet(
        normal: Vector(x: 0, y: 0, z: 1),
        Point(x: 0, y: 0, z: 0),
        Point(x: 1.5, y: 0, z: 0),
        Point(x: 0, y: 0.125, z: -3.5)
    )

    static let marked = STL.Facet(
        normal: Vector(x: 0, y: -1, z: 0),
        Point(x: 1, y: 2, z: 3),
        Point(x: 4, y: 5, z: 6),
        Point(x: 7, y: 8, z: 9),
        attribute: 0x1234
    )

    static func text(_ source: String) throws(STL.Error) -> STL {
        try STL(text: [Byte](utf8: source))
    }

    static func solid(first corner: String) -> String {
        """
        solid part
        facet normal 0 0 1
        outer loop
        vertex \(corner)
        vertex 1 0 0
        vertex 0 1 0
        endloop
        endfacet
        endsolid part
        """
    }
}

extension `3DSystems.STL Tests` {
    @Test func `a binary document reads back with its header and its attributes`() throws {
        let document = STL(header: try STL.Header([Byte](utf8: "made here")), facets: [Self.facet, Self.marked])
        let bytes = try document.binary

        #expect(bytes.count == 84 + 2 * 50)
        #expect(try STL(binary: bytes) == document)
        #expect(try STL(bytes) == document)
    }

    @Test func `the count and the attribute stand in little endian order`() throws {
        let bytes = try STL(facets: [Self.marked]).binary.map(\.bitPattern)

        #expect(bytes[80..<84] == [1, 0, 0, 0])
        #expect(bytes[84..<96] == [0, 0, 0, 0, 0, 0, 0x80, 0xBF, 0, 0, 0, 0])
        #expect(bytes[132..<134] == [0x34, 0x12])
    }

    @Test func `a document without facets is read in both forms`() throws {
        let empty = STL(name: "nothing")

        #expect(try STL(binary: STL().binary) == STL())
        #expect(try STL(try empty.text()) == empty)
    }

    @Test func `a text document reads back with its name and every bit of its numbers`() throws {
        let values: [Double] = [0.1, 1 / 3, .leastNonzeroMagnitude, .greatestFiniteMagnitude, -0.0, 9_007_199_254_740_991, 1e-10]
        let facets = values.map { value in
            STL.Facet(
                normal: Vector(x: value, y: 0, z: 0),
                Point(x: value, y: 1, z: 2),
                Point(x: 0, y: value, z: 2),
                Point(x: 0, y: 1, z: value)
            )
        }
        let document = STL(name: "a named part", facets: facets)
        let read = try STL(try document.text())

        #expect(read == document)
        #expect(read.facets.map(\.first.x.bitPattern) == values.map(\.bitPattern))
    }

    @Test func `the text form keeps neither header nor attribute and the binary form no name`() throws {
        let document = STL(name: "part", header: try STL.Header([Byte](utf8: "head")), facets: [Self.marked])
        var bare = Self.marked
        bare.attribute = 0

        #expect(try STL(try document.text()) == STL(name: "part", facets: [bare]))
        #expect(try STL(document.binary) == STL(header: document.header, facets: [Self.marked]))
    }
}

extension `3DSystems.STL Tests` {
    @Test func `a binary file that begins with solid is binary`() throws {
        let header = try STL.Header([Byte](utf8: "solid of another program"))
        let document = STL(header: header, facets: [Self.facet])

        #expect(try STL(document.binary) == document)
        #expect(try STL(STL(header: header).binary) == STL(header: header))
    }

    @Test func `a cut binary file that begins with solid is not taken for text`() throws {
        let header = try STL.Header([Byte](utf8: "solid of another program"))
        let bytes = try STL(header: header, facets: [Self.facet]).binary

        #expect(throws: STL.Error.count(stated: 1, remaining: 49)) { try STL(bytes.dropLast()) }
    }

    @Test func `a header of only text with an exact count is binary`() throws {
        let header = try STL.Header([Byte](repeating: Byte(0x20), count: 80))
        let solid = try STL.Header([Byte](utf8: "solid" + String(repeating: " ", count: 75)))

        #expect(try STL(STL(header: header, facets: [Self.facet]).binary).header == header)
        #expect(try STL(STL(header: solid, facets: [Self.facet]).binary).header == solid)
    }

    @Test func `a binary file cut anywhere is refused and says what is there`() throws {
        let bytes = try STL(facets: [Self.facet, Self.marked]).binary

        for length in 0..<bytes.count {
            let expected: STL.Error = length < 84 ? .short(length) : .count(stated: 2, remaining: length - 84)
            #expect(throws: expected) { try STL(binary: bytes.prefix(length)) }
            #expect(throws: expected) { try STL(bytes.prefix(length)) }
        }
    }

    @Test func `a count that does not match is refused`() throws {
        var bytes = try STL(facets: [Self.facet]).binary
        bytes[80] = Byte(2)
        #expect(throws: STL.Error.count(stated: 2, remaining: 50)) { try STL(binary: bytes) }

        for index in 80..<84 { bytes[index] = Byte(0xFF) }
        #expect(throws: STL.Error.count(stated: .max, remaining: 50)) { try STL(binary: bytes) }

        let long = try STL(facets: [Self.facet]).binary + [Byte(0)]
        #expect(throws: STL.Error.count(stated: 1, remaining: 51)) { try STL(binary: long) }
    }

    @Test func `a header is filled to 80 bytes and never longer`() throws {
        #expect(STL.Header().bytes == [Byte](repeating: Byte(0), count: 80))
        #expect(try STL.Header([Byte](repeating: Byte(1), count: 80)).bytes.count == 80)
        #expect(try STL.Header([Byte(7)]).bytes.first == Byte(7))
        #expect(throws: STL.Error.header(81)) { try STL.Header([Byte](repeating: Byte(1), count: 81)) }
    }
}

extension `3DSystems.STL Tests` {
    @Test(
        arguments: [
            ("1", 1), ("+1", 1), ("-1", -1), ("1.5", 1.5), ("1.", 1), (".5", 0.5), ("-0", 0),
            ("1e3", 1000), ("1E3", 1000), ("1.25e+2", 125), ("-2.5E-1", -0.25), ("0.000000e+00", 0), ("1e-60", 1e-60),
        ] as [(String, Double)]
    )
    func `the text form takes signed decimals with and without an exponent`(source: String, value: Double) throws {
        let document = try Self.text(Self.solid(first: "\(source) 0 0"))

        #expect(document.facets.first?.first.x == value)
    }

    @Test(arguments: ["nan", "inf", "-infinity", "0x10", "1,5", "1e999", "--1", "1e", "one", "."])
    func `a word that is no finite decimal is refused with its line`(source: String) {
        #expect(throws: STL.Error.number(line: 4)) { try Self.text(Self.solid(first: "\(source) 0 0")) }
    }

    @Test func `keywords are read in either case and white space is free`() throws {
        let source = Self.solid(first: "0 0 0")
        let expected = try Self.text(source)

        #expect(expected.name == "part")
        #expect(try Self.text(source.replacing("facet", with: "FACET").replacing("vertex", with: "Vertex")) == expected)
        #expect(try Self.text("\n\t " + source.replacing("\n", with: "\r\n\n  \t") + "\n\n") == expected)
    }

    @Test func `a text cut after any word is refused`() throws {
        let source = [Byte](utf8: Self.solid(first: "0 0 0"))
        let end = source.count - "endsolid part".utf8.count + "endsolid".utf8.count

        for length in 0..<end where length < source.count {
            #expect(throws: STL.Error.self) { try STL(text: source.prefix(length)) }
        }
        #expect(try STL(text: source.prefix(end)).name == "part")
    }

    @Test func `a missing keyword is named with its line`() {
        let source = Self.solid(first: "0 0 0")

        #expect(throws: STL.Error.expected("outer", line: 3)) {
            try Self.text(source.replacing("outer loop", with: "loop"))
        }
        #expect(throws: STL.Error.expected("endloop", line: 7)) {
            try Self.text(source.replacing("endloop", with: "vertex 2 2 2\nendloop"))
        }
        #expect(throws: STL.Error.expected("solid", line: 1)) { try Self.text("facet normal 0 0 1") }
        #expect(throws: STL.Error.expected("end", line: 10)) { try Self.text(source + "\nsolid again") }
    }

    @Test func `what the text form cannot hold is refused when written`() {
        var broken = Self.facet
        broken.normal.y = .nan

        #expect(throws: STL.Error.nonfinite(facet: 1)) { try STL(facets: [Self.facet, broken]).text() }
        #expect(throws: STL.Error.name) { try STL(name: "two\nlines").text() }
        #expect(throws: STL.Error.name) { try STL(name: " edge ").text() }
    }
}

extension `3DSystems.STL Tests` {
    @Test func `the binary form keeps the nearest 32 bit number of each value`() throws {
        var fine = Self.facet
        fine.first = Point(x: 0.1, y: 0, z: 0)

        #expect(try STL(binary: STL(facets: [fine]).binary).facets.first?.first.x == Double(Float(0.1)))
    }

    @Test func `a text of several solids is read solid by solid`() throws {
        let first = STL(name: "first", facets: [Self.facet])
        let second = STL(name: "second")
        let bytes = try first.text() + second.text()

        #expect(try STL.solids(text: bytes) == [first, second])
        #expect(try STL.solids(text: first.text()) == [first])
        #expect(throws: STL.Error.expected("end", line: 10)) { try STL(text: bytes) }
        #expect(throws: STL.Error.expected("solid", line: 12)) {
            try STL.solids(text: bytes + [Byte](utf8: "extra"))
        }
    }

    @Test func `the caller chooses the white space and the form of the numbers`() throws {
        let layout = STL.Layout(facet: "", loop: "\t", vertex: "\t\t")
        let bytes = try STL(name: "part", facets: [Self.marked]).text(layout: layout, number: { "\(Int($0))" })

        #expect(
            String(decoding: bytes.map(\.bitPattern), as: UTF8.self) == """
                solid part
                facet normal 0 -1 0
                \touter loop
                \t\tvertex 1 2 3
                \t\tvertex 4 5 6
                \t\tvertex 7 8 9
                \tendloop
                endfacet
                endsolid part

                """
        )
    }

    @Test func `reading and writing stop when they are cancelled`() throws {
        let document = STL(facets: [STL.Facet](repeating: Self.marked, count: 2000))
        let text = try document.text()
        func second() -> () -> Bool {
            var asked = 0
            return {
                asked += 1
                return asked == 2
            }
        }

        #expect(throws: STL.Error.cancelled) { try STL(document.binary, isCancelled: second()) }
        #expect(throws: STL.Error.cancelled) { try STL(text, isCancelled: second()) }
        #expect(throws: STL.Error.cancelled) { try STL.solids(text: text, isCancelled: second()) }
        #expect(throws: STL.Error.cancelled) { try document.text(isCancelled: second()) }
    }

    @Test func `reading and writing ask once for every 512 facets whether to stop`() throws {
        let document = STL(facets: [STL.Facet](repeating: Self.marked, count: 1025))
        let (binary, text) = (try document.binary, try document.text())
        func asked(_ work: (() -> Bool) throws -> Void) rethrows -> Int {
            var asked = 0
            try work {
                asked += 1
                return false
            }
            return asked
        }

        #expect(try asked { _ = try STL(binary, isCancelled: $0) } == 3)
        #expect(try asked { _ = try STL(text, isCancelled: $0) } == 3)
        #expect(try asked { _ = try document.text(isCancelled: $0) } == 3)
    }
}
