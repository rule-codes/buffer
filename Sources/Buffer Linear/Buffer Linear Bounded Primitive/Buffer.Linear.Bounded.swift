#if Linear
    public import Buffer_Storage
    public import Buffer
    public import Cardinal
    import Finite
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
                var count = header.count
                S.linearTruncate(to: .zero, count: &count, storage: &storage)
            }
        }
    }

    extension Buffer.Linear.Bounded: Sendable
    where S: Store.`Protocol` & ~Copyable & Sendable {}

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity,
            @Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear.Builder _ builder: ()
                -> Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var dynamic = builder()
            guard dynamic.count <= minimumCapacity.count else {
                throw .capacityExceeded
            }
            self.init(minimumCapacity: minimumCapacity)
            while let element = dynamic.remove(from: .front) {
                _ = self.append(element)
            }
        }

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>,
            @Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear.Builder _ builder: ()
                -> Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity), builder)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @usableFromInline
        package mutating func _drain(_ body: (consuming S.Element) -> Void) {
            var position: Index<S.Element> = .zero
            let end = header.count.map(Ordinal.init)
            while position < end {
                body(storage.move(at: position))
                position = position.successor.saturating()
            }
            header.count = .zero
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            capacity: Tagged<E, Cardinal>,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try self.init(capacity: S.Capacity(stopping: capacity), initializingWith: initializer)
        }

        @inlinable
        public init<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var storage = S(minimumCapacity: capacity)

            var header = Buffer.Linear.Header()
            do throws(Failure) {
                try unsafe storage.append(count: &header.count, addingCapacity: capacity.count) { output throws(Failure) in
                    try initializer(&output)
                }
            } catch {
                S.linearTruncate(to: .zero, count: &header.count, storage: &storage)
                throw error
            }
            self.init(header: header, storage: storage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public mutating func edit<E: ~Copyable, Failure: Swift::Error, R: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ body: (inout Span<E>.Output) throws(Failure) -> R
        ) throws(Failure) -> R where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try unsafe storage.edit(count: &header.count, body)
        }

        @inlinable
        public mutating func append<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            addingCapacity: Tagged<E, Cardinal>,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            guard addingCapacity <= storage.capacity.subtract.saturating(header.count) else { return false }
            try unsafe storage.append(count: &header.count, addingCapacity: addingCapacity, initializingWith: initializer)
            return true
        }

        @inlinable
        public mutating func replace<E: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift::Error>(
            range: Swift.Range<Index<E>>,
            upTo newCount: Tagged<E, Cardinal>,
            initializingWith body: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try Buffer.Linear._replace(
                range: range,
                upTo: newCount,
                count: &header.count,
                storage: &storage,
                initializingWith: body
            )
        }

        @inlinable
        public mutating func reallocate<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<E, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            reallocate(capacity: S.Capacity(stopping: newCapacity))
        }

        @inlinable
        public mutating func reallocate<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var newStorage = S(minimumCapacity: S.Capacity(clamping: Swift.max(newCapacity.count, header.count)))
            unsafe storage.move(to: &newStorage, count: header.count)
            storage = newStorage
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            clone(capacity: S.Capacity(clamping: storage.capacity))
        }

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>(capacity: Tagged<E, Cardinal>) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            clone(capacity: S.Capacity(stopping: capacity))
        }

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            var newStorage = S(minimumCapacity: S.Capacity(clamping: Swift.max(capacity.count, header.count)))
            unsafe storage.copy(to: &newStorage, count: header.count)
            return Self(header: header, storage: newStorage)
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public func forEach<E: Swift::Error>(_ body: (borrowing S.Element) throws(E) -> Void) throws(E) {
            var slot: Index<S.Element> = .zero
            let end = header.count.map(Ordinal.init)
            while slot < end {
                try body(storage[slot])
                slot = slot.successor.saturating()
            }
        }
    }

    extension Buffer.Linear.Bounded where S: ~Copyable {

        @inlinable
        public init<E, Resource: Memory.Growable & ~Copyable>(_ elements: [E], capacity: UInt) throws(Self.Error)
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            guard UInt(bitPattern: elements.count) <= capacity else { throw .capacityExceeded }
            let checked: S.Capacity
            do throws(S.Error) {
                checked = try S.Capacity(Tagged<E, Cardinal>(capacity))
            } catch {
                throw .overflow
            }
            var buffer = Self(minimumCapacity: checked)
            for element in elements {
                _ = buffer.append(element)
            }
            self = buffer
        }
    }
#endif
