#if Ring
    import Cardinal
    import Carrier
    import Difference
    public import Index
    import Iterator
    public import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring: Store.`Protocol` where S: ~Copyable {

        @inlinable
        public mutating func initialize(at slot: Index<S.Element>, to element: consuming S.Element) {
            precondition(
                slot == header.count.map(Ordinal.init),
                "ring seam: initialize is lawful only at the back (slot == count)"
            )
            precondition(!header.isFull, "ring seam: initialize on a full ring")
            Self._pushBack(element, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func move(at slot: Index<S.Element>) -> S.Element {
            precondition(!header.isEmpty, "ring seam: move on an empty ring")
            if slot == .zero {
                return Self._takeFront(header: &header, storage: &storage)
            }
            precondition(
                slot == header.count.subtract.saturating(.one).map(Ordinal.init),
                "ring seam: move is lawful only at the front or the back"
            )
            return Self._takeBack(header: &header, storage: &storage)
        }
    }
#endif
