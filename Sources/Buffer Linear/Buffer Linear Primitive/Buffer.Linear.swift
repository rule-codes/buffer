#if Linear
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
                S.linearDeinitializeAll(count: &count, storage: &storage)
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
                position += .one
            }
            header.count = .zero
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public static func append(
            _ element: consuming S.Element,
            header: inout Header,
            storage: inout S
        ) {
            S.linearAppend(consume element, count: &header.count, storage: &storage)
        }

        @inlinable
        public static func remove(
            from position: Buffer.Position,
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            switch position {
            case .front: S.linearRemoveFirst(count: &header.count, storage: &storage)
            case .back: S.linearConsumeBack(count: &header.count, storage: &storage)
            }
        }

        @inlinable
        public static func remove(
            at index: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            S.linearRemove(at: index, count: &header.count, storage: &storage)
        }

        @inlinable
        public static func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) {
            S.linearInsert(consume element, at: index, count: &header.count, storage: &storage)
        }

        @inlinable
        public static func remove(
            range: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) {
            S.linearRemove(range: range, count: &header.count, storage: &storage)
        }

        @unsafe
        @inlinable
        public static func close(
            emptied range: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) {
            S.linearClose(emptied: range, count: &header.count, storage: &storage)
        }

        @inlinable
        public static func replace<E: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift::Error>(
            range: Swift.Range<Index<E>>,
            upTo newCount: Tagged<E, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            precondition(range.upperBound <= header.count.map(Ordinal.init), "Range out of bounds")
            let following = S.linearFollowing(range.upperBound, count: header.count)
            var filled = Tagged<E, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
            let kept = filled.add.saturating(following)
            precondition(newCount <= storage.capacity.subtract.saturating(kept), "Replacement past the capacity")
            storage.deinitialize(range: range)
            let opened = range.lowerBound + newCount
            storage.moveInitialize(from: range.upperBound, to: opened, count: following)
            defer {
                storage.moveInitialize(from: opened, to: filled.map(Ordinal.init), count: following)
                header.count = filled.add.saturating(following)
            }
            try storage.append(count: &filled, addingCapacity: newCount, initializingWith: body)
        }

        @inlinable
        public static func replace(
            at index: Index<S.Element>,
            with newElement: consuming S.Element,
            storage: inout S
        ) -> S.Element {
            S.linearReplace(at: index, with: consume newElement, storage: &storage)
        }

        @inlinable
        public static func swap(
            at i: Index<S.Element>,
            with j: Index<S.Element>,
            storage: inout S
        ) {
            S.linearSwap(at: i, with: j, storage: &storage)
        }

        @inlinable
        public static func deinitialize(
            header: inout Header,
            storage: inout S
        ) {
            S.linearDeinitializeAll(count: &header.count, storage: &storage)
        }

        @inlinable
        public static func truncate(
            to newCount: Tagged<S.Element, Cardinal>,
            header: inout Header,
            storage: inout S
        ) {
            S.linearTruncate(to: newCount, count: &header.count, storage: &storage)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            capacity: Tagged<E, Cardinal>,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var storage = Storage<Memory.Allocator<Resource>>.Contiguous<E>.create(
                minimumCapacity: capacity
            )

            var header = Self.Header()
            do throws(Failure) {
                try storage.edit(count: &header.count) { (output: inout Span<E>.Output) throws(Failure) in
                    try initializer(&output)
                }
            } catch {
                storage.deinitialize(range: .zero..<header.count.map(Ordinal.init))
                throw error
            }
            self.init(header: header, storage: storage)
        }

        @inlinable
        public mutating func edit<E: ~Copyable, Failure: Swift::Error, R: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ body: (inout Span<E>.Output) throws(Failure) -> R
        ) throws(Failure) -> R where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {

            return try storage.edit(count: &header.count, body)
        }

        @inlinable
        public mutating func append<E: ~Copyable, Failure: Swift::Error, Resource: Memory.Growable & ~Copyable>(
            addingCapacity: Tagged<E, Cardinal>,
            initializingWith initializer: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            let required = header.count.add.saturating(addingCapacity)
            if required > storage.capacity {
                _growTo(required)
            }

            try storage.append(count: &header.count, addingCapacity: addingCapacity) {
                (output: inout Span<E>.Output) throws(Failure) in
                try initializer(&output)
            }
        }

        @inlinable
        public mutating func replace<E: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift::Error>(
            range: Swift.Range<Index<E>>,
            upTo newCount: Tagged<E, Cardinal>,
            initializingWith body: (inout Span<E>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            let following = S.linearFollowing(range.upperBound, count: header.count)
            _makeRoom(
                for: Tagged<E, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
                    .add.saturating(newCount)
                    .add.saturating(following)
            )
            try Self.replace(range: range, upTo: newCount, header: &header, storage: &storage, initializingWith: body)
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public subscript(_ index: Index<S.Element>) -> S.Element {
            _read {
                yield storage[index]
            }
            _modify {
                yield &storage[index]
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
            var newStorage = Storage<Memory.Allocator<Resource>>.Contiguous<E>.create(
                minimumCapacity: header.count
            )
            Self.copy(header: header, source: storage, to: &newStorage)
            var newHeader = Self.Header()
            newHeader.count = header.count
            return Self(header: newHeader, storage: newStorage)
        }

        @inlinable
        public func clone<E, Resource: Memory.Growable & ~Copyable>(capacity: Tagged<E, Cardinal>) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<E>, E: Copyable {
            precondition(
                capacity >= header.count,
                "Buffer.Linear.clone(capacity:): capacity must be >= count"
            )
            var newStorage = Storage<Memory.Allocator<Resource>>.Contiguous<E>.create(
                minimumCapacity: capacity
            )
            Self.copy(header: header, source: storage, to: &newStorage)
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
                slot += .one
            }
        }
    }

    extension Buffer.Linear where S: ~Copyable {

        @inlinable
        public mutating func reallocate<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<E, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            precondition(
                newCapacity >= header.count,
                "Buffer.Linear.reallocate(capacity:): capacity must be >= count"
            )
            _growTo(newCapacity)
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
            var prefixStorage = S.create(minimumCapacity: prefixCount)
            var remainderStorage = S.create(minimumCapacity: remainderCount)

            var sourceSlot: Index<Element> = .zero
            let prefixEnd = prefixCount.map(Ordinal.init)
            while sourceSlot < prefixEnd {
                prefixStorage.initialize(at: sourceSlot, to: source.storage.move(at: sourceSlot))
                sourceSlot += Tagged<Element, Cardinal>.one
            }

            var remainderSlot: Index<Element> = .zero
            let sourceEnd = source.header.count.map(Ordinal.init)
            while sourceSlot < sourceEnd {
                remainderStorage.initialize(
                    at: remainderSlot,
                    to: source.storage.move(at: sourceSlot)
                )
                sourceSlot += Tagged<Element, Cardinal>.one
                remainderSlot += Tagged<Element, Cardinal>.one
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
