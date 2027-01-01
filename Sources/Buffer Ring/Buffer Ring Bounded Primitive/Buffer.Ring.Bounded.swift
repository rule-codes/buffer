#if Ring
    public import Buffer
    public import Buffer_Storage
    public import Cardinal
    import Carrier
    import Cyclic
    import Difference
    public import Index
    import Iterator
    public import Memory
    import Memory_Small
    import Ordinal
    import Ownership
    import Property
    import Sequence
    public import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer.Ring where S: ~Copyable {

        @frozen
        public struct Bounded: ~Copyable {
            // TRACKING: rule-codes/toolchain-issues#9
            public typealias Element = S.Element

            @usableFromInline
            var ring: Buffer.Ring

            @inlinable
            package init(ring: consuming Buffer.Ring) {
                self.ring = ring
            }
        }
    }

    extension Buffer.Ring.Bounded: Sendable
    where S: Store.`Protocol` & ~Copyable & Sendable {}

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity,
            @Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring.Builder _ builder: () ->
                Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            var dynamic = builder()
            guard dynamic.count <= minimumCapacity.count else {
                throw .capacityExceeded
            }
            self.init(minimumCapacity: minimumCapacity)
            while let element = dynamic.pop(from: .front) {
                _ = self.push(element, to: .back)
            }
        }

        @inlinable
        public init<E: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<E, Cardinal>,
            @Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring.Builder _ builder: () ->
                Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<E> {
            try self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity), builder)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public var checkpoint: Buffer.Ring.Checkpoint {
            ring.checkpoint
        }

        @inlinable
        public mutating func restore(to checkpoint: Buffer.Ring.Checkpoint) -> Bool {
            ring.restore(to: checkpoint)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(ring: Buffer.Ring(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        public init?<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>,
            head: Index<Element>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity), head: head)
        }

        @inlinable
        public init?<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity,
            head: Index<Element>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: minimumCapacity)
            guard head == .zero || head < capacity.map(Ordinal.init) else { return nil }
            ring.header.head = head
        }

        @inlinable
        public mutating func reallocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            ring.reallocate(capacity: newCapacity)
        }

        @inlinable
        public mutating func reallocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            reallocate(capacity: S.Capacity(stopping: newCapacity))
        }

        @inlinable
        public var head: Index<S.Element> { ring.head }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { ring.count }

        @inlinable
        public var capacity: Tagged<S.Element, Cardinal> { ring.capacity }

        @inlinable
        public var isEmpty: Bool { ring.isEmpty }

        @inlinable
        public var isFull: Bool { ring.isFull }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        @discardableResult
        public mutating func push(
            _ element: consuming S.Element,
            to position: Buffer.Position
        ) -> S.Element? {
            guard !isFull else { return element }
            Buffer.Ring.push(consume element, to: position, header: &ring.header, storage: &ring.storage)
            return nil
        }

        @inlinable
        public mutating func pop(from position: Buffer.Position) -> S.Element? {
            ring.pop(from: position)
        }

        @inlinable
        public mutating func removeAll() {
            ring.removeAll()
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        @discardableResult
        public mutating func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>
        ) -> S.Element? {
            guard index <= count.map(Ordinal.init), !isFull else { return element }
            Buffer.Ring.insert(consume element, at: index, header: &ring.header, storage: &ring.storage)
            return nil
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element? {
            ring.remove(at: index)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) -> Bool {
            ring.remove(range: range)
        }

        @inlinable
        public mutating func rotate(to newStart: Index<S.Element>) -> Bool {
            ring.rotate(to: newStart)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) -> Bool {
            unsafe ring.close(emptied: range)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public func peek<R: ~Copyable>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R? {
            ring.peek(at: position, body)
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element? where S.Element: Copyable {
            peek(at: position) { $0 }
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            clone(capacity: S.Capacity(clamping: capacity))
        }

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>(
            capacity: Tagged<Element, Cardinal>
        ) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            clone(capacity: S.Capacity(stopping: capacity))
        }

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>(
            capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        ) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            Self(ring: ring.clone(capacity: capacity))
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public func forEach(_ body: (borrowing S.Element) -> Void) {
            ring.forEach(body)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element? { peek(at: .front) }

        @inlinable
        public var back: S.Element? { peek(at: .back) }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        public init<Element, Resource: Memory.Growable & ~Copyable>(
            _ elements: [Element],
            capacity: UInt
        ) throws(Self.Error) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard UInt(bitPattern: elements.count) <= capacity else { throw .capacityExceeded }
            let checked: S.Capacity
            do throws(S.Error) {
                checked = try S.Capacity(Tagged<Element, Cardinal>(capacity))
            } catch {
                throw .overflow
            }
            var buffer = Self(minimumCapacity: checked)
            for element in elements {
                _ = buffer.push(element, to: .back)
            }
            self = buffer
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @usableFromInline
        package mutating func _drain(_ body: (consuming S.Element) -> Void) {
            ring._drain(body)
        }
    }

    extension Buffer.Ring.Bounded where S: ~Copyable {

        @inlinable
        @_lifetime(borrow self)
        public func span<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::Span<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            ring.span(from: index)
        }

        @inlinable
        @_lifetime(&self)
        public mutating func mutableSpan<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::MutableSpan<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            ring.mutableSpan(from: index)
        }

        @inlinable
        public mutating func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try Buffer.Ring.replace(range: range, upTo: newCount, header: &ring.header, storage: &ring.storage, initializingWith: body)
        }

        @inlinable
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard newCount <= capacity.subtract.saturating(count) else { return false }
            try ring.append(upTo: S.Capacity(clamping: newCount), initializingWith: body)
            return true
        }

        @inlinable
        public mutating func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard newCount <= capacity.subtract.saturating(count) else { return false }
            try ring.prepend(upTo: S.Capacity(clamping: newCount), initializingWith: body)
            return true
        }
    }
#endif
