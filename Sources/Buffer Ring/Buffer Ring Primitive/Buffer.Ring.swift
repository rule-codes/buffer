#if Ring
    public import Cardinal
    import Carrier
    public import Cyclic
    import Difference
    public import Index
    import Iterator
    public import Memory
    import Ordinal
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
        public mutating func restore(to checkpoint: Checkpoint) {
            Self.restore(to: checkpoint, header: &header, storage: &storage)
        }

        @inlinable
        public static func restore(
            to checkpoint: Checkpoint,
            header: inout Header,
            storage: inout S
        ) {
            precondition(
                checkpoint.capacity == header.capacity,
                "ring restore: the storage was reallocated since the checkpoint"
            )
            precondition(
                checkpoint.head == header.head && checkpoint.count <= header.count,
                "ring restore: the ring's front changed since the checkpoint"
            )
            while header.count > checkpoint.count {
                _ = _popBack(header: &header, storage: &storage)
            }
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        static func _pushBack(
            _ element: consuming S.Element,
            header: inout Header,
            storage: inout S
        ) {
            let countOffset = Index<S.Element>.Offset(header.count)
            let tail = Cyclic.Group.advanced(header.head, by: countOffset, capacity: header.capacity)

            storage.initialize(at: tail, to: consume element)

            header.count = header.count.add.saturating(.one)

        }

        @inlinable
        static func _popFront(
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            precondition(!header.isEmpty, "ring: pop on an empty ring")
            let element = storage.move(at: header.head)

            header.head = Cyclic.Group.successor(of: header.head, capacity: header.capacity)

            header.count = header.count.subtract.saturating(.one)

            return element
        }

        @inlinable
        static func _pushFront(
            _ element: consuming S.Element,
            header: inout Header,
            storage: inout S
        ) {
            header.head = Cyclic.Group.predecessor(of: header.head, capacity: header.capacity)

            storage.initialize(at: header.head, to: consume element)

            header.count = header.count.add.saturating(.one)

        }

        @inlinable
        static func _popBack(
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            precondition(!header.isEmpty, "ring: pop on an empty ring")
            let newCount = header.count.subtract.saturating(.one)
            let lastOffset = Index<S.Element>.Offset(newCount)
            let lastSlot = Cyclic.Group.advanced(
                header.head,
                by: lastOffset,
                capacity: header.capacity
            )

            let element = storage.move(at: lastSlot)

            header.count = newCount

            return element
        }

        @inlinable
        public static func push(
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
        public static func pop(
            from position: Buffer.Position,
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            switch position {
            case .front: _popFront(header: &header, storage: &storage)
            case .back: _popBack(header: &header, storage: &storage)
            }
        }

        @inlinable
        public static func slot(
            forLogical logicalIndex: Index<S.Element>,
            header: Header
        ) -> Index<S.Element> {
            Cyclic.Group.physical(
                forLogical: logicalIndex,
                head: header.head,
                capacity: header.capacity
            )
        }

        @inlinable
        public static func deinitialize(
            header: inout Header,
            storage: inout S
        ) {
            while !header.isEmpty {
                _ = _popFront(header: &header, storage: &storage)
            }
            header.head = .zero
        }

    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public static func insert(
            _ element: consuming S.Element,
            at index: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) {
            let end = header.count.map(Ordinal.init)
            precondition(index <= end, "ring: insertion index out of range")
            precondition(!header.isFull, "ring: insert into a full ring")
            var before = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(index.ordinal))
            var after = header.count.subtract.saturating(before)
            var target: Index<S.Element>
            if before < after {
                header.head = Cyclic.Group.predecessor(of: header.head, capacity: header.capacity)
                target = header.head
                while before > .zero {
                    let source = Cyclic.Group.successor(of: target, capacity: header.capacity)
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    target = source
                    before = before.subtract.saturating(.one)
                }
            } else {
                target = slot(forLogical: end, header: header)
                while after > .zero {
                    let source = Cyclic.Group.predecessor(of: target, capacity: header.capacity)
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    target = source
                    after = after.subtract.saturating(.one)
                }
            }
            storage.initialize(at: target, to: consume element)
            header.count = header.count.add.saturating(.one)
        }

        @inlinable
        public static func remove(
            at index: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) -> S.Element {
            precondition(index < header.count.map(Ordinal.init), "ring: index out of range")
            let element = storage.move(at: slot(forLogical: index, header: header))
            _close(index..<(index + Tagged<S.Element, Cardinal>.one), header: &header, storage: &storage)
            return element
        }

        @inlinable
        public static func remove(
            range: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) {
            precondition(range.upperBound <= header.count.map(Ordinal.init), "ring: range out of bounds")
            guard !range.isEmpty else { return }
            var removed = header
            removed.head = slot(forLogical: range.lowerBound, header: header)
            removed.count = _width(of: range)
            removed.initialization.forEach { storage.deinitialize(range: $0) }
            _close(range, header: &header, storage: &storage)
        }

        @inlinable
        public static func rotate(
            to newStart: Index<S.Element>,
            header: inout Header,
            storage: inout S
        ) {
            precondition(newStart <= header.count.map(Ordinal.init), "ring: index out of range")
            var before = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(newStart.ordinal))
            var after = header.count.subtract.saturating(before)
            guard before > .zero, after > .zero else { return }
            if header.isFull {
                header.head = slot(forLogical: newStart, header: header)
            } else if before < after {
                while before > .zero {
                    let moved = _popFront(header: &header, storage: &storage)
                    _pushBack(moved, header: &header, storage: &storage)
                    before = before.subtract.saturating(.one)
                }
            } else {
                while after > .zero {
                    let moved = _popBack(header: &header, storage: &storage)
                    _pushFront(moved, header: &header, storage: &storage)
                    after = after.subtract.saturating(.one)
                }
            }
        }

        @unsafe
        @inlinable
        public static func close(
            emptied range: Swift.Range<Index<S.Element>>,
            header: inout Header,
            storage: inout S
        ) {
            precondition(range.upperBound <= header.count.map(Ordinal.init), "ring: range out of bounds")
            guard !range.isEmpty else { return }
            _close(range, header: &header, storage: &storage)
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
            var before = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(gap.lowerBound.ordinal))
            var after = header.count.subtract.saturating(
                Tagged<S.Element, Cardinal>(_unchecked: Cardinal(gap.upperBound.ordinal))
            )
            let lower = slot(forLogical: gap.lowerBound, header: header)
            let upper = slot(forLogical: gap.upperBound, header: header)
            if before < after {
                var source = lower
                var target = upper
                while before > .zero {
                    source = Cyclic.Group.predecessor(of: source, capacity: header.capacity)
                    target = Cyclic.Group.predecessor(of: target, capacity: header.capacity)
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    before = before.subtract.saturating(.one)
                }
                header.head = target
            } else {
                var source = upper
                var target = lower
                while after > .zero {
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    source = Cyclic.Group.successor(of: source, capacity: header.capacity)
                    target = Cyclic.Group.successor(of: target, capacity: header.capacity)
                    after = after.subtract.saturating(.one)
                }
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
            minimum minimumCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if minimumCapacity > header.capacity {
                _growTo(minimumCapacity)
            }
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
            var newStorage = S.create(minimumCapacity: minimumCapacity)

            let newCapacity = newStorage.capacity
            let oldCount = header.count

            header.initialization.linearize { range, offset in
                var src = range.lowerBound
                var dst = offset
                while src < range.upperBound {
                    newStorage.initialize(at: dst, to: storage.move(at: src))
                    src += Tagged<Element, Cardinal>.one
                    dst += Tagged<Element, Cardinal>.one
                }
            }
            storage = newStorage
            header = Self.Header(capacity: newCapacity)
            header.count = oldCount
        }

        @inlinable
        public mutating func reallocate<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            capacity newCapacity: Tagged<Element, Cardinal>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(newCapacity >= header.count, "ring: capacity below the count")
            _growTo(newCapacity)
        }

        @inlinable
        public mutating func compact<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>()
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            guard header.count < header.capacity else { return }
            if header.isEmpty {
                storage = S.create(minimumCapacity: .zero)
                header = .init(capacity: storage.capacity)
                return
            }
            _growTo(header.count)
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        mutating func _pushBack<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if header.isFull { _grow() }
            Self._pushBack(consume element, header: &header, storage: &storage)
        }

        @inlinable
        mutating func _popFront() -> S.Element {
            Self._popFront(header: &header, storage: &storage)
        }

        @inlinable
        mutating func _pushFront<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            if header.isFull { _grow() }
            Self._pushFront(consume element, header: &header, storage: &storage)
        }

        @inlinable
        mutating func _popBack() -> S.Element {
            Self._popBack(header: &header, storage: &storage)
        }

        @inlinable
        mutating func _removeAll() {
            Self.deinitialize(header: &header, storage: &storage)
        }

        @inlinable
        public mutating func push<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element,
            to position: Buffer.Position
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            switch position {
            case .front: _pushFront(consume element)
            case .back: _pushBack(consume element)
            }
        }

        @inlinable
        public mutating func pop(from position: Buffer.Position) -> S.Element {
            switch position {
            case .front: _popFront()
            case .back: _popBack()
            }
        }

        @inlinable
        public mutating func removeAll() {
            _removeAll()
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public mutating func insert<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            _ element: consuming Element,
            at index: Index<Element>
        )
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(index <= header.count.map(Ordinal.init), "ring: insertion index out of range")
            if header.isFull { _grow() }
            Self.insert(consume element, at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(at index: Index<S.Element>) -> S.Element {
            Self.remove(at: index, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func remove(range: Swift.Range<Index<S.Element>>) {
            Self.remove(range: range, header: &header, storage: &storage)
        }

        @inlinable
        public mutating func rotate(to newStart: Index<S.Element>) {
            Self.rotate(to: newStart, header: &header, storage: &storage)
        }

        @unsafe
        @inlinable
        public mutating func close(emptied range: Swift.Range<Index<S.Element>>) {
            unsafe Self.close(emptied: range, header: &header, storage: &storage)
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public subscript(index: Index<S.Element>) -> S.Element {
            _read {
                precondition(
                    index < header.count.map { Ordinal($0) },
                    "ring: index out of range"
                )
                let physical = Cyclic.Group.physical(
                    forLogical: index,
                    head: header.head,
                    capacity: header.capacity
                )
                yield storage[physical]
            }
            _modify {
                precondition(
                    index < header.count.map { Ordinal($0) },
                    "ring: index out of range"
                )
                let physical = Cyclic.Group.physical(
                    forLogical: index,
                    head: header.head,
                    capacity: header.capacity
                )
                yield &storage[physical]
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
        public func peek<R: ~Copyable>(at position: Buffer.Position, _ body: (borrowing S.Element) -> R) -> R {
            precondition(
                !header.isEmpty,
                position == .front ? "ring: front of an empty ring" : "ring: back of an empty ring"
            )
            guard position == .back else { return body(storage[header.head]) }
            return body(
                storage[
                    Cyclic.Group.advanced(
                        header.head,
                        by: Index<S.Element>.Offset(
                            header.count.subtract.saturating(.one)
                        ),
                        capacity: header.capacity
                    )
                ]
            )
        }

        @inlinable
        public func peek(at position: Buffer.Position) -> S.Element where S.Element: Copyable {
            peek(at: position) { $0 }
        }

    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>() -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            clone(capacity: header.capacity)
        }

        @inlinable
        public func clone<Element, Resource: Memory.Growable & ~Copyable>(
            capacity: Tagged<Element, Cardinal>
        ) -> Self
        where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element>, Element: Copyable {
            precondition(header.count <= capacity, "ring: clone below the count")
            var fresh = S.create(minimumCapacity: capacity)
            var slot: Index<Element> = .zero
            let end = header.count.map(Ordinal.init)
            while slot < end {
                fresh.initialize(at: slot, to: self[slot])
                slot = (slot + Tagged<Element, Cardinal>.one)
            }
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
                    slot += .one
                }
            }
        }
    }

    extension Buffer.Ring where S: ~Copyable, S.Element: Copyable {

        @inlinable
        public var front: S.Element { peek(at: .front) }

        @inlinable
        public var back: S.Element { peek(at: .back) }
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
                body(Self._popFront(header: &header, storage: &storage))
            }
            header.head = .zero
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        public static func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(
                newCount <= header.capacity.subtract.saturating(header.count),
                "ring: append past the capacity"
            )
            switch header._run(at: header.count, count: newCount) {
            case .empty:
                return

            case .one(let run):
                _ = try _fill(run, count: &header.count, storage: &storage, initializingWith: body)

            case .two(let first, let second):
                guard try _fill(first, count: &header.count, storage: &storage, initializingWith: body) else { return }
                _ = try _fill(second, count: &header.count, storage: &storage, initializingWith: body)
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
            try storage.append(count: &frontier, addingCapacity: width, initializingWith: body)
            return frontier.subtract.saturating(start) == width
        }

        @inlinable
        public static func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(
                newCount <= header.capacity.subtract.saturating(header.count),
                "ring: prepend past the capacity"
            )
            guard newCount != .zero else { return }
            let before = header.capacity.subtract.saturating(newCount)
            let start = Cyclic.Group.advanced(
                header.head,
                by: Index<Element>.Offset(before),
                capacity: header.capacity
            )
            var written = Tagged<Element, Cardinal>.zero
            defer { _join(written, of: newCount, from: start, header: &header, storage: &storage) }

            switch header._run(at: before, count: newCount) {
            case .empty:
                return

            case .one(let run):
                _ = try _fill(run, count: &written, storage: &storage, initializingWith: body)

            case .two(let first, let second):
                guard try _fill(first, count: &written, storage: &storage, initializingWith: body) else { return }
                _ = try _fill(second, count: &written, storage: &storage, initializingWith: body)
            }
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
                var source = Cyclic.Group.advanced(
                    start,
                    by: Index<S.Element>.Offset(written),
                    capacity: header.capacity
                )
                var target = header.head
                var left = written
                while left > .zero {
                    source = Cyclic.Group.predecessor(of: source, capacity: header.capacity)
                    target = Cyclic.Group.predecessor(of: target, capacity: header.capacity)
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    left = left.subtract.saturating(.one)
                }
                header.head = target
            }
            header.count = header.count.add.saturating(written)
        }

        @inlinable
        public static func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Tagged<Element, Cardinal>,
            header: inout Header,
            storage: inout S,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(range.upperBound <= header.count.map(Ordinal.init), "ring: range out of bounds")
            let kept = header.count.subtract.saturating(_width(of: range))
            precondition(
                newCount <= header.capacity.subtract.saturating(kept),
                "ring: replacement past the capacity"
            )
            remove(range: range, header: &header, storage: &storage)
            guard newCount != .zero else { return }
            let offset = Tagged<Element, Cardinal>(_unchecked: Cardinal(range.lowerBound.ordinal))
            _open(newCount, at: offset, header: &header, storage: &storage)

            var written = Tagged<Element, Cardinal>.zero
            defer {
                if written < newCount {
                    _close((range.lowerBound + written)..<(range.lowerBound + newCount), header: &header, storage: &storage)
                }
            }

            switch header._run(at: offset, count: newCount) {
            case .empty:
                return

            case .one(let run):
                _ = try _fill(run, count: &written, storage: &storage, initializingWith: body)

            case .two(let first, let second):
                guard try _fill(first, count: &written, storage: &storage, initializingWith: body) else { return }
                _ = try _fill(second, count: &written, storage: &storage, initializingWith: body)
            }
        }

        @inlinable
        static func _open(
            _ width: Tagged<S.Element, Cardinal>,
            at offset: Tagged<S.Element, Cardinal>,
            header: inout Header,
            storage: inout S
        ) {
            var before = offset
            var after = header.count.subtract.saturating(offset)
            let end = header.count.map(Ordinal.init)
            if before < after {
                var source = header.head
                let shift = header.capacity.subtract.saturating(width)
                header.head = Cyclic.Group.advanced(
                    header.head,
                    by: Index<S.Element>.Offset(shift),
                    capacity: header.capacity
                )
                var target = header.head
                while before > .zero {
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    source = Cyclic.Group.successor(of: source, capacity: header.capacity)
                    target = Cyclic.Group.successor(of: target, capacity: header.capacity)
                    before = before.subtract.saturating(.one)
                }
                header.count = header.count.add.saturating(width)
            } else {
                header.count = header.count.add.saturating(width)
                guard after > .zero else { return }
                var source = slot(forLogical: end, header: header)
                var target = Cyclic.Group.advanced(
                    source,
                    by: Index<S.Element>.Offset(width),
                    capacity: header.capacity
                )
                while after > .zero {
                    source = Cyclic.Group.predecessor(of: source, capacity: header.capacity)
                    target = Cyclic.Group.predecessor(of: target, capacity: header.capacity)
                    let moved = storage.move(at: source)
                    storage.initialize(at: target, to: moved)
                    after = after.subtract.saturating(.one)
                }
            }
        }

        @inlinable
        static func _segment(
            from index: Index<S.Element>,
            header: Header
        ) -> Swift.Range<Index<S.Element>> {
            precondition(index <= header.count.map(Ordinal.init), "ring: index out of range")
            let offset = Tagged<S.Element, Cardinal>(_unchecked: Cardinal(index.ordinal))
            let empty = Index<S.Element>(_unchecked: .zero)
            switch header._run(at: offset, count: header.count.subtract.saturating(offset)) {
            case .empty: return empty..<empty
            case .one(let run): return run
            case .two(let first, _): return first
            }
        }
    }

    extension Buffer.Ring where S: ~Copyable {

        @inlinable
        @_lifetime(borrow self)
        public func span<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::Span<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let run = Self._segment(from: index, header: header)
            let lower = Int(bitPattern: run.lowerBound)
            let upper = Int(bitPattern: run.upperBound)
            let span = storage.span(count: Tagged<Element, Cardinal>(UInt(upper)))
            return span.extracting(lower..<upper)
        }

        @inlinable
        @_lifetime(&self)
        public mutating func mutableSpan<Element: ~Copyable, Resource: Memory.Growable & ~Copyable>(
            from index: Index<Element>
        ) -> Swift::MutableSpan<Element> where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            let run = Buffer.Ring._segment(from: index, header: header)
            let lower = Int(bitPattern: run.lowerBound)
            let upper = Int(bitPattern: run.upperBound)
            let span = storage.mutableSpan(count: Tagged<Element, Cardinal>(UInt(upper)))
            return span._consumingExtracting(lower..<upper)
        }

        @inlinable
        public mutating func replace<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            range: Swift.Range<Index<Element>>,
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            precondition(range.upperBound <= header.count.map(Ordinal.init), "ring: range out of bounds")
            let removed = Buffer.Ring._width(of: range)
            if newCount > removed {
                _makeRoom(for: newCount.subtract.saturating(removed))
            }
            try Buffer.Ring.replace(range: range, upTo: newCount, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        public mutating func append<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            _makeRoom(for: newCount)
            try Self.append(upTo: newCount, header: &header, storage: &storage, initializingWith: body)
        }

        @inlinable
        public mutating func prepend<Element: ~Copyable, Resource: Memory.Growable & ~Copyable, Failure: Swift.Error>(
            upTo newCount: Tagged<Element, Cardinal>,
            initializingWith body: (inout Span<Element>.Output) throws(Failure) -> Void
        ) throws(Failure) where S == Storage<Memory.Allocator<Resource>>.Contiguous<Element> {
            _makeRoom(for: newCount)
            try Self.prepend(upTo: newCount, header: &header, storage: &storage, initializingWith: body)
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
