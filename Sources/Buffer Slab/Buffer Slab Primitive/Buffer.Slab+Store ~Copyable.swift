#if Slab
    import Affine
    public import Bit_Vector_Bounded
    import Growth
    public import Index
    import Ordinal
    import Storage

    extension Buffer.Slab where S: ~Copyable {

        @inlinable
        public static func insert(
            _ element: consuming S.Element,
            at slot: Index::Index<Bit::Bit>,
            header: inout Header,
            storage: inout S
        ) {
            precondition(!header.bitmap[slot], "insert at an occupied slot")
            storage.initialize(at: slot.retag(S.Element.self), to: consume element)
            header.bitmap[slot] = true
        }

        @inlinable
        public static func remove(
            at slot: Index::Index<Bit::Bit>,
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            precondition(header.bitmap[slot], "remove at a vacant slot")
            let element = storage.move(at: slot.retag(S.Element.self))
            header.bitmap[slot] = false
            return element
        }

        @inlinable
        public static func update(
            at slot: Index::Index<Bit::Bit>,
            with element: consuming S.Element,
            header: borrowing Header,
            storage: inout S
        ) -> S.Element {
            precondition(header.bitmap[slot], "update at a vacant slot")
            let storageIndex = slot.retag(S.Element.self)
            let old = storage.move(at: storageIndex)
            storage.initialize(at: storageIndex, to: consume element)
            return old
        }

        @inlinable
        public static func forEach(
            header: borrowing Header,
            storage: borrowing S,
            _ body: (Index<S.Element>) -> Void
        ) {
            header.bitmap.ones.forEach { bitIndex in
                body(bitIndex.retag(S.Element.self))
            }
        }

        @available(*, deprecated, renamed: "forEach(header:storage:_:)")
        @inlinable
        public static func forEachOccupied(
            header: borrowing Header,
            storage: borrowing S,
            _ body: (Index<S.Element>) -> Void
        ) {
            forEach(header: header, storage: storage, body)
        }

        @inlinable
        public static func vacancy(
            header: borrowing Header
        ) -> Index::Index<Bit::Bit>? {
            header.vacancy(maximum: header.bitmap.capacity.maximum)
        }

        @available(*, deprecated, renamed: "vacancy(header:)")
        @inlinable
        public static func firstVacant(
            header: borrowing Header
        ) -> Index::Index<Bit::Bit>? {
            vacancy(header: header)
        }

        @inlinable
        public static func deinitialize(
            header: inout Header,
            storage: inout S
        ) {
            header.bitmap.ones.forEach { bitIndex in

                _ = storage.move(at: bitIndex.retag(S.Element.self))
                header.bitmap[bitIndex] = false
            }
        }

        @available(*, deprecated, renamed: "deinitialize(header:storage:)")
        @inlinable
        public static func deinitializeAll(
            header: inout Header,
            storage: inout S
        ) {
            deinitialize(header: &header, storage: &storage)
        }
    }
#endif
