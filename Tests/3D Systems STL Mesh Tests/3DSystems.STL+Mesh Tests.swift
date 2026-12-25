#if Mesh
    import Mesh
    import Point
    import Testing
    import Vector
    import _D_Systems
    import _D_Systems_STL
    import _D_Systems_STL_Mesh

    @Suite struct `3DSystems.STL+Mesh Tests` {
        typealias STL = `3DSystems`.STL

        static let box = Mesh<Point<3, Double>>.box(lower: Point(x: 0, y: 0, z: 0), upper: Point(x: 1, y: 2, z: 3))

        @Test func `a box goes to a document and back in both forms`() throws {
            let document = STL(Self.box, name: "box")

            #expect(document.name == "box")
            #expect(document.facets.count == 12)
            for read in [try STL(document.binary), try STL(try document.text())] {
                let mesh = read.mesh.welded
                #expect(mesh.vertices.count == 8)
                #expect(mesh.faces.count == 12)
                #expect(Set(mesh.vertices) == Set(Self.box.vertices))
                #expect(STL(mesh).facets == document.facets)
            }
        }

        @Test func `each normal has length one and points out of the box`() {
            for facet in STL(Self.box).facets {
                let outward = facet.first.coordinates - Vector(x: 0.5, y: 1, z: 1.5)

                #expect(facet.normal.length == 1)
                #expect(facet.normal.dot(outward) > 0)
            }
        }

        @Test func `a triangle without area has the normal zero`() {
            let point = Point<3, Double>(x: 1, y: 1, z: 1)
            let mesh = Mesh([Polygon(point, point, point)])

            #expect(STL(mesh).facets.map(\.normal) == [Vector(repeating: 0)])
        }
    }
#endif
