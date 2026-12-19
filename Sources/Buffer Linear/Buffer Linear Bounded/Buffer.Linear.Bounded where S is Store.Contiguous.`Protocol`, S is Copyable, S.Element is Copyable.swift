#if Linear
    import Cardinal
    import Index
    import Ordinal
    import Ownership
    import Sequence
    import Span
    public import Storage
    public import Store
    import Tagged

    extension Buffer.Linear.Bounded where S: Store.Contiguous.`Protocol`, S: Copyable, S.Element: Copyable {

        @inlinable
        public mutating func removeAll() {
            _drain { _ in }
        }
    }
#endif
