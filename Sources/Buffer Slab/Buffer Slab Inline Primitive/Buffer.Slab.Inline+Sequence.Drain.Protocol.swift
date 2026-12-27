#if Slab
    import Affine
    public import Cardinal
    public import Index
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Inline where S: ~Copyable {

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> {
            var occupancy: UInt = 0
            for position in slots.indices {
                switch slots[position] {
                case .some: occupancy &+= 1
                case .none: break
                }
            }
            return Tagged<Bit, Cardinal>(_unchecked: Cardinal(occupancy))
        }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { occupancy.retag(S.Element.self) }

        @inlinable
        public var isEmpty: Bool { occupancy == .zero }

        @inlinable
        public var isFull: Bool { vacancy() == nil }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            let position = Int(bitPattern: slot)
            guard position >= 0, position < slots.count else { return false }
            switch slots[position] {
            case .some: return true
            case .none: return false
            }
        }

        @inlinable
        public mutating func insert(
            _ element: consuming S.Element,
            at slot: Index::Index<Bit::Bit>
        ) throws(Self.Error) {
            let position = Int(bitPattern: slot)
            guard position >= 0, position < slots.count else { throw .bounds }
            guard !isOccupied(at: slot) else { throw .occupied }
            slots[position] = consume element
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            let position = Int(bitPattern: slot)
            guard position >= 0, position < slots.count else { return nil }
            return slots[position].take()
        }

        @inlinable
        public mutating func update(
            at slot: Index::Index<Bit::Bit>,
            with element: consuming S.Element
        ) throws(Self.Error) -> S.Element {
            let position = Int(bitPattern: slot)
            guard position >= 0, position < slots.count,
                let old = slots[position].take()
            else { throw .vacant }
            slots[position] = consume element
            return old
        }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            for position in slots.indices {
                switch slots[position] {
                case .some: continue
                case .none: return Index::Index<Bit::Bit>(Ordinal(UInt(position)))
                }
            }
            return nil
        }

        @inlinable
        public mutating func removeAll() {
            drain { _ in }
        }
    }

    extension Buffer.Slab.Inline where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public func peek(at slot: Index::Index<Bit::Bit>) -> S.Element? {
            let position = Int(bitPattern: slot)
            guard position >= 0, position < slots.count else { return nil }
            return slots[position]
        }

        @inlinable
        internal func elements() -> [S.Element] {
            var elements: [S.Element] = []
            for position in slots.indices {
                if let element = slots[position] {
                    elements.append(element)
                }
            }
            return elements
        }
    }

    extension Buffer.Slab.Inline: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            for position in slots.indices {
                if let element = slots[position].take() {
                    body(element)
                }
            }
        }
    }

    extension Buffer.Slab.Inline: Buffer.`Protocol` where S: ~Copyable {

        @inlinable
        public func occupied(from slot: Index::Index<S.Element>) -> Index::Index<S.Element> {
            let end = Index::Index<S.Element>(_unchecked: Ordinal(UInt(bitPattern: slots.count)))
            var slot = slot
            while slot < end, !isOccupied(at: slot.retag(Bit.self)) { slot = slot.successor.saturating() }
            return slot
        }
    }
#endif
