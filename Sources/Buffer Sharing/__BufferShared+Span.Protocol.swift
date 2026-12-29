#if Sharing
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Ordinal
    public import Ownership
    import Property
    public import Span
    import Store
    import Tagged

    extension __BufferShared where Element: ~Copyable, B: ~Copyable {

        @inlinable
        static func _window(of column: borrowing B) -> UnsafeBufferPointer<Element>
        where B: Span.`Protocol`, B.Element == Element {
            column.span.withUnsafeBufferPointer { unsafe $0 }
        }
    }

    extension __BufferShared: Span.`Protocol` where Element: ~Copyable, B: Span.`Protocol` & ~Copyable {

        @inlinable
        public var span: Swift::Span<Element> {
            @_lifetime(borrow self)
            borrowing get {
                let window = unsafe Self._window(of: box.unguarded)
                return unsafe _overrideLifetime(Swift::Span(_unsafeElements: window), borrowing: self)
            }
        }
    }
#endif
