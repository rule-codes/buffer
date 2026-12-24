#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Ring
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
    private typealias Ring = Buffer<Column>.Ring
    private typealias Bounded = Ring.Bounded

    extension Allocations {
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var ring: Ring = {
            var made = Ring(minimumCapacity: 4)
            made.push(1, to: .back)
            made.push(2, to: .back)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var scratch = Ring(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var bounded: Bounded = {
            var made = Bounded(minimumCapacity: 4)
            _ = made.push(1, to: .back)
            _ = made.push(2, to: .back)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var boundedScratch = Bounded(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var header = Ring.Header(capacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var storage = Column.create(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var other = Column.create(minimumCapacity: 4)
        private static let fixed = Ring.Header.Static<4>()
        private static let fresh = Ring(minimumCapacity: 4)

        @Test
        func `Ring init by hand`() {
            Self.record("Buffer.Ring.init()", expected: 0) { Benchmark.consume(Ring().capacity) }
        }

        @Test
        func `Ring init minimum capacity by hand`() {
            Self.record("Buffer.Ring.init(minimumCapacity:)", expected: 1) {
                Benchmark.consume(Ring(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Ring init builder by hand`() {
            Self.record("Buffer.Ring.init(_:)", expected: 1) {
                let made = Ring { 1 }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Ring count by hand`() {
            Self.record("Buffer.Ring.count", expected: 0) { Benchmark.consume(Self.ring.count) }
        }

        @Test
        func `Ring capacity by hand`() {
            Self.record("Buffer.Ring.capacity", expected: 0) { Benchmark.consume(Self.ring.capacity) }
        }

        @Test
        func `Ring isEmpty by hand`() {
            Self.record("Buffer.Ring.isEmpty", expected: 0) { Benchmark.consume(Self.ring.isEmpty) }
        }

        @Test
        func `Ring isFull by hand`() {
            Self.record("Buffer.Ring.isFull", expected: 0) { Benchmark.consume(Self.ring.isFull) }
        }

        @Test
        func `Ring front by hand`() {
            Self.record("Buffer.Ring.front", expected: 0) { Benchmark.consume(Self.ring.front) }
        }

        @Test
        func `Ring back by hand`() {
            Self.record("Buffer.Ring.back", expected: 0) { Benchmark.consume(Self.ring.back) }
        }

        @Test
        func `Ring peek by hand`() {
            Self.record("Buffer.Ring.peek(at:)", expected: 0) { Benchmark.consume(Self.ring.peek(at: .back)) }
        }

        @Test
        func `Ring peek body by hand`() {
            Self.record("Buffer.Ring.peek(at:_:)", expected: 0) { Benchmark.consume(Self.ring.peek(at: .front) { $0 }) }
        }

        @Test
        func `Ring subscript by hand`() {
            Self.record("Buffer.Ring.subscript(_:)", expected: 0) { Benchmark.consume(Self.ring[1]) }
        }

        @Test
        func `Ring substrate by hand`() {
            Self.record("Buffer.Ring.substrate", expected: 0) { Benchmark.consume(Self.ring.substrate.capacity) }
        }

        @Test
        func `Ring checkpoint by hand`() {
            Self.record("Buffer.Ring.checkpoint", expected: 0) { Benchmark.consume(Self.ring.checkpoint) }
        }

        @Test
        func `Ring for each by hand`() {
            Self.record("Buffer.Ring.forEach(_:)", expected: 0) { Self.ring.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Ring sequenceable iterator by hand`() {
            Self.record("Buffer.Ring.sequenceableMakeIterator()", expected: 1) {
                var iterator = Self.ring.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Ring scalar next by hand`() {
            Self.record("Buffer.Ring.Scalar.next()", expected: 1) {
                var iterator = Self.ring.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Ring clone by hand`() {
            Self.record("Buffer.Ring.clone()", expected: 1) { Benchmark.consume(Self.ring.clone().count) }
        }

        @Test
        func `Ring push by hand`() {
            Self.record("Buffer.Ring.push(_:to:)", expected: 0) {
                Self.scratch.push(3, to: .back)
                Benchmark.consume(Self.scratch.pop(from: .front))
            }
        }

        @Test
        func `Ring pop by hand`() {
            Self.record("Buffer.Ring.pop(from:)", expected: 0) {
                Self.scratch.push(4, to: .front)
                Benchmark.consume(Self.scratch.pop(from: .back))
            }
        }

        @Test
        func `Ring insert by hand`() {
            Self.record("Buffer.Ring.insert(_:at:)", expected: 0) {
                Self.scratch.insert(3, at: 0)
                Benchmark.consume(Self.scratch.pop(from: .front))
            }
        }

        @Test
        func `Ring remove at by hand`() {
            Self.record("Buffer.Ring.remove(at:)", expected: 0) {
                Self.scratch.push(4, to: .front)
                Benchmark.consume(Self.scratch.remove(at: 0))
            }
        }

        @Test
        func `Ring remove range by hand`() {
            Self.record("Buffer.Ring.remove(range:)", expected: 0) {
                Self.scratch.push(5, to: .back)
                Self.scratch.remove(range: 0..<1)
            }
        }

        @Test
        func `Ring restore by hand`() {
            Self.record("Buffer.Ring.restore(to:)", expected: 0) {
                let checkpoint = Self.scratch.checkpoint
                Self.scratch.push(5, to: .back)
                Self.scratch.restore(to: checkpoint)
            }
        }

        @Test
        func `Ring remove all by hand`() {
            Self.record("Buffer.Ring.removeAll()", expected: 0) {
                Self.scratch.push(6, to: .back)
                Self.scratch.removeAll()
            }
        }

        @Test
        func `Ring drain by hand`() {
            Self.record("Buffer.Ring.drain(_:)", expected: 0) {
                Self.scratch.push(7, to: .back)
                Self.scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Ring compact by hand`() {
            Self.record("Buffer.Ring.compact()", expected: 0) {
                Self.scratch.push(8, to: .back)
                Self.scratch.compact()
                Benchmark.consume(Self.scratch.pop(from: .back))
            }
        }

        @Test
        func `Ring reserve by hand`() {
            Self.record("Buffer.Ring.reserve(minimum:)", expected: 0) { Self.scratch.reserve(minimum: 2) }
        }

        @Test
        func `Ring initialize by hand`() {
            Self.record("Buffer.Ring.initialize(at:to:)", expected: 0) {
                Self.scratch.initialize(at: 0, to: 9)
                Benchmark.consume(Self.scratch.move(at: 0))
            }
        }

        @Test
        func `Ring move by hand`() {
            Self.record("Buffer.Ring.move(at:)", expected: 0) {
                Self.scratch.initialize(at: 0, to: 10)
                Benchmark.consume(Self.scratch.move(at: 0))
            }
        }

        @Test
        func `Ring static insert by hand`() {
            Self.record("Buffer.Ring.insert(_:at:header:storage:)", expected: 0) {
                Ring.insert(11, at: 0, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Ring.pop(from: .front, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Ring static remove at by hand`() {
            Self.record("Buffer.Ring.remove(at:header:storage:)", expected: 0) {
                Ring.push(12, to: .front, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Ring.remove(at: 0, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Ring static remove range by hand`() {
            Self.record("Buffer.Ring.remove(range:header:storage:)", expected: 0) {
                Ring.push(13, to: .back, header: &Self.header, storage: &Self.storage)
                Ring.remove(range: 0..<1, header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Ring static push by hand`() {
            Self.record("Buffer.Ring.push(_:to:header:storage:)", expected: 0) {
                Ring.push(11, to: .back, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Ring.pop(from: .front, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Ring static pop by hand`() {
            Self.record("Buffer.Ring.pop(from:header:storage:)", expected: 0) {
                Ring.push(12, to: .front, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Ring.pop(from: .back, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Ring static restore by hand`() {
            Self.record("Buffer.Ring.restore(to:header:storage:)", expected: 0) {
                var header = Ring.Header(capacity: Self.fresh.capacity)
                Ring.push(13, to: .back, header: &header, storage: &Self.storage)
                Ring.restore(to: Self.fresh.checkpoint, header: &header, storage: &Self.storage)
            }
        }

        @Test
        func `Ring static deinitialize by hand`() {
            Self.record("Buffer.Ring.deinitialize(header:storage:)", expected: 0) {
                Ring.push(13, to: .back, header: &Self.header, storage: &Self.storage)
                Ring.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Ring static slot by hand`() {
            Self.record("Buffer.Ring.slot(forLogical:header:)", expected: 0) {
                Benchmark.consume(Ring.slot(forLogical: 1, header: Self.header))
            }
        }

        @Test
        func `Ring static linearize by hand`() {
            Self.record("Buffer.Ring.linearize(header:source:to:)", expected: 0) {
                Ring.linearize(header: Ring.Header(capacity: 4), source: Self.storage, to: &Self.other)
            }
        }

        @Test
        func `Ring static copy by hand`() {
            Self.record("Buffer.Ring.copy(header:source:to:)", expected: 0) {
                Ring.copy(header: Ring.Header(capacity: 4), source: Self.storage, to: &Self.other)
            }
        }

        @Test
        func `Ring header init by hand`() {
            Self.record("Buffer.Ring.Header.init(capacity:)", expected: 0) {
                Benchmark.consume(Ring.Header(capacity: 4).count)
            }
        }

        @Test
        func `Ring header isEmpty by hand`() {
            Self.record("Buffer.Ring.Header.isEmpty", expected: 0) { Benchmark.consume(Self.header.isEmpty) }
        }

        @Test
        func `Ring header isFull by hand`() {
            Self.record("Buffer.Ring.Header.isFull", expected: 0) { Benchmark.consume(Self.header.isFull) }
        }

        @Test
        func `Ring header initialization by hand`() {
            Self.record("Buffer.Ring.Header.initialization", expected: 0) {
                Benchmark.consume(Self.header.initialization.count)
            }
        }

        @Test
        func `Ring header vacancy by hand`() {
            Self.record("Buffer.Ring.Header.vacancy", expected: 0) {
                Benchmark.consume(Self.header.vacancy.count)
            }
        }

        @Test
        func `Ring static header init by hand`() {
            Self.record("Buffer.Ring.Header.Static.init()", expected: 0) {
                Benchmark.consume(Ring.Header.Static<4>().count)
            }
        }

        @Test
        func `Ring static header capacity by hand`() {
            Self.record("Buffer.Ring.Header.Static.capacity", expected: 0) {
                Benchmark.consume(Ring.Header.Static<4>.capacity)
            }
        }

        @Test
        func `Ring static header isEmpty by hand`() {
            Self.record("Buffer.Ring.Header.Static.isEmpty", expected: 0) { Benchmark.consume(Self.fixed.isEmpty) }
        }

        @Test
        func `Ring static header isFull by hand`() {
            Self.record("Buffer.Ring.Header.Static.isFull", expected: 0) { Benchmark.consume(Self.fixed.isFull) }
        }

        @Test
        func `Ring static header initialization by hand`() {
            Self.record("Buffer.Ring.Header.Static.initialization", expected: 0) {
                Benchmark.consume(Self.fixed.initialization.count)
            }
        }

        @Test
        func `Ring initialization from header by hand`() {
            Self.record("Store.Initialization.init(_:)", expected: 0) {
                Benchmark.consume(Store.Initialization<Int>(Self.header).count)
                Benchmark.consume(Store.Initialization<Int>(Self.fixed).count)
            }
        }

        @Test
        func `Ring checkpoint equal by hand`() {
            Self.record("Buffer.Ring.Checkpoint.==(_:_:)", expected: 0) {
                Benchmark.consume(Self.ring.checkpoint == Self.scratch.checkpoint)
            }
        }

        @Test
        func `Ring checkpoint less by hand`() {
            Self.record("Buffer.Ring.Checkpoint.<(_:_:)", expected: 0) {
                Benchmark.consume(Self.ring.checkpoint < Self.scratch.checkpoint)
            }
        }

        @Test
        func `Ring build block by hand`() {
            Self.record("Buffer.Ring.Builder.buildBlock()", expected: 0) {
                Benchmark.consume(Ring.Builder.buildBlock().count)
            }
        }

        @Test
        func `Ring build expression by hand`() {
            Self.record("Buffer.Ring.Builder.buildExpression(_:)", expected: 1) {
                Benchmark.consume(Ring.Builder.buildExpression(1).count)
            }
        }

        @Test
        func `Ring build partial block first by hand`() {
            Self.record("Buffer.Ring.Builder.buildPartialBlock(first:)", expected: 0) {
                Benchmark.consume(Ring.Builder.buildPartialBlock(first: Ring()).count)
            }
        }

        @Test
        func `Ring build partial block accumulated by hand`() {
            Self.record("Buffer.Ring.Builder.buildPartialBlock(accumulated:next:)", expected: 0) {
                Benchmark.consume(Ring.Builder.buildPartialBlock(accumulated: Ring(), next: Ring()).count)
            }
        }

        @Test
        func `Ring build optional by hand`() {
            Self.record("Buffer.Ring.Builder.buildOptional(_:)", expected: 0) {
                Benchmark.consume(Ring.Builder.buildOptional(nil).count)
            }
        }

        @Test
        func `Ring build either first by hand`() {
            Self.record("Buffer.Ring.Builder.buildEither(first:)", expected: 0) {
                Benchmark.consume(Ring.Builder.buildEither(first: Ring()).count)
            }
        }

        @Test
        func `Ring build either second by hand`() {
            Self.record("Buffer.Ring.Builder.buildEither(second:)", expected: 0) {
                Benchmark.consume(Ring.Builder.buildEither(second: Ring()).count)
            }
        }

        @Test
        func `Ring build limited availability by hand`() {
            Self.record("Buffer.Ring.Builder.buildLimitedAvailability(_:)", expected: 0) {
                Benchmark.consume(Ring.Builder.buildLimitedAvailability(Ring()).count)
            }
        }

        @Test
        func `Ring bounded init minimum capacity by hand`() {
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity:)", expected: 1) {
                Benchmark.consume(Bounded(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Ring bounded init builder by hand`() {
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity:_:)", expected: 2) {
                do {
                    let made = try Bounded(minimumCapacity: 4) { 1 }
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Ring bounded init elements by hand`() {
            Self.record("Buffer.Ring.Bounded.init(_:capacity:)", expected: 1) {
                do {
                    let made = try Bounded([1, 2], capacity: 4)
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Ring bounded count by hand`() {
            Self.record("Buffer.Ring.Bounded.count", expected: 0) { Benchmark.consume(Self.bounded.count) }
        }

        @Test
        func `Ring bounded capacity by hand`() {
            Self.record("Buffer.Ring.Bounded.capacity", expected: 0) { Benchmark.consume(Self.bounded.capacity) }
        }

        @Test
        func `Ring bounded isEmpty by hand`() {
            Self.record("Buffer.Ring.Bounded.isEmpty", expected: 0) { Benchmark.consume(Self.bounded.isEmpty) }
        }

        @Test
        func `Ring bounded isFull by hand`() {
            Self.record("Buffer.Ring.Bounded.isFull", expected: 0) { Benchmark.consume(Self.bounded.isFull) }
        }

        @Test
        func `Ring bounded front by hand`() {
            Self.record("Buffer.Ring.Bounded.front", expected: 0) { Benchmark.consume(Self.bounded.front) }
        }

        @Test
        func `Ring bounded back by hand`() {
            Self.record("Buffer.Ring.Bounded.back", expected: 0) { Benchmark.consume(Self.bounded.back) }
        }

        @Test
        func `Ring bounded peek by hand`() {
            Self.record("Buffer.Ring.Bounded.peek(at:)", expected: 0) {
                Benchmark.consume(Self.bounded.peek(at: .back))
            }
        }

        @Test
        func `Ring bounded peek body by hand`() {
            Self.record("Buffer.Ring.Bounded.peek(at:_:)", expected: 0) {
                Benchmark.consume(Self.bounded.peek(at: .front) { $0 })
            }
        }

        @Test
        func `Ring bounded subscript by hand`() {
            Self.record("Buffer.Ring.Bounded.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.bounded[1])
            }
        }

        @Test
        func `Ring bounded checkpoint by hand`() {
            Self.record("Buffer.Ring.Bounded.checkpoint", expected: 0) { Benchmark.consume(Self.bounded.checkpoint) }
        }

        @Test
        func `Ring bounded for each by hand`() {
            Self.record("Buffer.Ring.Bounded.forEach(_:)", expected: 0) {
                Self.bounded.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Ring bounded clone by hand`() {
            Self.record("Buffer.Ring.Bounded.clone()", expected: 1) { Benchmark.consume(Self.bounded.clone().count) }
        }

        @Test
        func `Ring bounded push by hand`() {
            Self.record("Buffer.Ring.Bounded.push(_:to:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(3, to: .back))
                Benchmark.consume(Self.boundedScratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded pop by hand`() {
            Self.record("Buffer.Ring.Bounded.pop(from:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(4, to: .front))
                Benchmark.consume(Self.boundedScratch.pop(from: .back))
            }
        }

        @Test
        func `Ring bounded insert by hand`() {
            Self.record("Buffer.Ring.Bounded.insert(_:at:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.insert(3, at: 0))
                Benchmark.consume(Self.boundedScratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded remove at by hand`() {
            Self.record("Buffer.Ring.Bounded.remove(at:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(4, to: .front))
                Benchmark.consume(Self.boundedScratch.remove(at: 0))
            }
        }

        @Test
        func `Ring bounded rotate by hand`() {
            Self.record("Buffer.Ring.Bounded.rotate(to:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(5, to: .back))
                Benchmark.consume(Self.boundedScratch.push(6, to: .back))
                Self.boundedScratch.rotate(to: 1)
                Benchmark.consume(Self.boundedScratch.pop(from: .back))
                Benchmark.consume(Self.boundedScratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded remove range by hand`() {
            Self.record("Buffer.Ring.Bounded.remove(range:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(5, to: .back))
                Self.boundedScratch.remove(range: 0..<1)
            }
        }

        @Test
        func `Ring bounded restore by hand`() {
            Self.record("Buffer.Ring.Bounded.restore(to:)", expected: 0) {
                let checkpoint = Self.boundedScratch.checkpoint
                Benchmark.consume(Self.boundedScratch.push(5, to: .back))
                Self.boundedScratch.restore(to: checkpoint)
            }
        }

        @Test
        func `Ring bounded remove all by hand`() {
            Self.record("Buffer.Ring.Bounded.removeAll()", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(6, to: .back))
                Self.boundedScratch.removeAll()
            }
        }

        @Test
        func `Ring bounded drain by hand`() {
            Self.record("Buffer.Ring.Bounded.drain(_:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.push(7, to: .back))
                Self.boundedScratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Ring bounded initialize by hand`() {
            Self.record("Buffer.Ring.Bounded.initialize(at:to:)", expected: 0) {
                Self.boundedScratch.initialize(at: 0, to: 8)
                Benchmark.consume(Self.boundedScratch.move(at: 0))
            }
        }

        @Test
        func `Ring bounded move by hand`() {
            Self.record("Buffer.Ring.Bounded.move(at:)", expected: 0) {
                Self.boundedScratch.initialize(at: 0, to: 9)
                Benchmark.consume(Self.boundedScratch.move(at: 0))
            }
        }

        @Test
        func `Ring build expression element by hand`() {
            Self.record("Buffer.Ring.Builder.buildExpression(_: E)", expected: 1) {
                Benchmark.consume(Ring.Builder.buildExpression(1).count)
            }
        }

        @Test
        func `Ring build expression buffer by hand`() {
            Self.record(
                "Buffer.Ring.Builder.buildExpression(_: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring)",
                expected: 0
            ) {
                Benchmark.consume(Ring.Builder.buildExpression(Ring()).count)
            }
        }

        @Test
        func `Ring build expression optional by hand`() {
            Self.record("Buffer.Ring.Builder.buildExpression(_: E?)", expected: 1) {
                let value: Int? = 1
                Benchmark.consume(Ring.Builder.buildExpression(value).count)
            }
        }

        @Test
        func `Ring build expression sequence by hand`() {
            Self.record("Buffer.Ring.Builder.buildExpression(_: Seq)", expected: 2) {
                let made: Ring = Ring.Builder.buildExpression([1, 2])
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Ring build partial block first buffer by hand`() {
            Self.record(
                "Buffer.Ring.Builder.buildPartialBlock(first: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring)",
                expected: 0
            ) {
                Benchmark.consume(Ring.Builder.buildPartialBlock(first: Ring()).count)
            }
        }

        @Test
        func `Ring build partial block first void by hand`() {
            Self.record("Buffer.Ring.Builder.buildPartialBlock(first: Void)", expected: 0) {
                let made: Ring = Ring.Builder.buildPartialBlock(first: ())
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Initialization from dynamic header by hand`() {
            Self.record("Store.Initialization.init(_: Buffer<S>.Ring.Header)", expected: 0) {
                Benchmark.consume(Store.Initialization<Int>(Self.header).count)
            }
        }

        @Test
        func `Initialization from static header by hand`() {
            Self.record("Store.Initialization.init(_: Buffer<S>.Ring.Header.Static<slots>)", expected: 0) {
                Benchmark.consume(Store.Initialization<Int>(Self.fixed).count)
            }
        }
    }
#endif
