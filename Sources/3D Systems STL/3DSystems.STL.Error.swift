public import _D_Systems

extension `3DSystems`.STL {

    public enum Error: Swift.Error, Hashable {

        case header(Int)

        case short(Int)

        case count(stated: UInt32, remaining: Int)

        case expected(String, line: Int)

        case number(line: Int)

        case name

        case facets(Int)

        case nonfinite(facet: Int)

        case cancelled
    }
}
