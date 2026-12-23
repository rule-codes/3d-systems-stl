public import Point
public import Vector
public import _D_Systems

extension `3DSystems`.STL {

    public struct Facet: Hashable, Sendable {

        public var normal: Vector<3, Float>

        public var first: Point<3, Float>

        public var second: Point<3, Float>

        public var third: Point<3, Float>

        public var attribute: UInt16

        public init(
            normal: Vector<3, Float>,
            _ first: Point<3, Float>,
            _ second: Point<3, Float>,
            _ third: Point<3, Float>,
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
