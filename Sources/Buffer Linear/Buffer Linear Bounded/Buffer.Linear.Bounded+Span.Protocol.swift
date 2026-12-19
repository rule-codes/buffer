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
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the array and fixed packages hand this pointer to C and to the standard library
        public func withUnsafeBufferPointer<R, E: Swift::Error>(
            _ body: (UnsafeBufferPointer<S.Element>) throws(E) -> R
        ) throws(E) -> R {
            return try span.withUnsafeBufferPointer(body)
        }
    }
#endif
