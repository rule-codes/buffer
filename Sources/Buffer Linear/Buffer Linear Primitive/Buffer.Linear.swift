#if Linear
    public import Buffer_Storage
    public import Cardinal
    import Finite
    public import Index
    public import Memory
    import Memory_Small
    public import Ordinal
    import Ownership
    public import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer where S: Store.`Protocol`, S: ~Copyable {

        @frozen
        public struct Linear: ~Copyable {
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

    extension Buffer.Linear: Sendable
    where S: Store.`Protocol` & ~Copyable & Sendable {}

    extension Buffer.Linear where S: ~Copyable {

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

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        static func _replace<E: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift::Error>(
            range: Swift.Range<Index<E>>,
            upTo newCount: Tagged<E, Cardinal>,
            count: inout Tagged<E, Cardinal>,
            storage: inout S,
            initializingWith body: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            guard range.upperBound <= count.map(Ordinal.init) else { return false }
            let following = S.linearFollowing(range.upperBound, count: count)
            var filled = Tagged<E, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
            let kept = filled.add.saturating(following)
            guard newCount <= storage.capacity.subtract.saturating(kept) else { return false }
            storage.deinitialize(range: range)
            let opened = range.lowerBound.advance.saturating(by: newCount)
            storage.moveInitialize(from: range.upperBound, to: opened, count: following)
            defer {
                storage.moveInitialize(from: opened, to: filled.map(Ordinal.init), count: following)
                count = filled.add.saturating(following)
            }
            try unsafe storage.append(count: &filled, addingCapacity: newCount, initializingWith: body)
            return true
        }
    }

    extension Buffer.Linear where S: ~Copyable {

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

            var header = Self.Header()
            do throws(Failure) {
                try unsafe storage.edit(count: &header.count) { (output: inout Span<E>.Output) throws(Failure) in
                    try initializer(&output)
                }
            } catch {
                S.linearTruncate(to: .zero, count: &header.count, storage: &storage)
                throw error
            }
            self.init(header: header, storage: storage)
        }

        @inlinable
        public mutating func edit<E: ~Copyable, Failure: Swift::Error, R: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ body: (inout Span<E>.Output) throws(Failure) -> R
        ) throws(Failure) -> R where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {

            return try unsafe storage.edit(count: &header.count, body)
        }

        @inlinable
        public mutating func append<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            addingCapacity: Tagged<E, Cardinal>,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try append(addingCapacity: S.Capacity(stopping: addingCapacity), initializingWith: initializer)
        }

        @inlinable
        public mutating func append<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            addingCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            let required = header.count.add.saturating(addingCapacity.count)
            if required > storage.capacity {
                _growTo(required)
            }

            try unsafe storage.append(count: &header.count, addingCapacity: addingCapacity.count) {
                (output: inout Span<E>.Output) throws(Failure) in
                try initializer(&output)
            }
        }

        @inlinable
        public mutating func replace<E: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift::Error>(
            range: Swift.Range<Index<E>>,
            upTo newCount: Tagged<E, Cardinal>,
            initializingWith body: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try replace(range: range, upTo: S.Capacity(stopping: newCount), initializingWith: body)
        }

        @inlinable
        public mutating func replace<E: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift::Error>(
            range: Swift.Range<Index<E>>,
            upTo newCount: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity,
            initializingWith body: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            guard range.upperBound <= header.count.map(Ordinal.init) else { return false }
            let following = S.linearFollowing(range.upperBound, count: header.count)
            _makeRoom(
                for: Tagged<E, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
                    .add.saturating(newCount.count)
                    .add.saturating(following)
            )
            return try Self._replace(range: range, upTo: newCount.count, count: &header.count, storage: &storage, initializingWith: body)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public subscript(_ index: Index<S.Element>) -> S.Element {
            _read {
                yield unsafe storage[index, below: header.count]
            }
            _modify {
                yield unsafe &storage[index, below: header.count]
            }
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public var substrate: S {
            _read { yield storage }
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            var newStorage = S(minimumCapacity: S.Capacity(clamping: header.count))
            unsafe storage.copy(to: &newStorage, count: header.count)
            var newHeader = Self.Header()
            newHeader.count = header.count
            return Self(header: newHeader, storage: newStorage)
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
            var newHeader = Self.Header()
            newHeader.count = header.count
            return Self(header: newHeader, storage: newStorage)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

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

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public mutating func reallocate<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            _growTo(Swift.max(newCapacity.count, header.count))
        }

        @inlinable
        public mutating func reallocate<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<E, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            reallocate(capacity: S.Capacity(stopping: newCapacity))
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public consuming func split<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            maximum: Tagged<Element, Cardinal>
        ) -> Split where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            var source = consume self
            let prefixCount = maximum < source.header.count ? maximum : source.header.count
            let remainderCount = source.header.count.subtract.saturating(prefixCount)
            var prefixStorage = S(minimumCapacity: S.Capacity(clamping: prefixCount))
            var remainderStorage = S(minimumCapacity: S.Capacity(clamping: remainderCount))

            var sourceSlot: Index<Element> = .zero
            let prefixEnd = prefixCount.map(Ordinal.init)
            while sourceSlot < prefixEnd {
                prefixStorage.initialize(at: sourceSlot, to: source.storage.move(at: sourceSlot))
                sourceSlot = sourceSlot.successor.saturating()
            }

            var remainderSlot: Index<Element> = .zero
            let sourceEnd = source.header.count.map(Ordinal.init)
            while sourceSlot < sourceEnd {
                remainderStorage.initialize(
                    at: remainderSlot,
                    to: source.storage.move(at: sourceSlot)
                )
                sourceSlot = sourceSlot.successor.saturating()
                remainderSlot = remainderSlot.successor.saturating()
            }

            source.header.count = .zero

            var prefixHeader = Self.Header()
            prefixHeader.count = prefixCount
            var remainderHeader = Self.Header()
            remainderHeader.count = remainderCount
            return Split(
                prefix: Self(header: prefixHeader, storage: prefixStorage),
                remainder: Self(header: remainderHeader, storage: remainderStorage)
            )
        }
    }
#endif
