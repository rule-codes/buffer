#if Slab
    import Affine
    public import Bit_Vector
    import Ordinal

    extension Buffer.Slab where S: ~Copyable {

        @frozen
        public struct Bounded: ~Copyable {

            @usableFromInline
            internal var slab: Buffer.Slab

            @inlinable
            internal init(slab: consuming Buffer.Slab) {
                self.slab = slab
            }
        }
    }

    extension Buffer.Slab.Bounded: Sendable where S: Sendable & ~Copyable {}

    extension Buffer.Slab.Bounded where S: ~Copyable {

        public typealias Error = Buffer.Slab.Error

        @usableFromInline
        internal var occupied: Bit.Vector.Ones.Bounded { slab.occupied }
    }
#endif
