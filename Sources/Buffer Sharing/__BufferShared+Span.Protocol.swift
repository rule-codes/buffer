#if Sharing
    public import Buffer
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
        package static func _window(
            of column: borrowing B
        ) -> (base: UnsafeRawPointer?, count: Int) where B: Span.`Protocol`, B.Element == Element {
            column.span.withUnsafeBufferPointer { ptr in
                unsafe (UnsafeRawPointer(ptr.baseAddress), ptr.count)
            }
        }
    }

    extension __BufferShared: Span.`Protocol` where B: Span.`Protocol`, B: ~Copyable {

        @inlinable
        public var span: Swift::Span<Element> {
            @_lifetime(borrow self)
            borrowing get {
                let raw = unsafe Self._window(of: box.unguarded)
                guard let base = unsafe raw.base else {
                    return unsafe _overrideLifetime(Swift.Span<Element>(), borrowing: self)
                }
                let laundered = unsafe Swift::Span(
                    _unsafeStart: base.assumingMemoryBound(to: Element.self),
                    count: raw.count
                )
                return unsafe _overrideLifetime(laundered, borrowing: self)
            }
        }
    }
#endif
