#if Linear
    public import Cardinal
    public import Index
    public import Iterator
    public import Ordinal
    import Ownership
    public import Span
    import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear.Bounded where S: Span.`Protocol`, S: Copyable, S.Element: Copyable {

        public struct Scalar: Iterating<S.Element, Never>, ~Copyable {
            @_implements(Iterating,Element)
            public typealias ScalarElement = S.Element

            @_implements(Iterating,Failure)
            public typealias ScalarFailure = Never

            @usableFromInline
            var base: Buffer<S>.Linear.Bounded

            @usableFromInline
            var position: Index<S.Element>

            @inlinable
            package init(_ base: consuming Buffer<S>.Linear.Bounded) {
                self.base = base
                self.position = .zero
            }
        }
    }

    extension Buffer.Linear.Bounded.Scalar where S: Span.`Protocol`, S: Copyable, S.Element: Copyable {

        @inlinable
        public mutating func next() -> S.Element? {
            let end = base.count.map { Ordinal($0.rawValue) }
            guard position < end else { return nil }
            defer { position = (position + .one) }

            return base._storage[position]
        }
    }
#endif
