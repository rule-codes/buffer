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
        @usableFromInline
        package struct Header: Copyable, Sendable {

            @usableFromInline
            package var head: Index<S.Element>

            @usableFromInline
            package var count: Tagged<S.Element, Cardinal>

            @usableFromInline
            package let capacity: Tagged<S.Element, Cardinal>

            @inlinable
            package init(capacity: Tagged<S.Element, Cardinal>) {
                self.head = .zero
                self.count = .zero
                self.capacity = capacity
            }
        }
    }

    extension Buffer.Ring.Header where S: ~Copyable {

        @inlinable
        package var isEmpty: Bool { count == .zero }

        @inlinable
        package var isFull: Bool { count == capacity }
    }

    extension Buffer.Ring.Header where S: ~Copyable {

        @inlinable
        package var initialization: Store.Initialization<S.Element> {
            guard count.underlying > .zero else { return .empty }
            let room = Tagged<S.Element, Cardinal>(
                _unchecked: capacity.underlying.subtract.saturating(Cardinal(head.underlying))
            )
            guard count.underlying > room.underlying else { return .one(Swift.Range(start: head, clamping: count)) }
            return .two(
                first: Swift.Range(start: head, clamping: room),
                second: Swift.Range(start: .zero, clamping: Tagged(_unchecked: count.underlying.subtract.saturating(room.underlying)))
            )
        }
    }

    extension Buffer.Ring.Header where S: ~Copyable {

        @inlinable
        func _slot(at offset: Tagged<S.Element, Cardinal>) -> Index<S.Element> {
            _slot(forLogical: offset.map(Ordinal.init))
        }

        @inlinable
        func _slot(forLogical index: Index<S.Element>) -> Index<S.Element> {
            Cyclic.Group.physical(forLogical: index, head: head, modulus: _modulus)
        }

        @inlinable
        func _end(_ position: Buffer.Position) -> Index<S.Element> {
            guard position == .back else { return head }
            let last = count.subtract.saturating(.one)
            let room = _room
            return last < room ? head.advance.saturating(by: last) : last.subtract.saturating(room).map(Ordinal.init)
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
