#if Linear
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
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(minimumCapacity: Tagged<E, Cardinal>)
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            let storage = Storage<Memory.Allocator<Resource>>.Contiguous<E>.create(
                minimumCapacity: minimumCapacity
            )
            self.init(
                header: Buffer.Linear.Header(capacity: minimumCapacity),
                storage: storage
            )
        }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { header.count }

        @inlinable
        public var isEmpty: Bool { header.isEmpty }

        @inlinable
        public var capacity: Tagged<S.Element, Cardinal> { header.capacity }

        @inlinable
        public var isFull: Bool { header.isFull }

        @inlinable
        public mutating func append(_ element: consuming S.Element) -> S.Element? {
            if header.isFull {
                return element
            }
            Buffer.Linear.append(consume element, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element {
            Buffer.Linear.remove(at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func replace(
            at index: Index<S.Element>,
            with newElement: consuming S.Element
        ) -> S.Element {
            Buffer.Linear.replace(at: index, with: consume newElement, storage: &storage)
        }

        @inlinable
        public mutating func swap(at i: Index<S.Element>, with j: Index<S.Element>) {
            Buffer.Linear.swap(at: i, with: j, storage: &storage)
        }

        @inlinable
        public mutating func truncate(to newCount: Tagged<S.Element, Cardinal>) {
            Buffer.Linear.truncate(to: newCount, header: &header, storage: &storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public mutating func remove(from position: Buffer.Position) -> S.Element {
            Buffer.Linear.remove(from: position, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func removeAll() {
            Buffer.Linear.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public func peek<R: ~Copyable>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R {
            precondition(
                header.count > .zero,
                position == .front
                    ? "Cannot peek the front of an empty buffer"
                    : "Cannot peek the back of an empty buffer"
            )
            guard position == .back else { return body(storage[Index<S.Element>.zero]) }
            return body(storage[header.count.subtract.saturating(.one).map { Ordinal($0.rawValue) }])
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element where S.Element: Copyable {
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
            var storage = Storage<Memory.Allocator<Resource>>.Contiguous<E>.create(
                minimumCapacity: minimumCapacity
            )

            storage.append(addingCapacity: minimumCapacity) { output in
                body(&output)
            }
            var header = Buffer.Linear.Header(capacity: minimumCapacity)
            header.count = storage.initialization.count
            self.init(header: header, storage: storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable, S.Element: Copyable {

        /// The element at the front. The buffer must not be empty.
        @inlinable
        public var front: S.Element { peek(at: .front) }

        /// The element at the back. The buffer must not be empty.
        @inlinable
        public var back: S.Element { peek(at: .back) }
    }
#endif
