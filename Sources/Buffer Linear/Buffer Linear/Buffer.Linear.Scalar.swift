#if Linear
    public import Cardinal
    public import Index
    public import Iterator
    public import Ordinal
    import Ownership
    public import Span
    public import Store
    public import Tagged

    extension Buffer.Linear where S: Span.`Protocol`, S: ~Copyable, S.Element: Copyable {

        public struct Scalar: Iterator::Iterator.`Protocol`<S.Element, Never>, ~Copyable {
            @_implements(Iterator::Iterator.`Protocol`,Element)
            public typealias ScalarElement = S.Element

            @_implements(Iterator::Iterator.`Protocol`,Failure)
            public typealias ScalarFailure = Never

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

    extension Buffer.Linear.Scalar where S: Span.`Protocol`, S: ~Copyable, S.Element: Copyable {

        @inlinable
        public mutating func next() -> S.Element? {
            let end = base.count.map { Ordinal($0.rawValue) }
            guard position < end else { return nil }
            defer { position = (position + .one) }

            return base[position]
        }
    }

    extension Buffer.Linear.Bounded where S: Span.`Protocol`, S: Copyable, S.Element: Copyable {

        @available(*, deprecated, renamed: "Buffer.Linear.Scalar")
        public typealias Scalar = Buffer<S>.Linear.Scalar
    }
#endif
