#if Slab
    public import Buffer_Storage
    import Affine
    import Bit_Vector
    public import Cardinal
    public import Index
    public import Memory
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(slab: Buffer.Slab(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> { slab.occupancy }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { slab.occupancy.retag(S.Element.self) }

        @inlinable
        public var isEmpty: Bool { slab.isEmpty }

        @inlinable
        public var isFull: Bool { slab.isFull }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            slab.isOccupied(at: slot)
        }

        @inlinable
        public mutating func insert(
            _ element: consuming S.Element,
            at slot: Index::Index<Bit::Bit>
        ) throws(Self.Error) {
            try slab.insert(consume element, at: slot)
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            slab.remove(at: slot)
        }

        @inlinable
        public mutating func update(
            at slot: Index::Index<Bit::Bit>,
            with element: consuming S.Element
        ) throws(Self.Error) -> S.Element {
            try slab.update(at: slot, with: consume element)
        }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            slab.vacancy()
        }

        @inlinable
        public mutating func removeAll() {
            slab.removeAll()
        }
    }

    extension Buffer.Slab.Bounded: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            slab.drain(body)
        }
    }

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @inlinable
        public var forEach: Property<Sequence.ForEach, Self>.Borrow {
            _read {
                yield Property<Sequence.ForEach, Self>.Borrow(self)
            }
        }
    }

    extension Buffer.Slab.Bounded: Buffer.`Protocol` where S: ~Copyable {

        @inlinable
        public func occupied(from slot: Index::Index<S.Element>) -> Index::Index<S.Element> {
            let end = slab.capacity.retag(S.Element.self).map(Ordinal.init)
            var slot = slot
            while slot < end, !isOccupied(at: slot.retag(Bit.self)) { slot = slot.successor.saturating() }
            return slot
        }
    }
#endif
