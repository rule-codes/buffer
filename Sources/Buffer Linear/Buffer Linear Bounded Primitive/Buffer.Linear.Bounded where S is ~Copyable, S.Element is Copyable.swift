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
            self.init(header: Buffer.Linear.Header(), storage: storage)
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
            Buffer.Linear.append(consume element, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        public mutating func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>
        ) -> S.Element? {
            precondition(index <= header.count.map(Ordinal.init), "Index out of bounds")
            if isFull {
                return element
            }
            Buffer.Linear.insert(consume element, at: index, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element {
            Buffer.Linear.remove(at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) {
            Buffer.Linear.remove(range: range, header: &header, storage: &storage)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) {
            unsafe Buffer.Linear.close(emptied: range, header: &header, storage: &storage)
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
            return body(storage[header.count.subtract.saturating(.one).map(Ordinal.init)])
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

            var header = Buffer.Linear.Header()
            storage.append(count: &header.count, addingCapacity: minimumCapacity) { output in
                body(&output)
            }
            self.init(header: header, storage: storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element { peek(at: .front) }

        @inlinable
        public var back: S.Element { peek(at: .back) }
    }
#endif
