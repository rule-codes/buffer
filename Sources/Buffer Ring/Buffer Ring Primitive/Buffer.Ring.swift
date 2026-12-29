#if Ring
    public import Buffer_Storage
    public import Cardinal
    import Carrier
    public import Cyclic
    import Difference
    public import Index
    import Iterator
    public import Memory
    public import Ordinal
    import Ownership
    import Property
    import Sequence
    public import Span
    public import Storage
    public import Store
    public import Tagged

    extension Buffer where S: Store.`Protocol`, S: ~Copyable {

        @frozen
        public struct Ring: ~Copyable {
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
                header.initialization.forEach { range in
                    storage.deinitialize(range: range)
                }
            }
        }
    }

    extension Buffer.Ring: Sendable
    where S: Store.`Protocol` & ~Copyable & Sendable {}

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public var checkpoint: Checkpoint {
            Checkpoint(head: header.head, count: header.count, capacity: header.capacity)
        }

        @inlinable
        public mutating func restore(to checkpoint: Checkpoint) -> Bool {
            Self.restore(to: checkpoint, header: &header, storage: &storage)
        }

        @inlinable
        package static func restore(
            to checkpoint: Checkpoint,
            header: inout Header,
            storage: inout S
        ) -> Bool {
            guard
                checkpoint.capacity == header.capacity,
                checkpoint.head == header.head,
                checkpoint.count <= header.count
            else { return false }
            while header.count > checkpoint.count {
                _ = _takeBack(header: &header, storage: &storage)
            }
            return true
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        static func _pushBack(
            _ element: consuming S.Element,
            header: inout Header,
            storage: inout S
        ) {
            let tail = header._slot(at: header.count)

            storage.initialize(at: tail, to: consume element)

            header.count = header.count.add.saturating(.one)

        }

        @inlinable
        static func _takeFront(
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            let element = storage.move(at: header.head)

            header.head = Cyclic.Group.successor(of: header.head, modulus: header._modulus)

            header.count = header.count.subtract.saturating(.one)

            return element
        }

        @inlinable
        static func _pushFront(
            _ element: consuming S.Element,
            header: inout Header,
            storage: inout S
        ) {
            header.head = Cyclic.Group.predecessor(of: header.head, modulus: header._modulus)

            storage.initialize(at: header.head, to: consume element)

            header.count = header.count.add.saturating(.one)

        }

        @inlinable
        static func _takeBack(
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            let element = storage.move(at: header._end(.back))
            header.count = header.count.subtract.saturating(.one)
            return element
        }

        @inlinable
        package static func push(
            _ element: consuming S.Element,
            to position: Buffer.Position,
            header: inout Header,
            storage: inout S
        ) {
            switch position {
            case .front: _pushFront(consume element, header: &header, storage: &storage)
            case .back: _pushBack(consume element, header: &header, storage: &storage)
            }
        }

        @inlinable
        package static func pop(
            from position: Buffer.Position,
            header: inout Header,
            storage: inout S
        ) -> S.Element? {
            guard !header.isEmpty else { return nil }
            return switch position {
            case .front: _takeFront(header: &header, storage: &storage)
            case .back: _takeBack(header: &header, storage: &storage)
            }
        }

        @inlinable
        package static func slot(
            forLogical logicalIndex: Index<S.Element>,
            header: Header
        ) -> Index<S.Element> {
            header._slot(forLogical: logicalIndex)
        }

        @inlinable
        package static func deinitialize(
            header: inout Header,
            storage: inout S
        ) {
            header.initialization.forEach { storage.deinitialize(range: $0) }
            header.head = .zero
            header.count = .zero
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        static func _moveForward(
            from start: Index<S.Element>,
            to end: Index<S.Element>,
            count: Tagged<S.Element, Cardinal>,
            header: Header,
            storage: inout S
        ) {
            var source = header
            var target = header
            source.head = start
            target.head = end
            var left = count
            while left > .zero {
                let width = Swift.min(left, source._room, target._room)
                storage.moveInitialize(from: source.head, to: target.head, count: width)
                source.head = source._slot(at: width)
                target.head = target._slot(at: width)
                left = left.subtract.saturating(width)
            }
        }

        @inlinable
        static func _moveBackward(
            from start: Index<S.Element>,
            to end: Index<S.Element>,
            count: Tagged<S.Element, Cardinal>,
            header: Header,
            storage: inout S
        ) {
            var source = header
            var target = header
            source.head = start
            target.head = end
            var left = count
            while left > .zero {
                let width = Swift.min(left, source._behind, target._behind)
                let back = header.capacity.subtract.saturating(width)
                source.head = source._slot(at: back)
                target.head = target._slot(at: back)
                storage.moveInitialize(from: source.head, to: target.head, count: width)
                left = left.subtract.saturating(width)
            }
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        package static func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) {
            let offset = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(index.ordinal))
            _open(.one, at: offset, header: &header, storage: &storage)
            storage.initialize(at: header._slot(at: offset), to: consume element)
        }

        @inlinable
        package static func remove(
            at index: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) -> S.Element? {
            guard index < header.count.map(Ordinal.init) else { return nil }
            let element = storage.move(at: slot(forLogical: index, header: header))
            _close(Swift.Range(start: index, clamping: .one), header: &header, storage: &storage)
            return element
        }

        @inlinable
        package static func remove(
            range: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) -> Bool {
            guard range.upperBound <= header.count.map(Ordinal.init) else { return false }
            guard !range.isEmpty else { return true }
            var removed = header
            removed.head = slot(forLogical: range.lowerBound, header: header)
            removed.count = _width(of: range)
            removed.initialization.forEach { storage.deinitialize(range: $0) }
            _close(range, header: &header, storage: &storage)
            return true
        }

        @inlinable
        package static func rotate(
            to newStart: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) -> Bool {
            guard newStart <= header.count.map(Ordinal.init) else { return false }
            let before = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(newStart.ordinal))
            let after = header.count.subtract.saturating(before)
            guard before > .zero, after > .zero else { return true }
            if header.isFull {
                header.head = slot(forLogical: newStart, header: header)
            } else if before < after {
                let end = header._slot(at: header.count)
                _moveForward(from: header.head, to: end, count: before, header: header, storage: &storage)
                header.head = header._slot(at: before)
            } else {
                let end = header._slot(at: header.count)
                _moveBackward(from: end, to: header.head, count: after, header: header, storage: &storage)
                header.head = header._slot(at: header.capacity.subtract.saturating(after))
            }
            return true
        }

        @unsafe
        @inlinable
        package static func close(
            emptied range: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) -> Bool {
            guard range.upperBound <= header.count.map(Ordinal.init) else { return false }
            guard !range.isEmpty else { return true }
            _close(range, header: &header, storage: &storage)
            return true
        }

        @inlinable
        static func _width(of range: Swift.Range<Index<S.Element>>) -> Tagged<S.Element, Cardinal> {
            Tagged<S.Element, Cardinal>(_unchecked: Cardinal(range.upperBound.ordinal))
                .subtract.saturating(
                    Tagged<S.Element, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
                )
        }

        @inlinable
        static func _close(
            _ gap: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) {
            let before = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(gap.lowerBound.ordinal))
            let after = header.count.subtract.saturating(
                Tagged<S.Element, Cardinal>(_unchecked: Cardinal(gap.upperBound.ordinal))
            )
            let lower = slot(forLogical: gap.lowerBound, header: header)
            let upper = slot(forLogical: gap.upperBound, header: header)
            if before < after {
                _moveBackward(from: lower, to: upper, count: before, header: header, storage: &storage)
                header.head = header._slot(at: _width(of: gap))
            } else {
                _moveForward(from: upper, to: lower, count: after, header: header, storage: &storage)
            }
            header.count = header.count.subtract.saturating(_width(of: gap))
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: S.Capacity(stopping: minimumCapacity))
        }

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let storage = S(minimumCapacity: minimumCapacity)
            self.init(
                header: Self.Header(capacity: storage.capacity),
                storage: storage
            )
        }

        @inlinable
        public init<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            self.init(minimumCapacity: S.Capacity(clamping: .zero))
        }

        @inlinable
        public var head: Index<S.Element> { header.head }

        @inlinable
        public var count: Tagged<S.Element, Cardinal> { header.count }

        @inlinable
        public var capacity: Tagged<S.Element, Cardinal> { header.capacity }

        @inlinable
        public var isEmpty: Bool { header.isEmpty }

        @inlinable
        public var isFull: Bool { header.isFull }

        @inlinable
        public mutating func reserve<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            minimum minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if minimumCapacity.count > header.capacity {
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
        package mutating func _grow<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if header.capacity == .zero {
                _growTo(.one)
            } else {
                _growTo(header.capacity.add.saturating(header.capacity))
            }
        }

        @inlinable
        package mutating func _growTo<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            Self._move(to: minimumCapacity, header: &header, storage: &storage)
        }

        @inlinable
        static func _move<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            to minimumCapacity: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            var newStorage = S(minimumCapacity: S.Capacity(clamping: minimumCapacity))

            let newCapacity = newStorage.capacity
            let oldCount = header.count

            var moved = Tagged<Element, Cardinal>.zero
            header.initialization.forEach { range in
                _relocate(range, from: &storage, to: &newStorage, count: &moved)
            }
            storage = newStorage
            header = Self.Header(capacity: newCapacity)
            header.count = oldCount
        }

        @inlinable
        static func _relocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ range: Swift.Range<Index<Element>>,
            from source: inout S,
            to destination: inout S,
            count: inout Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            var run = _mutableRun(range, of: &source)
            unsafe destination.append(count: &count, addingCapacity: _width(of: range)) { output in
                // SAFETY: the header holds every slot of the range as initialized, and the source is dropped without
                // deinitializing its slots; both spans are bounded, and the output has room for exactly the run.
                run.withUnsafeMutableBufferPointer { elements in
                    unsafe output.withUnsafeMutableBufferPointer { target, initialized in
                        initialized = unsafe target.moveInitialize(fromContentsOf: elements)
                    }
                }
            }
        }

        @inlinable
        static func _offsets<Element: ~Copyable & ~Escapable>(_ range: Swift.Range<Index<Element>>) -> Swift.Range<Int> {
            Int(bitPattern: range.lowerBound)..<Int(bitPattern: range.upperBound)
        }

        @inlinable
        @inline(__always)
        @_lifetime(borrow storage)
        static func _run<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ range: Swift.Range<Index<Element>>,
            of storage: borrowing S
        ) -> Swift::Span<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            storage.span(count: Tagged<Element, Cardinal>(_unchecked: Cardinal(range.upperBound.ordinal)))
                .extracting(_offsets(range))
        }

        @inlinable
        @inline(__always)
        @_lifetime(&storage)
        static func _mutableRun<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ range: Swift.Range<Index<Element>>,
            of storage: inout S
        ) -> Swift::MutableSpan<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            storage.mutableSpan(count: Tagged<Element, Cardinal>(_unchecked: Cardinal(range.upperBound.ordinal)))
                ._consumingExtracting(_offsets(range))
        }

        @inlinable
        package static func linearize<Element, Resource: Memory.Growable & ~Copyable>(
            header: Header,
            source: borrowing S,
            to destination: inout S
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            var copied = Tagged<Element, Cardinal>.zero
            header.initialization.forEach { range in
                let run = _run(range, of: source)
                unsafe destination.append(count: &copied, addingCapacity: _width(of: range)) { output in
                    for position in run.indices { output.append(run[position]) }
                }
            }
        }

        @inlinable
        public mutating func reallocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            _growTo(Swift.max(newCapacity.count, header.count))
        }

        @inlinable
        public mutating func reallocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            reallocate(capacity: S.Capacity(stopping: newCapacity))
        }

        @inlinable
        public mutating func compact<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard header.count < header.capacity else { return }
            _growTo(header.count)
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public mutating func push<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element,
            to position: Buffer.Position
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if header.isFull { _grow() }
            Self.push(consume element, to: position, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func pop(from position: Buffer.Position) -> S.Element? {
            Self.pop(from: position, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func removeAll() {
            Self.deinitialize(header: &header, storage: &storage)
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public mutating func insert<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element,
            at index: Index<Element>
        ) -> Element?
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard index <= header.count.map(Ordinal.init) else { return element }
            if header.isFull { _grow() }
            Self.insert(consume element, at: index, header: &header, storage: &storage)
            return nil
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element? {
            Self.remove(at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) -> Bool {
            Self.remove(range: range, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func rotate(to newStart: Index<S.Element>) -> Bool {
            Self.rotate(to: newStart, header: &header, storage: &storage)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) -> Bool {
            unsafe Self.close(emptied: range, header: &header, storage: &storage)
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public subscript(index: Index<S.Element>) -> S.Element {
            _read {
                precondition(index < header.count.map(Ordinal.init), "ring: index out of range")
                yield storage[header._slot(forLogical: index)]
            }
            _modify {
                precondition(index < header.count.map(Ordinal.init), "ring: index out of range")
                yield &storage[header._slot(forLogical: index)]
            }
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public var substrate: S {
            _read { yield storage }
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public func peek<R: ~Copyable>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R? {
            guard !header.isEmpty else { return nil }
            return body(storage[header._end(position)])
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element? where S.Element: Copyable {
            peek(at: position) { $0 }
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            clone(capacity: S.Capacity(clamping: header.capacity))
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
            var fresh = S(minimumCapacity: S.Capacity(clamping: Swift.max(capacity.count, header.count)))
            Self.linearize(header: header, source: storage, to: &fresh)
            var copy = Self(header: Header(capacity: fresh.capacity), storage: fresh)
            copy.header.count = header.count
            return copy
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public func forEach(_ body: (borrowing S.Element) -> Void) {
            header.initialization.forEach { range in
                var slot = range.lowerBound
                while slot < range.upperBound {
                    body(storage[slot])
                    slot = slot.successor.saturating()
                }
            }
        }
    }

    extension Buffer.Ring where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element? { peek(at: .front) }

        @inlinable
        public var back: S.Element? { peek(at: .back) }
    }

    extension Buffer.Ring where S: ~Copyable {

        @usableFromInline
        package var _header: Header { header }

        @usableFromInline
        package var _storage: S {
            _read { yield storage }
        }

        @usableFromInline
        package mutating func _drain(_ body: (consuming S.Element) -> Void) {
            while !header.isEmpty {
                body(Self._takeFront(header: &header, storage: &storage))
            }
            header.head = .zero
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        package static func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let runs = header._run(at: header.count, count: newCount)
            try _fill(runs, count: &header.count, storage: &storage, initializingWith: body)
        }

        @inlinable
        static func _fill<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            _ runs: Store.Initialization<Element>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            switch runs {
            case .empty:
                return

            case .one(let run):
                _ = try _fill(run, count: &count, storage: &storage, initializingWith: body)

            case .two(let first, let second):
                guard try _fill(first, count: &count, storage: &storage, initializingWith: body) else { return }
                _ = try _fill(second, count: &count, storage: &storage, initializingWith: body)
            }
        }

        @inlinable
        static func _fill<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            _ run: Swift.Range<Index<Element>>,
            count: inout Tagged<Element, Cardinal>,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let start = Tagged<Element, Cardinal>(_unchecked: Cardinal(run.lowerBound.ordinal))
            let width = _width(of: run)
            var frontier = start
            defer { count = count.add.saturating(frontier.subtract.saturating(start)) }
            try unsafe storage.append(count: &frontier, addingCapacity: width, initializingWith: body)
            return frontier.subtract.saturating(start) == width
        }

        @inlinable
        package static func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard newCount != .zero else { return }
            let before = header.capacity.subtract.saturating(newCount)
            let start = header._slot(at: before)
            var written = Tagged<Element, Cardinal>.zero
            defer { _join(written, of: newCount, from: start, header: &header, storage: &storage) }

            try _fill(header._run(at: before, count: newCount), count: &written, storage: &storage, initializingWith: body)
        }

        @inlinable
        static func _join(
            _ written: Tagged<S.Element, Cardinal>,
            of newCount: Tagged<S.Element, Cardinal>,
            from start: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) {
            if written == newCount {
                header.head = start
            } else {
                var run = header
                run.head = start
                let end = run._slot(at: written)
                _moveBackward(from: end, to: header.head, count: written, header: header, storage: &storage)
                header.head = header._slot(at: header.capacity.subtract.saturating(written))
            }
            header.count = header.count.add.saturating(written)
        }

        @inlinable
        package static func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let kept = header.count.subtract.saturating(_width(of: range))
            guard
                newCount <= header.capacity.subtract.saturating(kept),
                remove(range: range, header: &header, storage: &storage)
            else { return false }
            guard newCount != .zero else { return true }
            let offset = Tagged<Element, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
            _open(newCount, at: offset, header: &header, storage: &storage)

            var written = Tagged<Element, Cardinal>.zero
            defer {
                if written < newCount {
                    let unfilled = Swift.Range(
                        start: range.lowerBound.advance.saturating(by: written),
                        clamping: newCount.subtract.saturating(written)
                    )
                    _close(unfilled, header: &header, storage: &storage)
                }
            }
            try _fill(header._run(at: offset, count: newCount), count: &written, storage: &storage, initializingWith: body)
            return true
        }

        @inlinable
        static func _open(
            _ width: Tagged<S.Element, Cardinal>,
            at offset: Tagged<S.Element, Cardinal>,
            header: inout Header,
            storage: inout S
        ) {
            let after = header.count.subtract.saturating(offset)
            if offset < after {
                let source = header.head
                header.head = header._slot(at: header.capacity.subtract.saturating(width))
                _moveForward(from: source, to: header.head, count: offset, header: header, storage: &storage)
            } else {
                let source = header._slot(at: header.count)
                let target = header._slot(at: header.count.add.saturating(width))
                _moveBackward(from: source, to: target, count: after, header: header, storage: &storage)
            }
            header.count = header.count.add.saturating(width)
        }

        @inlinable
        static func _segment(
            from index: Index<S.Element>,
            header: Header
        ) -> Swift.Range<Index<S.Element>> {
            let offset = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(index.ordinal))
            let left = header.count.subtract.saturating(offset)
            guard left > .zero else { return Swift.Range(start: .zero, clamping: .zero) }
            var run = header
            run.head = slot(forLogical: index, header: header)
            return Swift.Range(start: run.head, clamping: Swift.min(left, run._room))
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        @_lifetime(borrow self)
        public func span<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::Span<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            Self._run(Self._segment(from: index, header: header), of: storage)
        }

        @inlinable
        @_lifetime(&self)
        public mutating func mutableSpan<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::MutableSpan<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            Buffer.Ring._mutableRun(Buffer.Ring._segment(from: index, header: header), of: &storage)
        }

        @inlinable
        public mutating func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try replace(range: range, upTo: S.Capacity(stopping: newCount), initializingWith: body)
        }

        @inlinable
        public mutating func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) -> Bool where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard range.upperBound <= header.count.map(Ordinal.init) else { return false }
            let removed = Buffer.Ring._width(of: range)
            if newCount.count > removed {
                _makeRoom(for: newCount.count.subtract.saturating(removed))
            }
            return try Buffer.Ring.replace(range: range, upTo: newCount.count, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try append(upTo: S.Capacity(stopping: newCount), initializingWith: body)
        }

        @inlinable
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            _makeRoom(for: newCount.count)
            try Self.append(upTo: newCount.count, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        public mutating func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            try prepend(upTo: S.Capacity(stopping: newCount), initializingWith: body)
        }

        @inlinable
        public mutating func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            _makeRoom(for: newCount.count)
            try Self.prepend(upTo: newCount.count, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        package mutating func _makeRoom<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            for newCount: Tagged<Element, Cardinal>
        ) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let needed = header.count.add.saturating(newCount)
            guard needed > header.capacity else { return }
            let doubled = header.capacity.add.saturating(header.capacity)
            _growTo(needed > doubled ? needed : doubled)
        }
    }
#endif
