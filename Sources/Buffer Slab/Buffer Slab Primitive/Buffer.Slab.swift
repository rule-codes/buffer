#if Slab
    public import Buffer_Storage
    import Affine
    public import Bit_Vector
    public import Index
    public import Memory
    import Ordinal
    public import Storage

    extension Buffer where S: Store.`Protocol`, S: ~Copyable {

        @frozen
        public struct Slab: ~Copyable {

            @usableFromInline
            internal var bitmap: Bit.Vector.Bounded

            @usableFromInline
            internal var storage: S

            @inlinable
            internal init(bitmap: Bit.Vector.Bounded, storage: consuming S) {
                self.bitmap = bitmap
                self.storage = storage
            }

            @inlinable
            internal init(storage: consuming S) {
                let bitmap = Bit.Vector.Bounded(count: storage.capacity.retag(Bit.self))
                self.init(bitmap: bitmap, storage: storage)
            }

            deinit {
                var storage = self.storage
                bitmap.ones.forEach { slot in
                    _ = storage.move(at: slot.retag(S.Element.self))
                }
            }
        }
    }

    extension Buffer.Slab: Sendable where S: Sendable & ~Copyable {}

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public var capacity: Tagged<Bit, Cardinal> { bitmap.count }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            slot < bitmap.count && bitmap[slot]
        }

        @inlinable
        public mutating func insert(
            _ element: consuming S.Element,
            at slot: Index::Index<Bit::Bit>
        ) throws(Self.Error) {
            guard slot < bitmap.count else { throw .bounds }
            guard !bitmap[slot] else { throw .occupied }
            storage.initialize(at: slot.retag(S.Element.self), to: consume element)
            bitmap[slot] = true
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            guard slot < bitmap.count, bitmap[slot] else { return nil }
            bitmap[slot] = false
            return storage.move(at: slot.retag(S.Element.self))
        }

        @inlinable
        public mutating func update(
            at slot: Index::Index<Bit::Bit>,
            with element: consuming S.Element
        ) throws(Self.Error) -> S.Element {
            guard isOccupied(at: slot) else { throw .vacant }
            let old = storage.move(at: slot.retag(S.Element.self))
            storage.initialize(at: slot.retag(S.Element.self), to: consume element)
            return old
        }

        @inlinable
        public func withElement<R>(
            at slot: Index::Index<Bit::Bit>,
            _ body: (borrowing S.Element) -> R
        ) throws(Self.Error) -> R {
            guard isOccupied(at: slot) else { throw .vacant }
            return body(storage[slot.retag(S.Element.self)])
        }
    }

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public var forEach: Property<Sequence.ForEach, Self>.Borrow {
            _read {
                yield Property<Sequence.ForEach, Self>.Borrow(self)
            }
        }
    }

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            var fresh = S.allocated(minimumCapacity: storage.capacity)
            occupied.forEach { slot in
                fresh.initialize(at: slot.retag(E.self), to: storage[slot.retag(E.self)])
            }
            return Self(bitmap: bitmap, storage: fresh)
        }
    }
#endif
