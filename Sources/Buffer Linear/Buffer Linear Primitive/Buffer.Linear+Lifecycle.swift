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
            self.init(
                header: Self.Header(capacity: storage.capacity),
                storage: storage
            )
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
        public var capacity: Tagged<S.Element, Cardinal> { header.capacity }

        @inlinable
        public var isFull: Bool { header.isFull }

        @inlinable
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if header.isFull {
                let newCapacity: Tagged<Element, Cardinal> =
                    header.capacity == .zero
                    ? .one
                    : header.capacity.add.saturating(header.capacity)
                _growTo(newCapacity)
            }
            Self.append(consume element, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element {
            Self.remove(at: index, header: &header, storage: &storage)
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

        @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
        @inlinable
        public mutating func removeAll<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            // swift-linter:disable:next bool public parameter
            // REASON: the deprecated forwarder keeps the old signature for one landing; `removeAll(capacity:)` replaces it.
            keepingCapacity: Bool
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            removeAll(capacity: keepingCapacity ? .kept : .released)
        }

        @inlinable
        public mutating func reserve<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimum minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if minimumCapacity > header.capacity {
                _growTo(minimumCapacity)
            }
        }

        @available(*, deprecated, renamed: "reserve(minimum:)")
        @inlinable
        public mutating func reserveCapacity<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            reserve(minimum: minimumCapacity)
        }

        @inlinable
        package mutating func _growTo<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            var newStorage = S.create(minimumCapacity: minimumCapacity)
            let newCapacity = newStorage.capacity
            let oldCount = header.count

            storage.move(to: &newStorage, count: oldCount)
            storage = newStorage
            header = Self.Header(capacity: newCapacity)
            header.count = oldCount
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
            return body(storage[header.count.subtract.saturating(.one).map { Ordinal($0.rawValue) }])
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element where S.Element: Copyable {
            peek(at: position) { $0 }
        }
    }

    extension Buffer.Linear where S: Store.Ledgered.`Protocol` & ~Copyable {

        @inlinable
        public mutating func removeAll() {
            storage.initialization = header.initialization
            _removeAll()
        }
    }

    extension Buffer.Linear where S: ~Copyable, S.Element: Copyable {

        /// The element at the front. The buffer must not be empty.
        @inlinable
        public var front: S.Element { peek(at: .front) }

        /// The element at the back. The buffer must not be empty.
        @inlinable
        public var back: S.Element { peek(at: .back) }
    }
#endif
