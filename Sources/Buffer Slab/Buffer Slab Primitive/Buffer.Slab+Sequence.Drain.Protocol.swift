#if Slab
    public import Buffer_Storage
    import Affine
    public import Bit_Vector
    public import Cardinal
    public import Index
    public import Memory
    import Ordinal
    import Sequence
    public import Storage
    public import Tagged

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(storage: S(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        internal init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            reserving minimumCapacity: Tagged<E, Cardinal>
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            let storage: S
            do throws(S.Error) {
                storage = try S(minimumCapacity: minimumCapacity)
            } catch {
                throw .overflow
            }
            self.init(storage: storage)
        }

        @inlinable
        internal static func capacity(
            covering slot: Index::Index<Bit::Bit>,
            doubling capacity: Tagged<Bit, Cardinal>
        ) -> Tagged<Bit, Cardinal> {
            .max(Tagged<Bit, Cardinal>(slot).add.saturating(.one), capacity.add.saturating(capacity))
        }

        @inlinable
        internal mutating func insert<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            growing element: consuming E,
            at slot: Index::Index<Bit::Bit>
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            if slot >= capacity {
                var grown = try Self(reserving: Self.capacity(covering: slot, doubling: capacity).retag(E.self))
                for slot in occupied {
                    if let element = remove(at: slot) {
                        try grown.insert(element, at: slot)
                    }
                }
                self = grown
            }
            try insert(consume element, at: slot)
        }
    }

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> { bitmap.popcount }

        @inlinable
        public var count: Tagged<Element, Cardinal> { occupancy.retag(Element.self) }

        @inlinable
        public var isEmpty: Bool { occupancy == .zero }

        @inlinable
        public var isFull: Bool { occupancy >= capacity }

        @inlinable
        public var occupied: Bit.Vector.Ones.Bounded { bitmap.ones }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            bitmap.zeros.first(maximum: capacity)
        }

        @inlinable
        public mutating func removeAll() {
            drain { _ in }
        }
    }

    extension Buffer.Slab: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            occupied.forEach { slot in
                body(storage.move(at: slot.retag(S.Element.self)))
            }
            bitmap.clear.all()
        }
    }

#endif
