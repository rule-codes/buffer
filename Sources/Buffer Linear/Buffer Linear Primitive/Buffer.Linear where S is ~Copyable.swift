#if Linear
    public import Cardinal
    public import Index
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let storage = S.create(minimumCapacity: minimumCapacity)
            self.init(header: Self.Header(), storage: storage)
        }

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: Tagged<Element, Cardinal>.zero)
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
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            _makeRoom(for: header.count.add.saturating(.one))
            Self.append(consume element, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func insert<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element,
            at index: Index<Element>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(index <= header.count.map(Ordinal.init), "Index out of bounds")
            _makeRoom(for: header.count.add.saturating(.one))
            Self.insert(consume element, at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element {
            Self.remove(at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) {
            Self.remove(range: range, header: &header, storage: &storage)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) {
            unsafe Self.close(emptied: range, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func replace(
            at index: Index<S.Element>,
            with newElement: consuming S.Element
        ) -> S.Element {
            Self.replace(at: index, with: consume newElement, storage: &storage)
        }

        @inlinable
        public mutating func swap(at i: Index<S.Element>, with j: Index<S.Element>) {
            Self.swap(at: i, with: j, storage: &storage)
        }

        @inlinable
        public mutating func truncate(to newCount: Tagged<S.Element, Cardinal>) {
            Self.truncate(to: newCount, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(from position: Buffer.Position) -> S.Element {
            Self.remove(from: position, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func removeAll() {
            _removeAll()
        }

        @inlinable
        public mutating func removeAll<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity retention: Buffer.Retention
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            removeAll()
            if retention == .released {
                self = Buffer.Linear(minimumCapacity: Tagged<Element, Cardinal>.zero)
            }
        }

        @inlinable
        public mutating func reserve<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimum minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if minimumCapacity > capacity {
                _growTo(minimumCapacity)
            }
        }

        @inlinable
        package mutating func _makeRoom<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            for needed: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard needed > capacity else { return }
            let doubled = capacity.add.saturating(capacity)
            _growTo(needed > doubled ? needed : doubled)
        }

        @inlinable
        package mutating func _growTo<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            var newStorage = S.create(minimumCapacity: minimumCapacity)
            let oldCount = header.count

            storage.move(to: &newStorage, count: oldCount)
            storage = newStorage
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @usableFromInline
        mutating func _removeAll() {
            Self.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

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

    extension Buffer.Linear where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element { peek(at: .front) }

        @inlinable
        public var back: S.Element { peek(at: .back) }
    }
#endif
