#if Sharing
    public import Buffer
    import Cardinal
    import Carrier
    import Index
    import Memory_Allocator_Protocol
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
                let typed =
                    unsafe (raw.base?.assumingMemoryBound(to: Element.self))
                    ?? UnsafePointer<Element>(bitPattern: MemoryLayout<Element>.alignment)
                    .unsafelyUnwrapped
                let laundered = unsafe Swift::Span(
                    _unsafeStart: typed,
                    count: raw.base == nil ? 0 : raw.count
                )
                return unsafe _overrideLifetime(laundered, borrowing: self)
            }
        }
    }
#endif
