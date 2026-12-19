#if Linear
    import Cardinal
    import Index
    import Ordinal
    import Ownership
    import Span
    public import Storage
    public import Store
    import Tagged

    extension Buffer.Linear where S: Store.Contiguous.`Protocol`, S: Copyable, S.Element: Copyable {

        @inlinable
        public mutating func removeAll() {
            _drain { _ in }
        }
    }
#endif
