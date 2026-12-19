#if Linear
    import Cardinal
    import Index
    import Ordinal
    import Ownership
    public import Span
    public import Storage
    public import Store
    import Tagged

    extension Buffer.Linear.Bounded: Span.`Protocol` where S: Store.Contiguous.`Protocol`, S: ~Copyable {}

    extension Buffer.Linear.Bounded where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @inlinable
        @unsafe
        public func withUnsafeBufferPointer<R, E: Swift::Error>(
            _ body: (UnsafeBufferPointer<S.Element>) throws(E) -> R
        ) throws(E) -> R {
            return try span.withUnsafeBufferPointer(body)
        }
    }
#endif
