#if Linear
    public import Index
    public import Iterator
    public import Ordinal
    import Ownership
    import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        // UNFROZEN: traversal state is an implementation detail and may change
        public struct Scalar: Iterator::Iterator.`Protocol`<S.Element, Never>, ~Copyable {
            @usableFromInline
            var base: Buffer<S>.Linear

            @usableFromInline
            var position: Index<S.Element>

            @inlinable
            package init(_ base: consuming Buffer<S>.Linear) {
                self.base = base
                self.position = .zero
            }
        }
    }

    extension Buffer.Linear.Scalar where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @_implements(Iterator::Iterator.`Protocol`,Element)
        public typealias ScalarElement = S.Element

        @_implements(Iterator::Iterator.`Protocol`,Failure)
        public typealias ScalarFailure = Never
    }

    extension Buffer.Linear.Scalar where S: Store.Contiguous.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @inlinable
        public mutating func next() -> S.Element? {
            let end = base.count.map(Ordinal.init)
            guard position < end else { return nil }
            defer { position = position.successor.saturating() }

            return base[position]
        }
    }

    extension Buffer.Linear.Bounded where S: Store.Contiguous.`Protocol`, S: Copyable, S.Element: Copyable {

    }

    extension Buffer.Linear.Scalar: Swift.Sendable where S: Swift.Sendable {}
#endif
