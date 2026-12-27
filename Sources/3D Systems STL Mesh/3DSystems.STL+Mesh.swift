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
            let facets = zip(triangles.faces, triangles.areas()).map { face, area in
                let corners = face.vertices.map { triangles.vertices[unchecked: $0] }
                return Facet(normal: Self.unit(area), corners[0], corners[1], corners[2])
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
