#if Linear
    public import Cardinal
    import Index
    import Ordinal
    import Ownership
    import Span
    import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear where S: ~Copyable {

        @frozen
        public struct Header: Copyable, Sendable {

            public var count: Tagged<S.Element, Cardinal>

            @inlinable
            public init() {
                self.count = .zero
            }
        }
    }

    extension Buffer.Linear.Header where S: ~Copyable {

        @inlinable
        public var isEmpty: Bool { count == .zero }
    }

    extension Buffer.Linear.Header where S: ~Copyable {

        @inlinable
        public var initialization: Store.Initialization<S.Element> { .linear(count: count) }
    }

    extension Buffer.Linear.Header: Swift.Equatable where S: ~Copyable {}
    extension Buffer.Linear.Header: Swift.Hashable where S: ~Copyable {}
#endif
