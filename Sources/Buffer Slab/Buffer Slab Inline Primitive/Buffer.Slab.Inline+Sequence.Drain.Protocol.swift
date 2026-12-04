#if Slab
    import Affine
    public import Cardinal
    public import Index
    import Ordinal
    public import Storage
    public import Tagged

    extension Buffer.Slab.Inline where S: ~Copyable {

        @usableFromInline
        static var _slotLimit: Index::Index<Bit::Bit> {
            Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(wordCount))).map(Ordinal.init)
        }

        @inlinable
        public init() {
            self.init(
                header: .init(),
                storage: Store.Inline<S.Element, wordCount>()
            )
        }

        @inlinable
        public var occupancy: Tagged<Bit, Cardinal> { box.occupancy }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { box.occupancy.retag(S.Element.self) }

        @inlinable
        public var isEmpty: Bool { box.isEmpty }

        @inlinable
        public var isFull: Bool {
            box.isFull(capacity: Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(wordCount))))
        }

        @inlinable
        public func isOccupied(at slot: Index::Index<Bit::Bit>) -> Bool {
            guard slot < Self._slotLimit else { return false }
            return box.isOccupied(at: slot)
        }

        @inlinable
        public mutating func insert(
            _ element: consuming S.Element,
            at slot: Index::Index<Bit::Bit>
        ) {
            precondition(slot < Self._slotLimit, "slot exceeds wordCount")
            box.insert(consume element, at: slot)
        }

        @inlinable
        public mutating func remove(at slot: Index::Index<Bit::Bit>) -> S.Element {
            precondition(slot < Self._slotLimit, "slot exceeds wordCount")
            return box.remove(at: slot)
        }

        @inlinable
        public mutating func update(
            at slot: Index::Index<Bit::Bit>,
            with element: consuming S.Element
        ) -> S.Element {
            precondition(slot < Self._slotLimit, "slot exceeds wordCount")
            return box.update(at: slot, with: consume element)
        }

        @inlinable
        public func vacancy() -> Index::Index<Bit::Bit>? {
            guard
                let slot = box.vacancy(
                    maximum: Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(wordCount)))
                )
            else { return nil }

            return slot
        }

        @available(*, deprecated, renamed: "vacancy()")
        @inlinable
        public func firstVacant() -> Index::Index<Bit::Bit>? {
            vacancy()
        }

        @inlinable
        public mutating func removeAll() {
            box.removeAll()
        }
    }

    extension Buffer.Slab.Inline where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public func peek(at slot: Index::Index<Bit::Bit>) -> S.Element {
            precondition(slot < Self._slotLimit, "slot exceeds wordCount")
            return box.peek(at: slot)
        }
    }

    extension Buffer.Slab.Inline where S: ~Copyable {

        @inlinable
        package func _occupiedElements() -> [S.Element] where S.Element: Copyable {
            box.occupiedElements(max: wordCount)
        }
    }

    extension Buffer.Slab.Inline: Sequence.Drain.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func drain(_ body: (consuming S.Element) -> Void) {
            box.drain(body)
        }
    }

    extension Buffer.Slab.Inline where S: ~Copyable {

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

    extension Buffer.Slab.Inline: Buffer.`Protocol` where S: ~Copyable {}
#endif
