#if Linear
    public import Buffer_Storage
    public import Cardinal
    public import Index
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    public import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(header: Buffer.Linear.Header(), storage: S(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(minimumCapacity: Tagged<E, Cardinal>)
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { header.count }

        @inlinable
        public var isEmpty: Bool { header.isEmpty }

        @inlinable
        public var capacity: Tagged<S.Element, Cardinal> { storage.capacity }

        @inlinable
        public var isFull: Bool { header.count == storage.capacity }

        @inlinable
        public mutating func append(_ element: consuming S.Element) -> S.Element? {
            if isFull {
                return element
            }
            S.linearAppend(consume element, count: &header.count, storage: &storage)
            return nil
        }

        @inlinable
        public mutating func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>
        ) -> S.Element? {
            if isFull {
                return element
            }
            return S.linearInsert(consume element, at: index, count: &header.count, storage: &storage)
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element? {
            S.linearRemove(at: index, count: &header.count, storage: &storage)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) -> Bool {
            S.linearRemove(range: range, count: &header.count, storage: &storage)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) -> Bool {
            S.linearClose(emptied: range, count: &header.count, storage: &storage)
        }

        @inlinable
        public mutating func replace(
            at index: Index<S.Element>,
            with newElement: consuming S.Element
        ) -> S.Element? {
            S.linearReplace(at: index, with: consume newElement, count: header.count, storage: &storage)
        }

        @inlinable
        public mutating func swap(at i: Index<S.Element>, with j: Index<S.Element>) -> Bool {
            S.linearSwap(at: i, with: j, count: header.count, storage: &storage)
        }

        @inlinable
        public mutating func truncate(to newCount: Tagged<S.Element, Cardinal>) {
            S.linearTruncate(to: newCount, count: &header.count, storage: &storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public mutating func remove(from position: Buffer.Position) -> S.Element? {
            switch position {
            case .front: S.linearRemoveFirst(count: &header.count, storage: &storage)
            case .back: S.linearConsumeBack(count: &header.count, storage: &storage)
            }
        }

        @inlinable
        public mutating func removeAll() {
            S.linearTruncate(to: .zero, count: &header.count, storage: &storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public func peek<R: ~Copyable>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R? {
            guard header.count > .zero else { return nil }
            guard position == .back else { return body(storage[Index<S.Element>.zero]) }
            return body(storage[header.count.subtract.saturating(.one).map(Ordinal.init)])
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element? where S.Element: Copyable {
            peek(at: position) { $0 }
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>,
            initializingCount count: Tagged<E, Cardinal>,
            with body: (inout Span<E>.Output) -> Void
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity), initializingCount: count, with: body)
        }

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity,
            initializingCount count: Tagged<E, Cardinal>,
            with body: (inout Span<E>.Output) -> Void
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var storage = S(minimumCapacity: minimumCapacity)

            var header = Buffer.Linear.Header()
            unsafe storage.append(count: &header.count, addingCapacity: minimumCapacity.count) { output in
                body(&output)
            }
            self.init(header: header, storage: storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element? { peek(at: .front) }

        @inlinable
        public var back: S.Element? { peek(at: .back) }
    }
#endif
