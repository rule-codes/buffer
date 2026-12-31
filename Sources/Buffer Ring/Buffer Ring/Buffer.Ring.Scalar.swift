#if Ring
    import Carrier
    import Difference
    public import Index
    public import Iterator
    public import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        // UNFROZEN: traversal state is an implementation detail and may change
        public struct Scalar: Iterator::Iterator.`Protocol`<S.Element, Never>, ~Copyable {
            @usableFromInline
            var base: Buffer<S>.Ring

            @usableFromInline
            var position: Index<S.Element>

            @inlinable
            package init(_ base: consuming Buffer<S>.Ring) {
                self.base = base
                self.position = .zero
            }
        }
    }

    extension Buffer.Ring.Scalar where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @_implements(Iterator::Iterator.`Protocol`,Element)
        public typealias ScalarElement = S.Element

        @_implements(Iterator::Iterator.`Protocol`,Failure)
        public typealias ScalarFailure = Never
    }

    extension Buffer.Ring.Scalar where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @inlinable
        public mutating func next() -> S.Element? {
            let end = base.count.map(Ordinal.init)
            guard position < end else { return nil }
            defer { position = position.successor.saturating() }
            let physical = Buffer.Ring.slot(forLogical: position, header: base._header)

            return base._storage[physical]
        }
    }

    extension Buffer.Ring.Scalar: Swift.Sendable where S: Swift.Sendable {}
#endif
