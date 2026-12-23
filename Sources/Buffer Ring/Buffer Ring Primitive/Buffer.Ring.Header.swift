#if Ring
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    import Iterator
    public import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Store
    public import Tagged

    extension Buffer.Ring where S: ~Copyable {

        @frozen
        public struct Header: Copyable, Sendable {

            public var head: Index<S.Element>

            public var count: Tagged<S.Element, Cardinal>

            public let capacity: Tagged<S.Element, Cardinal>

            @inlinable
            public init(capacity: Tagged<S.Element, Cardinal>) {
                self.head = .zero
                self.count = .zero
                self.capacity = capacity
            }
        }
    }

    extension Buffer.Ring.Header where S: ~Copyable {

        @inlinable
        public var isEmpty: Bool { count == .zero }

        @inlinable
        public var isFull: Bool { count == capacity }
    }

    extension Buffer.Ring.Header where S: ~Copyable {

        @inlinable
        public var initialization: Store.Initialization<S.Element> { .init(self) }
    }

    extension Buffer.Ring.Header: Swift.Equatable where S: ~Copyable {}
    extension Buffer.Ring.Header: Swift.Hashable where S: ~Copyable {}
#endif
