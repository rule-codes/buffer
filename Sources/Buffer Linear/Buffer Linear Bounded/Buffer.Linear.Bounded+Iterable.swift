#if Linear
    import Cardinal
    import Index
    public import Iterator
    import Ordinal
    import Ownership
    import Span
    public import Storage
    public import Store
    import Tagged

    extension Buffer.Linear.Bounded: Iterable where S: Store.Contiguous.`Protocol`, S: ~Copyable {

        @_implements(Iterable,Iterator)
        public typealias IterableIterator = Iterator.Chunk<S.Element>

        @inlinable
        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        public borrowing func iterableMakeIterator() -> Iterator.Chunk<S.Element> {
            .init(span)
        }
    }
#endif
