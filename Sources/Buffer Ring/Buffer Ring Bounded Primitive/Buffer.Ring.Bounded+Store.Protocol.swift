#if Ring
    import Cardinal
    import Carrier
    import Cyclic
    import Difference
    public import Index
    import Iterator
    import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring.Bounded: Store.`Protocol` where S: ~Copyable {

        @inlinable
        public subscript(slot: Index<S.Element>) -> S.Element {
            _read { yield ring[slot] }
            _modify { yield &ring[slot] }
        }

        @inlinable
        public mutating func initialize(at slot: Index<S.Element>, to element: consuming S.Element) {
            ring.initialize(at: slot, to: element)
        }

        @inlinable
        public mutating func move(at slot: Index<S.Element>) -> S.Element {
            ring.move(at: slot)
        }
    }
#endif
