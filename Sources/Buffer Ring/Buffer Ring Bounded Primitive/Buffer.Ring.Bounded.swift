#if Ring
    public import Buffer
    public import Cardinal
    import Carrier
    public import Cyclic
    import Difference
    import Index
    import Iterator
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    import Sequence
    import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring where S: ~Copyable {

        @frozen
        public struct Bounded: ~Copyable {
            // WHY: declared in the type, not in a conditional extension or inferred by a conformance:
            // debug info built with assertions (Windows) stopped on those.
            // TRACKING: rule-codes/toolchain-issues#9
            public typealias Element = S.Element

            @usableFromInline
            var header: Header

            @usableFromInline
            var storage: S

            @inlinable
            package init(header: Header, storage: consuming S) {
                self.header = header
                self.storage = storage
            }
        }
    }

    extension Buffer.Ring.Bounded: Sendable
    where S: Store.`Protocol` & ~Copyable & Sendable {}

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>,
            @Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring.Builder _ builder: () ->
                Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var dynamic = builder()
            guard dynamic.count <= minimumCapacity else {
                throw .capacityExceeded
            }
            self.init(minimumCapacity: minimumCapacity)
            while !dynamic.isEmpty {
                _ = self.push(dynamic.pop(from: .front), to: .back)
            }
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public var checkpoint: Buffer.Ring.Checkpoint {
            Buffer.Ring.Checkpoint(head: header.head, count: header.count, capacity: header.capacity)
        }

        /// Drops, and destroys, every element pushed at the back since `checkpoint`.
        ///
        /// Lawful only while the ring still holds the checkpoint's front (the same
        /// head, with at least the checkpoint's count); anything else traps.
        @inlinable
        public mutating func restore(to checkpoint: Buffer.Ring.Checkpoint)
        where S: Store.Ledgered.`Protocol` {
            Buffer.Ring.restore(to: checkpoint, header: &header, storage: &storage)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let storage = S.create(minimumCapacity: minimumCapacity)
            self.init(
                header: Buffer.Ring.Header(capacity: storage.capacity),
                storage: storage
            )
        }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { header.count }

        @inlinable
        public var capacity: Tagged<S.Element, Cardinal> { header.capacity }

        @inlinable
        public var isEmpty: Bool { header.isEmpty }

        @inlinable
        public var isFull: Bool { header.isFull }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @usableFromInline
        mutating func _pushBack(_ element: consuming S.Element) -> S.Element?
        where S: Store.Ledgered.`Protocol` {
            if header.isFull { return element }
            Buffer.Ring._pushBack(consume element, header: &header, storage: &storage)
            return nil
        }

        @usableFromInline
        mutating func _popFront() -> S.Element where S: Store.Ledgered.`Protocol` {
            Buffer.Ring._popFront(header: &header, storage: &storage)
        }

        @usableFromInline
        mutating func _pushFront(_ element: consuming S.Element) -> S.Element?
        where S: Store.Ledgered.`Protocol` {
            if header.isFull { return element }
            Buffer.Ring._pushFront(consume element, header: &header, storage: &storage)
            return nil
        }

        @usableFromInline
        mutating func _popBack() -> S.Element where S: Store.Ledgered.`Protocol` {
            Buffer.Ring._popBack(header: &header, storage: &storage)
        }

        @usableFromInline
        mutating func _removeAll() where S: Store.Ledgered.`Protocol` {
            Buffer.Ring.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        /// Pushes `element` at `position`; a full ring returns it unpushed.
        @inlinable
        @discardableResult
        public mutating func push(
            _ element: consuming S.Element,
            to position: Buffer.Position
        ) -> S.Element?
        where S: Store.Ledgered.`Protocol` {
            switch position {
            case .front: _pushFront(consume element)
            case .back: _pushBack(consume element)
            }
        }

        @inlinable
        public mutating func pop(from position: Buffer.Position) -> S.Element
        where S: Store.Ledgered.`Protocol` {
            switch position {
            case .front: _popFront()
            case .back: _popBack()
            }
        }

        @inlinable
        public mutating func removeAll()
        where S: Store.Ledgered.`Protocol` {
            _removeAll()
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public subscript(index: Index<S.Element>) -> S.Element {
            _read {
                precondition(
                    index < header.count.map { Ordinal($0) },
                    "ring: index out of range"
                )
                let physical = Cyclic.Group.physical(
                    forLogical: index,
                    head: header.head,
                    capacity: header.capacity
                )
                yield storage[physical]
            }
            _modify {
                precondition(
                    index < header.count.map { Ordinal($0) },
                    "ring: index out of range"
                )
                let physical = Cyclic.Group.physical(
                    forLogical: index,
                    head: header.head,
                    capacity: header.capacity
                )
                yield &storage[physical]
            }
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public func peek<R: ~Copyable>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R {
            precondition(
                !header.isEmpty,
                position == .front ? "ring: front of an empty ring" : "ring: back of an empty ring"
            )
            guard position == .back else { return body(storage[header.head]) }
            return body(
                storage[
                    Cyclic.Group.advanced(
                        header.head,
                        by: Index<S.Element>.Offset(
                            header.count.subtract.saturating(.one)
                        ),
                        capacity: header.capacity
                    )
                ]
            )
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element where S.Element: Copyable {
            peek(at: position) { $0 }
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            var fresh = S.create(minimumCapacity: header.capacity)
            var slot: Index<Element> = .zero
            let end = header.count.map(Ordinal.init)
            while slot < end {
                fresh.initialize(at: slot, to: self[slot])
                slot = (slot + Tagged<Element, Cardinal>.one)
            }
            var copy = Self(header: Buffer.Ring.Header(capacity: fresh.capacity), storage: fresh)
            copy.header.count = header.count
            copy.storage.initialization = .init(copy.header)
            return copy
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public func forEach(_ body: (borrowing S.Element) -> Void) {
            header.initialization.forEach { range in
                var slot = range.lowerBound
                while slot < range.upperBound {
                    body(storage[slot])
                    slot += .one
                }
            }
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable, S.Element: Copyable {

        /// The element at the front. The buffer must not be empty.
        @inlinable
        public var front: S.Element { peek(at: .front) }

        /// The element at the back. The buffer must not be empty.
        @inlinable
        public var back: S.Element { peek(at: .back) }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<Element, Resource: Memory.Growable & ~Copyable>(
            _ elements: [Element],
            capacity: UInt
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard elements.count <= Int(capacity) else { throw .capacityExceeded }
            var buffer = Self(
                minimumCapacity: Tagged<Element, Cardinal>(_unchecked: Cardinal(capacity))
            )
            for element in elements {
                _ = buffer._pushBack(element)
            }
            self = buffer
        }
    }
#endif
