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

        @usableFromInline
        mutating func _removeFirst<E: ~Copyable, Resource: Memory.Growable & ~Copyable>() -> E
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            Buffer.Linear.remove(from: .front, header: &header, storage: &storage)
        }

        @usableFromInline
        mutating func _removeLast<E: ~Copyable, Resource: Memory.Growable & ~Copyable>() -> E
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            Buffer.Linear.remove(from: .back, header: &header, storage: &storage)
        }

        @usableFromInline
        mutating func _removeAll<E: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            Buffer.Linear.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public var peek: Property<Buffer<S>.Linear.Peek, Self>.Borrow.Typed<S.Element> {
            _read {
                yield Property<Buffer<S>.Linear.Peek, Self>.Borrow.Typed<S.Element>(self)
            }
        }

        @inlinable
        public var remove: Property<Buffer<S>.Linear.Remove, Self>.Inout.Typed<S.Element> {
            mutating _read {
                yield.init(&self)
            }
            mutating _modify {
                var view: Property<Buffer<S>.Linear.Remove, Self>.Inout.Typed<S.Element> = .init(&self)
                yield &view
            }
        }
    }

    extension Property.Inout.Typed where Base: ~Copyable, Element: ~Copyable {

        @inlinable
        public mutating func first<Resource: Memory.Growable & ~Copyable>() -> Element
        where
            Tag == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Remove,
            Base == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded
        {
            base.value._removeFirst()
        }

        @inlinable
        public mutating func last<Resource: Memory.Growable & ~Copyable>() -> Element
        where
            Tag == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Remove,
            Base == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded
        {
            base.value._removeLast()
        }

        @inlinable
        public mutating func all<Resource: Memory.Growable & ~Copyable>()
        where
            Tag == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Remove,
            Base == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded
        {
            base.value._removeAll()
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

            storage.withOutputSpan(addingCapacity: minimumCapacity) { output in
                body(&output)
            }
            var header = Buffer.Linear.Header(capacity: minimumCapacity)
            header.count = storage.initialization.count
            self.init(header: header, storage: storage)
        }
    }
#endif
