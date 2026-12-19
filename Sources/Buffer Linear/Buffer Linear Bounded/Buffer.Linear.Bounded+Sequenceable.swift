#if Linear
    import Cardinal
    import Index
    import Iterator
    import Ordinal
    import Ownership
    public import Sequence
    import Span
    public import Storage
    public import Store
    import Tagged

    extension Buffer.Linear.Bounded: Sequenceable
    where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @_implements(Sequenceable,Iterator)
        public typealias SequenceableIterator = Buffer<S>.Linear.Bounded.Scalar

        @inlinable
        @_implements(Sequenceable,makeIterator())
        public consuming func sequenceableMakeIterator() -> Buffer<S>.Linear.Bounded.Scalar {
            Buffer<S>.Linear.Bounded.Scalar(self)
        }
    }
#endif
