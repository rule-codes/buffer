#if Ring
    public import Cardinal
    import Carrier
    public import Cyclic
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

    extension Buffer.Ring.Header where S: ~Copyable {

        @inlinable
        public var vacancy: Store.Initialization<S.Element> {
            _run(at: count, count: capacity.subtract.saturating(count))
        }

        @inlinable
        func _slot(at offset: Tagged<S.Element, Cardinal>) -> Index<S.Element> {
            Cyclic.Group.physical(forLogical: offset.map(Ordinal.init), head: head, modulus: _modulus)
        }

        @inlinable
        var _modulus: Index<S.Element>.Modulus {
            do throws(Cyclic.Group.Modulus.Error) {
                return try capacity.map(Cyclic.Group.Modulus.init)
            } catch {
                preconditionFailure("ring: a ring without slots has no position")
            }
        }

        @inlinable
        var _room: Tagged<S.Element, Cardinal> {
            capacity.subtract.saturating(_passed)
        }

        @inlinable
        var _behind: Tagged<S.Element, Cardinal> {
            head == .zero ? capacity : _passed
        }

        @inlinable
        var _passed: Tagged<S.Element, Cardinal> {
            Tagged<S.Element, Cardinal>(_unchecked: Cardinal(head.ordinal))
        }

        @inlinable
        func _run(
            at offset: Tagged<S.Element, Cardinal>,
            count length: Tagged<S.Element, Cardinal>
        ) -> Store.Initialization<S.Element> {
            guard length != .zero else { return .empty }
            var run = self
            run.head = _slot(at: offset)
            run.count = length
            return run.initialization
        }
    }
#endif
