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

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(header: Self.Header(), storage: S(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: S.Capacity(clamping: .zero))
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
            S.linearAppend(consume element, count: &header.count, storage: &storage)
        }

        @inlinable
        public mutating func append<E, Resource: Memory.Growable & ~Copyable>(
            contentsOf elements: some Swift::Sequence<E>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            _makeRoom(for: header.count.add.saturating(Tagged<E, Cardinal>(UInt(Swift.max(0, elements.underestimatedCount)))))
            var rest = edit { (output: inout Span<E>.Output) in
                unsafe output.withUnsafeMutableBufferPointer { buffer, initialized in
                    let free = unsafe UnsafeMutableBufferPointer(rebasing: buffer[initialized...])
                    let (rest, written) = unsafe free.initialize(from: elements)
                    initialized += written
                    return rest
                }
            }
            while let element = rest.next() { append(element) }
        }

        @inlinable
        public mutating func insert<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element,
            at index: Index<Element>
        ) -> Element?
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard index <= header.count.map(Ordinal.init) else { return element }
            _makeRoom(for: header.count.add.saturating(.one))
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

        @inlinable
        public mutating func remove(from position: Buffer.Position) -> S.Element? {
            switch position {
            case .front: S.linearRemoveFirst(count: &header.count, storage: &storage)
            case .back: S.linearConsumeBack(count: &header.count, storage: &storage)
            }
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
                self = Buffer.Linear()
            }
        }

        @inlinable
        public mutating func reserve<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimum minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if minimumCapacity.count > capacity {
                _growTo(minimumCapacity.count)
            }
        }

        @inlinable
        public mutating func reserve<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimum minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            reserve(minimum: S.Capacity(stopping: minimumCapacity))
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
            var newStorage = S(minimumCapacity: S.Capacity(clamping: minimumCapacity))
            let oldCount = header.count

            unsafe storage.move(to: &newStorage, count: oldCount)
            storage = newStorage
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @usableFromInline
        mutating func _removeAll() {
            S.linearTruncate(to: .zero, count: &header.count, storage: &storage)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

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

    extension Buffer.Linear where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element? { peek(at: .front) }

        @inlinable
        public var back: S.Element? { peek(at: .back) }
    }
#endif
