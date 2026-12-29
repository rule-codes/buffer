#if Linear
    public import Cardinal
    public import Index
    public import Ordinal
    import Ownership
    import Span
    import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear.Bounded: Store.`Protocol` where S: Store.`Protocol`, S: ~Copyable {

        @inlinable
        public subscript(slot: Index<S.Element>) -> S.Element {
            _read { yield unsafe storage[slot, below: header.count] }
            _modify { yield unsafe &storage[slot, below: header.count] }
        }

        @inlinable
        public mutating func initialize(at slot: Index<S.Element>, to element: consuming S.Element) {
            precondition(
                slot == header.count.map(Ordinal.init),
                "Buffer.Linear.Bounded.initialize(at:to:): the contiguous discipline only appends at the trailing slot (slot == count)"
            )
            storage.initialize(at: slot, to: element)
            header.count = header.count.add.saturating(.one)
        }

        @inlinable
        public mutating func move(at slot: Index<S.Element>) -> S.Element {
            precondition(
                header.count > .zero
                    && slot == header.count.subtract.saturating(.one).map(Ordinal.init),
                "Buffer.Linear.Bounded.move(at:): the contiguous discipline only retracts the trailing slot (slot == count.subtract.saturating(.one))"
            )
            let element = storage.move(at: slot)
            header.count = header.count.subtract.saturating(.one)
            return element
        }

        @inlinable
        public mutating func swapAt(_ i: Index<S.Element>, _ j: Index<S.Element>) {
            unsafe storage.swapAt(i, j, below: header.count)
        }
    }
#endif
