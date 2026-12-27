#if Mesh
    public import Mesh
    public import Point
    import Polygon
    import Vector
    public import _D_Systems
    public import _D_Systems_STL

    extension `3DSystems`.STL {

        public init<Scalar: BinaryFloatingPoint>(
            _ mesh: Mesh<Point<3, Scalar>>,
            name: String = "",
            header: Header = Header()
        ) {
            let triangles = mesh.map { point in
                Point(x: Double(point.x), y: Double(point.y), z: Double(point.z))
            }.triangulated
            let points = triangles.vertices
            var facets: [Facet] = []
            facets.reserveCapacity(triangles.faces.count)
            for (face, area) in zip(triangles.faces, triangles.areas()) {
                var corners = face.vertices.lazy.compactMap { corner in
                    Int(exactly: corner).flatMap { points.dropFirst(max(0, $0)).first }
                }.makeIterator()
                if let first = corners.next(), let second = corners.next(), let third = corners.next() {
                    facets.append(Facet(normal: Self.unit(area), first, second, third))
                }
            }
            self.init(name: name, header: header, facets: facets)
        }

        public var mesh: Mesh<Point<3, Double>> {
            Mesh(facets.map { Polygon($0.first, $0.second, $0.third) })
        }

        static func unit(_ area: Vector<3, Double>) -> Vector<3, Double> {
            do throws(Vector<3, Double>.Error) {
                return try area.normalized
            } catch {
                return Vector(repeating: 0)
            }
        }
    }
#endif
