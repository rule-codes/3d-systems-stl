public import _D_Systems

extension `3DSystems`.STL {

    public struct Layout: Hashable, Sendable {

        public var facet: String

        public var loop: String

        public var vertex: String

        public init(facet: String = "  ", loop: String = "    ", vertex: String = "      ") {
            self.facet = facet
            self.loop = loop
            self.vertex = vertex
        }
    }
}
