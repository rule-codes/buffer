#if Linked
    public import Buffer_Storage
    public import Buffer
    public import Buffer_Sharing
    public import Cardinal
    public import Memory
    internal import Storage
    public import Store
    public import Tagged

    extension Buffer where S: ~Copyable {

        @frozen
        public struct Linked<let N: Int>: ~Copyable {

            @usableFromInline
            package var storage: S

            @usableFromInline
            package var head: Store.Generational.Handle?

            @usableFromInline
            package var tail: Store.Generational.Handle?

            @usableFromInline
            package var _count: Int

            @usableFromInline
            package var _capacity: Int

            @inlinable
            package init(storage: consuming S, capacity: Int) {
                self.storage = storage
                self.head = nil
                self.tail = nil
                self._count = 0
                self._capacity = capacity
            }
        }
    }

    extension Buffer.Linked where S: ~Copyable {

        @inlinable
        public var count: Int { _count }

        @inlinable
        public var isEmpty: Bool { _count == 0 }

        @inlinable
        public var capacity: Int { _capacity }

        @inlinable
        public var isFull: Bool { _count == _capacity }
    }

    extension Buffer.Linked where S: ~Copyable {

        @inlinable
        var _filled: Cardinal { Cardinal(UInt(bitPattern: _count)) }

        @inlinable
        static func _slots(for minimumCapacity: Cardinal) -> Cardinal {
            N < 1 ? .one : Swift::max(minimumCapacity, .one)
        }

        @inlinable
        func _slots(growingTo minimumCapacity: Cardinal) -> Cardinal? {
            let current = Cardinal(UInt(bitPattern: _capacity))
            guard N >= 1, current < minimumCapacity else { return nil }
            return Swift::max(minimumCapacity, current.add.saturating(current), Cardinal(4))
        }
    }

    extension Buffer.Linked: Copyable where S: Copyable {}

    extension Buffer.Linked: Sendable where S: Sendable {}

    extension Buffer.Linked where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable>()
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>> {
            let storage = S.opening(single: N < 1)
            let capacity = Int(bitPattern: storage.capacity)
            self.init(storage: storage, capacity: capacity)
        }

        @inlinable
        public init<E: ~Copyable>(minimumCapacity: Index<E>.Count) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>> {
            let slots = Self._slots(for: minimumCapacity.underlying)
            let storage: S
            do throws(Memory.Pool.Error) {
                storage = try S(slotCapacity: Tagged(_unchecked: slots))
            } catch {
                throw .overflow
            }
            self.init(storage: storage, capacity: Int(bitPattern: slots))
        }

        @inlinable
        package mutating func _growTo<E: ~Copyable>(_ minimumCapacity: Cardinal) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>> {
            guard let slots = _slots(growingTo: minimumCapacity) else { return }
            do throws(Memory.Pool.Error) {
                try storage.reserve(minimum: Tagged(_unchecked: slots))
            } catch {
                throw .overflow
            }
            _capacity = Int(bitPattern: slots)
        }

        @inlinable
        public mutating func reserve<E: ~Copyable>(minimum minimumCapacity: Index<E>.Count) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>> {
            try _growTo(minimumCapacity.underlying)
        }

        @inlinable
        public mutating func reserve<E: ~Copyable>(additional: Index<E>.Count) throws(Self.Error)
        where S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>> {
            try _growTo(_filled.add.saturating(additional.underlying))
        }

        @inlinable
        @discardableResult
        public mutating func push<E: ~Copyable>(_ element: consuming E, to position: Buffer.Position) -> E?
        where
            S == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>
        {
            if isFull {
                do throws(Self.Error) {
                    try _growTo(_filled.add.saturating(.one))
                } catch {
                    return element
                }
            }
            guard !isFull else { return element }
            _link(element, at: position)
            return nil
        }

    }

    extension Buffer.Linked where S: ~Copyable {

        @inlinable
        public init<E>()
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            let store = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>.opening(single: N < 1)
            let capacity = Int(bitPattern: store.capacity)
            self.init(storage: .init(store), capacity: capacity)
        }

        @inlinable
        public init<E>(minimumCapacity: Index<E>.Count) throws(Self.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            let slots = Self._slots(for: minimumCapacity.underlying)
            let store: Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>
            do throws(Memory.Pool.Error) {
                store = try .init(slotCapacity: Tagged(_unchecked: slots))
            } catch {
                throw .overflow
            }
            self.init(storage: .init(store), capacity: Int(bitPattern: slots))
        }

        @inlinable
        public init<E: ~Copyable>()
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            let store = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>.opening(single: N < 1)
            let capacity = Int(bitPattern: store.capacity)
            self.init(storage: .init(store), capacity: capacity)
        }

        @inlinable
        public init<E: ~Copyable>(minimumCapacity: Index<E>.Count) throws(Self.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            let slots = Self._slots(for: minimumCapacity.underlying)
            let store: Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>
            do throws(Memory.Pool.Error) {
                store = try .init(slotCapacity: Tagged(_unchecked: slots))
            } catch {
                throw .overflow
            }
            self.init(storage: .init(store), capacity: Int(bitPattern: slots))
        }

        @inlinable
        package mutating func _growTo<E: ~Copyable>(_ minimumCapacity: Cardinal) throws(Self.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            guard let slots = _slots(growingTo: minimumCapacity) else { return }
            do throws(Memory.Pool.Error) {
                try storage.reserve(minimum: Tagged(_unchecked: slots))
            } catch {
                throw .overflow
            }
            _capacity = Int(bitPattern: slots)
        }

        @inlinable
        public mutating func reserve<E: ~Copyable>(minimum minimumCapacity: Index<E>.Count) throws(Self.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            try _growTo(minimumCapacity.underlying)
        }

        @inlinable
        public mutating func reserve<E: ~Copyable>(additional: Index<E>.Count) throws(Self.Error)
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            try _growTo(_filled.add.saturating(additional.underlying))
        }

        @inlinable
        @discardableResult
        public mutating func push<E: ~Copyable>(_ element: consuming E, to position: Buffer.Position) -> E?
        where
            S == Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<E>.Node<N>>>.Shared
        {
            if isFull {
                do throws(Self.Error) {
                    try _growTo(_filled.add.saturating(.one))
                } catch {
                    return element
                }
            }
            guard !isFull else { return element }
            _link(element, at: position)
            return nil
        }

    }

    extension Buffer.Linked where S: ~Copyable {

        @inlinable
        public func iterator<E: Copyable>() -> [E].Iterator
        where S: Store.Generational.`Protocol`, S.Element == Buffer<E>.Node<N> {
            var elements: [E] = []
            forEach { (element: borrowing E) in elements.append(copy element) }
            return elements.makeIterator()
        }

        @inlinable
        public func first<E: Copyable>() -> E?
        where S: Store.Generational.`Protocol`, S.Element == Buffer<E>.Node<N> {
            peek(at: .front) { (element: borrowing E) in copy element }
        }

        @inlinable
        public func last<E: Copyable>() -> E?
        where S: Store.Generational.`Protocol`, S.Element == Buffer<E>.Node<N> {
            peek(at: .back) { (element: borrowing E) in copy element }
        }
    }

    extension Buffer.Linked: Swift.Equatable where S: Swift.Equatable {}
    extension Buffer.Linked: Swift.Hashable where S: Swift.Hashable {}
#endif
