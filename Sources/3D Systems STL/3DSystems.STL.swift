public import _D_Systems

extension `3DSystems` {

    public struct STL: Hashable, Sendable {

        public var name: String

        public var header: Header

        public var facets: [Facet]

        public init(name: String = "", header: Header = Header(), facets: [Facet] = []) {
            self.name = name
            self.header = header
            self.facets = facets
        }
    }
}
