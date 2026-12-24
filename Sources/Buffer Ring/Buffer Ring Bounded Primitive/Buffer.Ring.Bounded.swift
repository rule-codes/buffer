#if Ring
    public import Buffer
    public import Cardinal
    import Carrier
    public import Cyclic
    import Difference
    public import Index
    import Iterator
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    import Sequence
    public import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring where S: ~Copyable {

        @frozen
        public struct Bounded: ~Copyable {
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

            deinit {
                var storage = storage
                header.initialization.forEach { range in
                    storage.deinitialize(range: range)
                }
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

        @inlinable
        public mutating func restore(to checkpoint: Buffer.Ring.Checkpoint) {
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
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>,
            head: Index<Element>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: minimumCapacity)
            precondition(
                head == .zero || head < header.capacity.map(Ordinal.init),
                "ring: head outside the capacity"
            )
            header.head = head
        }

        @inlinable
        public mutating func reallocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(newCapacity >= header.count, "ring: capacity below the count")
            Buffer.Ring._move(to: newCapacity, header: &header, storage: &storage)
        }

        @inlinable
        public var head: Index<S.Element> { header.head }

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

        @inlinable
        mutating func _pushBack(_ element: consuming S.Element) -> S.Element? {
            if header.isFull { return element }
            Buffer.Ring._pushBack(consume element, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        mutating func _popFront() -> S.Element {
            Buffer.Ring._popFront(header: &header, storage: &storage)
        }

        @inlinable
        mutating func _pushFront(_ element: consuming S.Element) -> S.Element? {
            if header.isFull { return element }
            Buffer.Ring._pushFront(consume element, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        mutating func _popBack() -> S.Element {
            Buffer.Ring._popBack(header: &header, storage: &storage)
        }

        @inlinable
        mutating func _removeAll() {
            Buffer.Ring.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        @discardableResult
        public mutating func push(
            _ element: consuming S.Element,
            to position: Buffer.Position
        ) -> S.Element? {
            switch position {
            case .front: _pushFront(consume element)
            case .back: _pushBack(consume element)
            }
        }

        @inlinable
        public mutating func pop(from position: Buffer.Position) -> S.Element {
            switch position {
            case .front: _popFront()
            case .back: _popBack()
            }
        }

        @inlinable
        public mutating func removeAll() {
            _removeAll()
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        @discardableResult
        public mutating func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>
        ) -> S.Element? {
            precondition(index <= header.count.map(Ordinal.init), "ring: insertion index out of range")
            if header.isFull { return element }
            Buffer.Ring.insert(consume element, at: index, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element {
            Buffer.Ring.remove(at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) {
            Buffer.Ring.remove(range: range, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func rotate(to newStart: Index<S.Element>) {
            Buffer.Ring.rotate(to: newStart, header: &header, storage: &storage)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) {
            unsafe Buffer.Ring.close(emptied: range, header: &header, storage: &storage)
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
            clone(capacity: header.capacity)
        }

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>(
            capacity: Tagged<Element, Cardinal>
        ) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            precondition(header.count <= capacity, "ring: clone below the count")
            var fresh = S.create(minimumCapacity: capacity)
            var slot: Index<Element> = .zero
            let end = header.count.map(Ordinal.init)
            while slot < end {
                fresh.initialize(at: slot, to: self[slot])
                slot = (slot + Tagged<Element, Cardinal>.one)
            }
            var copy = Self(header: Buffer.Ring.Header(capacity: fresh.capacity), storage: fresh)
            copy.header.count = header.count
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

        @inlinable
        public var front: S.Element { peek(at: .front) }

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

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @usableFromInline
        package mutating func _drain(_ body: (consuming S.Element) -> Void) {
            while !header.isEmpty {
                body(Buffer.Ring._popFront(header: &header, storage: &storage))
            }
            header.head = .zero
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        @_lifetime(borrow self)
        public func span<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::Span<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let run = Buffer.Ring._segment(from: index, header: header)
            let lower = Int(bitPattern: run.lowerBound)
            let upper = Int(bitPattern: run.upperBound)
            let span = storage.span(count: Tagged<Element, Cardinal>(UInt(upper)))
            return span.extracting(lower..<upper)
        }

        @inlinable
        @_lifetime(&self)
        public mutating func mutableSpan<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::MutableSpan<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let run = Buffer.Ring._segment(from: index, header: header)
            let lower = Int(bitPattern: run.lowerBound)
            let upper = Int(bitPattern: run.upperBound)
            let span = storage.mutableSpan(count: Tagged<Element, Cardinal>(UInt(upper)))
            return span._consumingExtracting(lower..<upper)
        }

        @inlinable
        public mutating func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try Buffer.Ring.replace(range: range, upTo: newCount, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try Buffer.Ring.append(upTo: newCount, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        public mutating func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try Buffer.Ring.prepend(upTo: newCount, header: &header, storage: &storage, initializingWith: body)
        }
    }
#endif
