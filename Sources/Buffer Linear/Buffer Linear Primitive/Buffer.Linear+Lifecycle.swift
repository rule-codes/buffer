#if Linear
    public import Cardinal
    public import Index
    public import Memory
    public import Memory_Allocator
    public import Memory_Allocator_Protocol
    import Memory_Small
    import Ordinal
    public import Ownership
    public import Property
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

        @available(*, deprecated, message: "rewrite: remove(from: .front)")
        @inlinable
        public mutating func removeFirst() -> S.Element {
            remove(from: .front)
        }

        @available(*, deprecated, message: "rewrite: remove(from: .back)")
        @inlinable
        public mutating func removeLast() -> S.Element {
            remove(from: .back)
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
        mutating func _removeFirst() -> S.Element {
            Self.remove(from: .front, header: &header, storage: &storage)
        }

        @usableFromInline
        mutating func _removeLast() -> S.Element {
            Self.remove(from: .back, header: &header, storage: &storage)
        }

        @usableFromInline
        mutating func _removeAll() {
            Self.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public var peek: Peek.View {
            _read {
                yield Peek.View(self)
            }
        }

        @inlinable
        public var remove: Remove.View {
            mutating _read {
                yield.init(&self)
            }
            mutating _modify {
                var view: Remove.View = .init(&self)
                yield &view
            }
        }
    }

    extension Property.Inout.Typed where Base: ~Copyable, Element: ~Copyable {

        @inlinable
        public mutating func first<Resource: Memory.Growable & ~Copyable>() -> Element
        where
            Tag == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Remove,
            Base == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        {
            base.value._removeFirst()
        }

        @inlinable
        public mutating func last<Resource: Memory.Growable & ~Copyable>() -> Element
        where
            Tag == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Remove,
            Base == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        {
            base.value._removeLast()
        }

        @inlinable
        public mutating func all<Resource: Memory.Growable & ~Copyable>()
        where
            Tag == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Remove,
            Base == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear
        {
            base.value._removeAll()
        }
    }

    extension Buffer.Linear where S: Store.Ledgered.`Protocol` & ~Copyable {

        @inlinable
        public mutating func removeAll() {
            storage.initialization = header.initialization
            _removeAll()
        }
    }
#endif
