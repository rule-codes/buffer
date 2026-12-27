#if Slab
    import Affine
    public import Cardinal
    public import Index
    public import Memory
    public import Memory_Small
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Small where S: ~Copyable {

        @inlinable
        internal static var inlineSlots: Tagged<Bit, Cardinal> {
            Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(clamping: inlineCapacity)))
        }

        @inlinable
        public var isSpilled: Bool {
            switch heap {
            case .some: return true
            case .none: return false
            }
        }

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> {
            switch heap {
            case .some(let slab): return slab.occupancy
            case .none: return inline.occupancy
            }
        }

        @inlinable
        public var count: Tagged<Element, Cardinal> { occupancy.retag(Element.self) }

        @inlinable
        public var isEmpty: Bool { occupancy == .zero }

        @inlinable
        public var isFull: Bool {
            switch heap {
            case .some(let slab): return slab.isFull
            case .none: return inline.isFull
            }
        }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            switch heap {
            case .some(let slab): return slab.isOccupied(at: slot)
            case .none: return inline.isOccupied(at: slot)
            }
        }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            switch heap {
            case .some(let slab): return slab.vacancy()
            case .none: return inline.vacancy()
            }
        }

        @inlinable
        public mutating func insert<E: ~Copyable>(
            _ element: consuming E,
            at slot: Index::Index<Bit::Bit>
        ) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            if !isSpilled {
                guard slot >= Self.inlineSlots else {
                    return try inline.insert(consume element, at: slot)
                }
                try spill(toCover: slot)
            }
            try heap?.insert(growing: consume element, at: slot)
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            guard isSpilled else { return inline.remove(at: slot) }
            return heap?.remove(at: slot)
        }

        @inlinable
        public mutating func update(
            at slot: Index::Index<Bit::Bit>,
            with element: consuming S.Element
        ) throws(Self.Error) -> S.Element {
            guard let old = remove(at: slot) else { throw .vacant }
            if isSpilled {
                try heap?.insert(consume element, at: slot)
            } else {
                try inline.insert(consume element, at: slot)
            }
            return old
        }

        @inlinable
        public mutating func removeAll() {
            heap = nil
            inline.removeAll()
        }

        @inlinable
        internal mutating func spill<E: ~Copyable>(toCover slot: Index::Index<Bit::Bit>) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E> {
            var slab = try Buffer.Slab(reserving: Buffer.Slab.capacity(covering: slot, doubling: Self.inlineSlots).retag(E.self))
            for position in inline.slots.indices {
                if let element = inline.slots[position].take() {
                    try slab.insert(element, at: Index::Index<Bit::Bit>(Ordinal(UInt(position))))
                }
            }
            heap = consume slab
        }
    }

    extension Buffer.Slab.Small: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            if var slab = heap.take() {
                slab.drain(body)
            } else {
                inline.drain(body)
            }
        }
    }

#endif
