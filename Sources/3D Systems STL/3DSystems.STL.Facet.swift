public import Point
public import Vector
public import _D_Systems

extension `3DSystems`.STL {

    public struct Facet: Hashable, Sendable {

        public var normal: Vector<3, Double>

        public var first: Point<3, Double>

        public var second: Point<3, Double>

        public var third: Point<3, Double>

        public var attribute: UInt16

        public init(
            normal: Vector<3, Double>,
            _ first: Point<3, Double>,
            _ second: Point<3, Double>,
            _ third: Point<3, Double>,
            attribute: UInt16 = 0
        ) {
            self.normal = normal
            self.first = first
            self.second = second
            self.third = third
            self.attribute = attribute
        }
    }
}
