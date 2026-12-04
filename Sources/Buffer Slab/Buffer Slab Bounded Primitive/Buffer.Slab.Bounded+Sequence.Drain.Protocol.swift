#if Slab
    import Affine
    public import Bit_Vector_Bounded
    public import Cardinal
    public import Index
    public import Memory_Allocator
    public import Memory_Allocator_Protocol
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            let storage = S.create(minimumCapacity: minimumCapacity)
            self.init(
                header: Buffer.Slab.Header(capacity: storage.capacity.retag(Bit.self)),
                storage: storage
            )
        }

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> { header.occupancy }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { occupancy.retag(S.Element.self) }

        @inlinable
        public var isEmpty: Bool { header.isEmpty }

        @inlinable
        public var isFull: Bool { header.isFull }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            header.isOccupied(at: slot)
        }

        @inlinable
        public mutating func insert(_ element: consuming S.Element, at slot: Index::Index<Bit::Bit>) {
            Buffer.Slab.insert(consume element, at: slot, header: &box.header, storage: &box.storage)
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element {
            Buffer.Slab.remove(at: slot, header: &box.header, storage: &box.storage)
        }

        @inlinable
        public mutating func update(at slot: Index::Index<Bit::Bit>, with element: consuming S.Element) -> S.Element {
            Buffer.Slab.update(at: slot, with: consume element, header: box.header, storage: &box.storage)
        }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            Buffer.Slab.vacancy(header: header)
        }

        @available(*, deprecated, renamed: "vacancy()")
        @inlinable
        public func firstVacant() -> Index::Index<Bit::Bit>? {
            vacancy()
        }

        @inlinable
        public mutating func removeAll() {
            Buffer.Slab.deinitialize(header: &box.header, storage: &box.storage)
        }
    }

    extension Buffer.Slab.Bounded: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            box.header.bitmap.ones.forEach { bitIndex in
                body(Buffer.Slab.remove(at: bitIndex, header: &box.header, storage: &box.storage))
            }
        }
    }

    extension Buffer.Slab.Bounded where S: ~Copyable {

        @inlinable
        public var drain: Property<Sequence.Drain, Self>.Inout {
            mutating _read {
                yield Property<Sequence.Drain, Self>.Inout(&self)
            }
            mutating _modify {
                var accessor = Property<Sequence.Drain, Self>.Inout(&self)
                yield &accessor
            }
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

    extension Buffer.Slab.Bounded: Buffer.`Protocol` where S: ~Copyable {}
#endif
