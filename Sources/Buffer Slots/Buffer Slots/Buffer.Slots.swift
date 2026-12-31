#if Slots
    import Affine
    public import Buffer
    import Cardinal
    import Carrier
    public import Index
    public import Memory
    public import Memory_Small
    import Ordinal
    import Property
    import Storage
    public import Store
    import Tagged

    extension Buffer where S: Store.`Protocol`, S: ~Copyable {

        @frozen
        public struct Slots: ~Copyable {

            @usableFromInline
            var header: Header

            @usableFromInline
            var storage: S

            @inlinable
            package init(header: Header, storage: consuming S) {
                self.header = header
                self.storage = storage
            }
        }
    }

    extension Buffer.Slots: Sendable where S: Sendable {}

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        public func metadata<M, E: ~Copyable>(at slot: Index<E>) throws(Self.Error) -> M
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            guard slot.retag(M.self) < storage.lanes.capacity else { throw .bounds }
            return storage.lanes[slot.retag(M.self)]
        }

        @inlinable
        public mutating func set<M, E: ~Copyable>(metadata value: M, at slot: Index<E>) throws(Self.Error)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            guard slot.retag(M.self) < storage.lanes.capacity else { throw .bounds }
            storage.lanes[slot.retag(M.self)] = value
        }
    }

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        public mutating func initialize<M: BitwiseCopyable, E: ~Copyable>(
            to value: consuming E,
            at slot: Index<E>
        ) throws(Self.Error)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            guard slot < storage.elements.capacity else { throw .bounds }
            storage.initialize(at: slot, to: value)
        }

        @inlinable
        public mutating func move<M: BitwiseCopyable, E: ~Copyable>(at slot: Index<E>) throws(Self.Error) -> E
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            guard slot < storage.elements.capacity else { throw .bounds }
            return storage.move(at: slot)
        }

        @inlinable
        public mutating func deinitialize<M: BitwiseCopyable, E: ~Copyable>(at slot: Index<E>) throws(Self.Error)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            _ = try move(at: slot)
        }
    }

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        public mutating func fill<M: BitwiseCopyable, E: ~Copyable>(metadata value: M)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            storage.lanes.fill(with: value)
        }

        @inlinable
        public mutating func deinitialize<M, E: ~Copyable>(where isOccupied: (M) -> Bool)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            var slot: Index<E> = .zero
            let end = header.capacity.map(Ordinal.init)
            while slot < end {
                if isOccupied(storage.lanes[slot.retag(M.self)]) {
                    _ = storage.move(at: slot)
                }
                slot = slot.successor.saturating()
            }
        }
    }

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        @unsafe
        public func withUnsafeBufferPointer<M: BitwiseCopyable, E: ~Copyable, R, Failure: Swift::Error>(
            _ body: (UnsafeBufferPointer<M>) throws(Failure) -> R
        ) throws(Failure) -> R
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            func read(_ lanes: borrowing Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>) throws(Failure) -> R {
                let span = lanes.span(count: header.capacity.retag(M.self))
                return try span.withUnsafeBufferPointer { buffer throws(Failure) -> R in
                    try unsafe body(buffer)
                }
            }
            return try read(storage.lanes)
        }

        @inlinable
        @unsafe
        public mutating func withUnsafeMutableBufferPointer<
            M: BitwiseCopyable,
            E: ~Copyable,
            R,
            Failure: Swift::Error
        >(
            _ body: (UnsafeMutableBufferPointer<M>) throws(Failure) -> R
        ) throws(Failure) -> R
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            var span = storage.lanes.mutableSpan(count: header.capacity.retag(M.self))
            return try span.withUnsafeMutableBufferPointer { buffer throws(Failure) -> R in
                try unsafe body(buffer)
            }
        }

        @inlinable
        @unsafe
        public mutating func payloads<
            M: BitwiseCopyable,
            E: BitwiseCopyable,
            R,
            Failure: Swift::Error
        >(
            _ body: (UnsafeMutableBufferPointer<E>) throws(Failure) -> R
        ) throws(Failure) -> R
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            var span = storage.elements.mutableSpan(count: header.capacity)
            return try span.withUnsafeMutableBufferPointer { buffer throws(Failure) -> R in
                try unsafe body(buffer)
            }
        }

    }

    extension Buffer.Slots where S: ~Copyable {

        @inlinable
        public init<M: BitwiseCopyable, E: ~Copyable>(
            capacity: Tagged<E, Cardinal>,
            metadataInitial: M
        ) throws(Self.Error)
        where
            S == Store.Split<
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>,
                Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
            >
        {
            let slots: (lanes: __StorageContiguousCapacity<M>, elements: __StorageContiguousCapacity<E>)
            do throws(__StorageContiguousError) {
                slots = (try .init(capacity.retag(M.self)), try .init(capacity))
            } catch {
                throw .overflow
            }
            var lanes = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<M>(minimumCapacity: slots.lanes)
            let elements = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>(minimumCapacity: slots.elements)
            lanes.fill(with: metadataInitial)
            self.init(header: Header(capacity: capacity), storage: Store.Split(lanes: lanes, elements: elements))
        }

        @inlinable
        public var capacity: Tagged<S.Element, Cardinal> { header.capacity }
    }

    extension Buffer.Slots: Swift.Equatable where S: Swift.Equatable {}
    extension Buffer.Slots: Swift.Hashable where S: Swift.Hashable {}
#endif
