#if Ring
    import Cardinal
    import Carrier
    import Index
    import Iterator
    import Ordinal
    import Ownership
    import Property
    public import Sequence
    import Span
    public import Storage
    public import Store
    import Tagged

    extension Buffer.Ring: Sequenceable where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @_implements(Sequenceable,Iterator)
        public typealias SequenceableIterator = Buffer<S>.Ring.Scalar

        @inlinable
        @_implements(Sequenceable,makeIterator())
        public consuming func sequenceableMakeIterator() -> Buffer<S>.Ring.Scalar {
            Buffer<S>.Ring.Scalar(self)
        }
    }
#endif
