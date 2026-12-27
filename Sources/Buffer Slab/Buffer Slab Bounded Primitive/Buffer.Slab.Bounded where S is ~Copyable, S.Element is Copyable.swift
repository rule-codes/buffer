#if Slab
    import Affine
    public import Bit_Vector
    public import Cardinal
    import Index
    public import Memory
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Bounded where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public func peek(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            slab.peek(at: slot)
        }
    }

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            Self(slab: slab.clone())
        }
    }

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @inlinable
        public init<E, Resource: Memory.Growable & ~Copyable>(
            _ elements: [E],
            capacity: UInt
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            guard elements.count <= capacity else { throw .capacityExceeded }
            var slab = try Buffer.Slab(reserving: Tagged<E, Cardinal>(_unchecked: Cardinal(capacity)))
            for (position, element) in elements.enumerated() {
                try slab.insert(element, at: Index::Index<Bit::Bit>(Ordinal(UInt(position))))
            }
            self.init(slab: slab)
        }
    }
#endif
