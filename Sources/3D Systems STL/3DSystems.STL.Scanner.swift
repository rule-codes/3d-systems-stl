import Byte
import Point
import Vector
import _D_Systems

extension `3DSystems`.STL {

    struct Scanner {

        var ahead: ArraySlice<UInt8>

        var line = 1

        init(_ bytes: some Swift.Collection<Byte>) {
            let codes = bytes.map(\.bitPattern)
            self.ahead = codes[...]
        }
    }
}

extension `3DSystems`.STL.Scanner {

    static func isBlank(_ byte: UInt8) -> Bool {
        byte == 0x20 || (0x09...0x0D).contains(byte)
    }

    mutating func skip() {
        while let byte = ahead.first, Self.isBlank(byte) {
            if byte == 0x0A { line += 1 }
            ahead = ahead.dropFirst()
        }
    }

    mutating func word() -> ArraySlice<UInt8>? {
        skip()
        let word = ahead.prefix { !Self.isBlank($0) }
        ahead = ahead.dropFirst(word.count)
        return word.isEmpty ? nil : word
    }

    mutating func rest() -> String {
        var text = ahead.prefix { $0 != 0x0A && $0 != 0x0D }
        ahead = ahead.dropFirst(text.count)
        while let first = text.first, Self.isBlank(first) { text.removeFirst() }
        while let last = text.last, Self.isBlank(last) { text.removeLast() }
        return String(decoding: text, as: UTF8.self)
    }
}

extension `3DSystems`.STL.Scanner {

    static func matches(_ word: ArraySlice<UInt8>, _ keyword: String) -> Bool {
        word.elementsEqual(keyword.utf8) { byte, letter in
            byte == letter || ((0x41...0x5A).contains(byte) && byte + 0x20 == letter)
        }
    }

    mutating func expect(_ keyword: String) throws(`3DSystems`.STL.Error) {
        guard let word = word(), Self.matches(word, keyword) else {
            throw .expected(keyword, line: line)
        }
    }

    mutating func either(
        _ keyword: String,
        or other: String
    ) throws(`3DSystems`.STL.Error) -> Bool {
        guard let word = word() else { throw .expected(other, line: line) }
        if Self.matches(word, keyword) { return true }
        guard Self.matches(word, other) else { throw .expected(other, line: line) }
        return false
    }

    mutating func number() throws(`3DSystems`.STL.Error) -> Double {
        guard let word = word(),
            word.allSatisfy({ (0x30...0x39).contains($0) || [0x2B, 0x2D, 0x2E, 0x45, 0x65].contains($0) }),
            let value = Double(String(decoding: word, as: UTF8.self)),
            value.isFinite
        else { throw .number(line: line) }
        return value
    }

    mutating func triple() throws(`3DSystems`.STL.Error) -> Vector<3, Double> {
        Vector(x: try number(), y: try number(), z: try number())
    }

    mutating func vertex() throws(`3DSystems`.STL.Error) -> Point<3, Double> {
        try expect("vertex")
        return Point(coordinates: try triple())
    }

    mutating func facet() throws(`3DSystems`.STL.Error) -> `3DSystems`.STL.Facet {
        try expect("normal")
        let normal = try triple()
        try expect("outer")
        try expect("loop")
        let facet = `3DSystems`.STL.Facet(normal: normal, try vertex(), try vertex(), try vertex())
        try expect("endloop")
        try expect("endfacet")
        return facet
    }
}
