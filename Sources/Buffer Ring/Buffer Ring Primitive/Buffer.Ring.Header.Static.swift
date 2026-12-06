#if Ring
    public import Cardinal
    import Carrier
    public import Cyclic
    import Index
    import Iterator
    import Ownership
    import Property
    import Sequence
    import Span
    public import Store
    public import Tagged

    extension Buffer.Ring.Header where S: ~Copyable {

        @frozen
        public struct Static<let slots: Int>: Copyable, Sendable {

            public var head: Tagged<S.Element, Cyclic::Cyclic.Group.Static<slots>.Element>

            public var count: Tagged<S.Element, Cardinal>

            @inlinable
            public init() {

                self.head = Tagged(_unchecked: .zero)
                self.count = .zero
            }
        }
    }

    extension Buffer.Ring.Header.Static where S: ~Copyable {

        @inlinable
        public var isEmpty: Bool { count == .zero }

        @inlinable
        public var isFull: Bool { count == Self.capacity }

        @inlinable
        public static var capacity: Tagged<S.Element, Cardinal> {
            Tagged<S.Element, Cardinal>(UInt(slots))
        }

    }

    extension Buffer.Ring.Header.Static where S: ~Copyable {

        @inlinable
        public var initialization: Store.Initialization<S.Element> { .init(self) }
    }

    extension Buffer.Ring.Header where S: ~Copyable {

    }
#endif
