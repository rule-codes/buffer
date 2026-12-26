#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
    private typealias Linear = Buffer<Column>.Linear
    private typealias Bounded = Linear.Bounded

    extension Allocations {
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var linear: Linear = {
            var made = Linear(minimumCapacity: 4)
            made.append(1)
            made.append(2)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var scratch = Linear(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var bounded: Bounded = {
            var made = Bounded(minimumCapacity: 4)
            _ = made.append(1)
            _ = made.append(2)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var boundedScratch = Bounded(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var header = Linear.Header()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var storage = Column.create(minimumCapacity: 4)
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var other = Column.create(minimumCapacity: 4)

        @inline(never)
        private static func touch<Value: ~Copyable & ~Escapable>(_ value: borrowing Value) {}

        @Test
        func `Linear init by hand`() {
            Self.record("Buffer.Linear.init()", expected: 0) { Benchmark.consume(Linear().capacity) }
        }

        @Test
        func `Linear init minimum capacity by hand`() {
            Self.record("Buffer.Linear.init(minimumCapacity:)", expected: 1) {
                Benchmark.consume(Linear(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Linear init builder by hand`() {
            Self.record("Buffer.Linear.init(_:)", expected: 1) {
                let made = Linear { 1 }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linear init capacity initializing by hand`() {
            Self.record("Buffer.Linear.init(capacity:initializingWith:)", expected: 1) {
                let made = Linear(capacity: 2) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linear count by hand`() {
            Self.record("Buffer.Linear.count", expected: 0) { Benchmark.consume(Self.linear.count) }
        }

        @Test
        func `Linear capacity by hand`() {
            Self.record("Buffer.Linear.capacity", expected: 0) { Benchmark.consume(Self.linear.capacity) }
        }

        @Test
        func `Linear isEmpty by hand`() {
            Self.record("Buffer.Linear.isEmpty", expected: 0) { Benchmark.consume(Self.linear.isEmpty) }
        }

        @Test
        func `Linear isFull by hand`() {
            Self.record("Buffer.Linear.isFull", expected: 0) { Benchmark.consume(Self.linear.isFull) }
        }

        @Test
        func `Linear front by hand`() {
            Self.record("Buffer.Linear.front", expected: 0) { Benchmark.consume(Self.linear.front) }
        }

        @Test
        func `Linear back by hand`() {
            Self.record("Buffer.Linear.back", expected: 0) { Benchmark.consume(Self.linear.back) }
        }

        @Test
        func `Linear peek by hand`() {
            Self.record("Buffer.Linear.peek(at:)", expected: 0) { Benchmark.consume(Self.linear.peek(at: .back)) }
        }

        @Test
        func `Linear peek body by hand`() {
            Self.record("Buffer.Linear.peek(at:_:)", expected: 0) {
                Benchmark.consume(Self.linear.peek(at: .front) { $0 })
            }
        }

        @Test
        func `Linear subscript by hand`() {
            Self.record("Buffer.Linear.subscript(_:)", expected: 0) { Benchmark.consume(Self.linear[1]) }
        }

        @Test
        func `Linear substrate by hand`() {
            Self.record("Buffer.Linear.substrate", expected: 0) { Benchmark.consume(Self.linear.substrate.capacity) }
        }

        @Test
        func `Linear initialization by hand`() {
            Self.record("Buffer.Linear.initialization", expected: 0) {
                Benchmark.consume(Self.linear.initialization.count)
            }
        }

        @Test
        func `Linear span by hand`() {
            Self.record("Buffer.Linear.span", expected: 0) { Benchmark.consume(Self.linear.span.count) }
        }

        @Test
        func `Linear mutable span by hand`() {
            Self.record("Buffer.Linear.mutableSpan()", expected: 0) {
                Benchmark.consume(Self.linear.mutableSpan().count)
            }
        }

        @Test
        func `Linear for each by hand`() {
            Self.record("Buffer.Linear.forEach(_:)", expected: 0) { Self.linear.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Linear iterable iterator by hand`() {
            Self.record("Buffer.Linear.iterableMakeIterator()", expected: 0) {
                Self.touch(Self.linear.iterableMakeIterator())
            }
        }

        @Test
        func `Linear sequenceable iterator by hand`() {
            Self.record("Buffer.Linear.sequenceableMakeIterator()", expected: 1) {
                var iterator = Self.linear.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Bounded sequenceable iterator by hand`() {
            Self.record("Buffer.Linear.Bounded.sequenceableMakeIterator()", expected: 1) {
                var iterator = Self.bounded.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linear scalar next by hand`() {
            Self.record("Buffer.Linear.Scalar.next()", expected: 1) {
                var iterator = Self.linear.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linear unsafe buffer pointer by hand`() {
            Self.record("Buffer.Linear.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe Self.linear.withUnsafeBufferPointer { unsafe $0.count })
            }
        }

        @Test
        func `Linear swap by hand`() {
            Self.record("Buffer.Linear.swap(at:with:)", expected: 0) {
                Self.linear.swap(at: 0, with: 1)
                Self.linear.swap(at: 0, with: 1)
            }
        }

        @Test
        func `Linear swapAt by hand`() {
            Self.record("Buffer.Linear.swapAt(_:_:)", expected: 0) {
                Self.linear.swapAt(0, 1)
                Self.linear.swapAt(0, 1)
            }
        }

        @Test
        func `Linear replace by hand`() {
            Self.record("Buffer.Linear.replace(at:with:)", expected: 0) {
                Benchmark.consume(Self.linear.replace(at: 0, with: 1))
            }
        }

        @Test
        func `Linear append by hand`() {
            Self.record("Buffer.Linear.append(_:)", expected: 0) {
                Self.scratch.append(3)
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear remove from by hand`() {
            Self.record("Buffer.Linear.remove(from:)", expected: 0) {
                Self.scratch.append(4)
                Benchmark.consume(Self.scratch.remove(from: .front))
            }
        }

        @Test
        func `Linear remove at by hand`() {
            Self.record("Buffer.Linear.remove(at:)", expected: 0) {
                Self.scratch.append(5)
                Benchmark.consume(Self.scratch.remove(at: 0))
            }
        }

        @Test
        func `Linear truncate by hand`() {
            Self.record("Buffer.Linear.truncate(to:)", expected: 0) {
                Self.scratch.append(6)
                Self.scratch.truncate(to: 0)
            }
        }

        @Test
        func `Linear remove all by hand`() {
            Self.record("Buffer.Linear.removeAll()", expected: 0) {
                Self.scratch.append(7)
                Self.scratch.removeAll()
            }
        }

        @Test
        func `Linear remove all capacity by hand`() {
            Self.record("Buffer.Linear.removeAll(capacity:)", expected: 0) {
                Self.scratch.append(8)
                Self.scratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Linear drain by hand`() {
            Self.record("Buffer.Linear.drain(_:)", expected: 0) {
                Self.scratch.append(9)
                Self.scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Linear initialize by hand`() {
            Self.record("Buffer.Linear.initialize(at:to:)", expected: 0) {
                Self.scratch.initialize(at: 0, to: 10)
                Benchmark.consume(Self.scratch.move(at: 0))
            }
        }

        @Test
        func `Linear move by hand`() {
            Self.record("Buffer.Linear.move(at:)", expected: 0) {
                Self.scratch.initialize(at: 0, to: 11)
                Benchmark.consume(Self.scratch.move(at: 0))
            }
        }

        @Test
        func `Linear edit by hand`() {
            Self.record("Buffer.Linear.edit(_:)", expected: 0) {
                Self.scratch.edit { $0.append(12) }
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear append adding capacity by hand`() {
            Self.record("Buffer.Linear.append(addingCapacity:initializingWith:)", expected: 0) {
                Self.scratch.append(addingCapacity: 1) { $0.append(13) }
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear append contents of by hand`() {
            let elements = [13]
            Self.record("Buffer.Linear.append(contentsOf:)", expected: 0) {
                Self.scratch.append(contentsOf: elements)
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear insert by hand`() {
            Self.record("Buffer.Linear.insert(_:at:)", expected: 0) {
                Self.scratch.insert(3, at: 0)
                Benchmark.consume(Self.scratch.remove(at: 0))
            }
        }

        @Test
        func `Linear remove range by hand`() {
            Self.record("Buffer.Linear.remove(range:)", expected: 0) {
                Self.scratch.append(3)
                Self.scratch.remove(range: 0..<1)
            }
        }

        @Test
        func `Linear close by hand`() {
            Self.record("Buffer.Linear.close(emptied:)", expected: 0) {
                unsafe Self.scratch.close(emptied: 0..<0)
            }
        }

        @Test
        func `Linear replace range by hand`() {
            Self.record("Buffer.Linear.replace(range:upTo:initializingWith:)", expected: 0) {
                Self.scratch.replace(range: 0..<0, upTo: 1) { $0.append(3) }
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear reserve by hand`() {
            Self.record("Buffer.Linear.reserve(minimum:)", expected: 0) { Self.scratch.reserve(minimum: 2) }
        }

        @Test
        func `Linear reallocate by hand`() {
            Self.record("Buffer.Linear.reallocate(capacity:)", expected: 1) { Self.scratch.reallocate(capacity: 4) }
        }

        @Test
        func `Linear clone by hand`() {
            Self.record("Buffer.Linear.clone()", expected: 1) { Benchmark.consume(Self.linear.clone().count) }
        }

        @Test
        func `Linear clone capacity by hand`() {
            Self.record("Buffer.Linear.clone(capacity:)", expected: 1) {
                Benchmark.consume(Self.linear.clone(capacity: 4).count)
            }
        }

        @Test
        func `Linear split by hand`() {
            Self.record("Buffer.Linear.split(maximum:)", expected: 3) {
                let split = Self.linear.clone().split(maximum: 1)
                Benchmark.consume(split.prefix.count)
            }
        }

        @Test
        func `Linear static insert by hand`() {
            Self.record("Buffer.Linear.insert(_:at:header:storage:)", expected: 0) {
                Linear.insert(3, at: 0, header: &Self.header, storage: &Self.storage)
                Linear.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static remove range by hand`() {
            Self.record("Buffer.Linear.remove(range:header:storage:)", expected: 0) {
                Linear.append(3, header: &Self.header, storage: &Self.storage)
                Linear.remove(range: 0..<1, header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static close by hand`() {
            Self.record("Buffer.Linear.close(emptied:header:storage:)", expected: 0) {
                unsafe Linear.close(emptied: 0..<0, header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static replace range by hand`() {
            Self.record("Buffer.Linear.replace(range:upTo:header:storage:initializingWith:)", expected: 0) {
                Linear.replace(range: 0..<0, upTo: 1, header: &Self.header, storage: &Self.storage) { $0.append(3) }
                Linear.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static append by hand`() {
            Self.record("Buffer.Linear.append(_:header:storage:)", expected: 0) {
                Linear.append(14, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Linear.remove(from: .back, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Linear static remove from by hand`() {
            Self.record("Buffer.Linear.remove(from:header:storage:)", expected: 0) {
                Linear.append(15, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Linear.remove(from: .front, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Linear static remove at by hand`() {
            Self.record("Buffer.Linear.remove(at:header:storage:)", expected: 0) {
                Linear.append(16, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Linear.remove(at: 0, header: &Self.header, storage: &Self.storage))
            }
        }

        @Test
        func `Linear static replace by hand`() {
            Self.record("Buffer.Linear.replace(at:with:storage:)", expected: 0) {
                Linear.append(17, header: &Self.header, storage: &Self.storage)
                Benchmark.consume(Linear.replace(at: 0, with: 18, storage: &Self.storage))
                Linear.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static swap by hand`() {
            Self.record("Buffer.Linear.swap(at:with:storage:)", expected: 0) {
                Linear.append(19, header: &Self.header, storage: &Self.storage)
                Linear.append(20, header: &Self.header, storage: &Self.storage)
                Linear.swap(at: 0, with: 1, storage: &Self.storage)
                Linear.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static deinitialize by hand`() {
            Self.record("Buffer.Linear.deinitialize(header:storage:)", expected: 0) {
                Linear.append(21, header: &Self.header, storage: &Self.storage)
                Linear.deinitialize(header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static truncate by hand`() {
            Self.record("Buffer.Linear.truncate(to:header:storage:)", expected: 0) {
                Linear.append(22, header: &Self.header, storage: &Self.storage)
                Linear.truncate(to: 0, header: &Self.header, storage: &Self.storage)
            }
        }

        @Test
        func `Linear static copy by hand`() {
            Self.record("Buffer.Linear.copy(header:source:to:)", expected: 0) {
                Linear.copy(header: Linear.Header(), source: Self.storage, to: &Self.other)
            }
        }

        @Test
        func `Linear header init by hand`() {
            Self.record("Buffer.Linear.Header.init()", expected: 0) {
                Benchmark.consume(Linear.Header().count)
            }
        }

        @Test
        func `Linear header isEmpty by hand`() {
            Self.record("Buffer.Linear.Header.isEmpty", expected: 0) { Benchmark.consume(Self.header.isEmpty) }
        }

        @Test
        func `Linear header initialization by hand`() {
            Self.record("Buffer.Linear.Header.initialization", expected: 0) {
                Benchmark.consume(Self.header.initialization.count)
            }
        }

        @Test
        func `Linear build block by hand`() {
            Self.record("Buffer.Linear.Builder.buildBlock()", expected: 0) {
                Benchmark.consume(Linear.Builder.buildBlock().count)
            }
        }

        @Test
        func `Linear build expression by hand`() {
            Self.record("Buffer.Linear.Builder.buildExpression(_:)", expected: 1) {
                Benchmark.consume(Linear.Builder.buildExpression(1).count)
            }
        }

        @Test
        func `Linear build partial block first by hand`() {
            Self.record("Buffer.Linear.Builder.buildPartialBlock(first:)", expected: 0) {
                Benchmark.consume(Linear.Builder.buildPartialBlock(first: Linear()).count)
            }
        }

        @Test
        func `Linear build partial block accumulated by hand`() {
            Self.record("Buffer.Linear.Builder.buildPartialBlock(accumulated:next:)", expected: 0) {
                Benchmark.consume(Linear.Builder.buildPartialBlock(accumulated: Linear(), next: Linear()).count)
            }
        }

        @Test
        func `Linear build optional by hand`() {
            Self.record("Buffer.Linear.Builder.buildOptional(_:)", expected: 0) {
                Benchmark.consume(Linear.Builder.buildOptional(nil).count)
            }
        }

        @Test
        func `Linear build either first by hand`() {
            Self.record("Buffer.Linear.Builder.buildEither(first:)", expected: 0) {
                Benchmark.consume(Linear.Builder.buildEither(first: Linear()).count)
            }
        }

        @Test
        func `Linear build either second by hand`() {
            Self.record("Buffer.Linear.Builder.buildEither(second:)", expected: 0) {
                Benchmark.consume(Linear.Builder.buildEither(second: Linear()).count)
            }
        }

        @Test
        func `Linear build limited availability by hand`() {
            Self.record("Buffer.Linear.Builder.buildLimitedAvailability(_:)", expected: 0) {
                Benchmark.consume(Linear.Builder.buildLimitedAvailability(Linear()).count)
            }
        }

        @Test
        func `Bounded init minimum capacity by hand`() {
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity:)", expected: 1) {
                Benchmark.consume(Bounded(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Bounded init builder by hand`() {
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity:_:)", expected: 2) {
                do {
                    let made = try Bounded(minimumCapacity: 4) { 1 }
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Bounded init initializing count by hand`() {
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity:initializingCount:with:)", expected: 1) {
                let made = Bounded(minimumCapacity: 4, initializingCount: 1) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Bounded init capacity initializing by hand`() {
            Self.record("Buffer.Linear.Bounded.init(capacity:initializingWith:)", expected: 1) {
                let made = Bounded(capacity: 2) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Bounded init elements by hand`() {
            Self.record("Buffer.Linear.Bounded.init(_:capacity:)", expected: 1) {
                do {
                    let made = try Bounded([1, 2], capacity: 4)
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Bounded count by hand`() {
            Self.record("Buffer.Linear.Bounded.count", expected: 0) { Benchmark.consume(Self.bounded.count) }
        }

        @Test
        func `Bounded capacity by hand`() {
            Self.record("Buffer.Linear.Bounded.capacity", expected: 0) { Benchmark.consume(Self.bounded.capacity) }
        }

        @Test
        func `Bounded isEmpty by hand`() {
            Self.record("Buffer.Linear.Bounded.isEmpty", expected: 0) { Benchmark.consume(Self.bounded.isEmpty) }
        }

        @Test
        func `Bounded isFull by hand`() {
            Self.record("Buffer.Linear.Bounded.isFull", expected: 0) { Benchmark.consume(Self.bounded.isFull) }
        }

        @Test
        func `Bounded front by hand`() {
            Self.record("Buffer.Linear.Bounded.front", expected: 0) { Benchmark.consume(Self.bounded.front) }
        }

        @Test
        func `Bounded back by hand`() {
            Self.record("Buffer.Linear.Bounded.back", expected: 0) { Benchmark.consume(Self.bounded.back) }
        }

        @Test
        func `Bounded peek by hand`() {
            Self.record("Buffer.Linear.Bounded.peek(at:)", expected: 0) {
                Benchmark.consume(Self.bounded.peek(at: .back))
            }
        }

        @Test
        func `Bounded peek body by hand`() {
            Self.record("Buffer.Linear.Bounded.peek(at:_:)", expected: 0) {
                Benchmark.consume(Self.bounded.peek(at: .front) { $0 })
            }
        }

        @Test
        func `Bounded subscript by hand`() {
            Self.record("Buffer.Linear.Bounded.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.bounded[1])
            }
        }

        @Test
        func `Bounded span by hand`() {
            Self.record("Buffer.Linear.Bounded.span", expected: 0) { Benchmark.consume(Self.bounded.span.count) }
        }

        @Test
        func `Bounded mutable span by hand`() {
            Self.record("Buffer.Linear.Bounded.mutableSpan()", expected: 0) {
                Benchmark.consume(Self.bounded.mutableSpan().count)
            }
        }

        @Test
        func `Bounded for each by hand`() {
            Self.record("Buffer.Linear.Bounded.forEach(_:)", expected: 0) {
                Self.bounded.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Bounded iterable iterator by hand`() {
            Self.record("Buffer.Linear.Bounded.iterableMakeIterator()", expected: 0) {
                Self.touch(Self.bounded.iterableMakeIterator())
            }
        }

        @Test
        func `Bounded unsafe buffer pointer by hand`() {
            Self.record("Buffer.Linear.Bounded.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe Self.bounded.withUnsafeBufferPointer { unsafe $0.count })
            }
        }

        @Test
        func `Bounded clone by hand`() {
            Self.record("Buffer.Linear.Bounded.clone()", expected: 1) { Benchmark.consume(Self.bounded.clone().count) }
        }

        @Test
        func `Bounded insert by hand`() {
            Self.record("Buffer.Linear.Bounded.insert(_:at:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.insert(3, at: 0))
                Self.boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded remove range by hand`() {
            Self.record("Buffer.Linear.Bounded.remove(range:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(3))
                Self.boundedScratch.remove(range: 0..<1)
            }
        }

        @Test
        func `Bounded close by hand`() {
            Self.record("Buffer.Linear.Bounded.close(emptied:)", expected: 0) {
                unsafe Self.boundedScratch.close(emptied: 0..<0)
            }
        }

        @Test
        func `Bounded replace range by hand`() {
            Self.record("Buffer.Linear.Bounded.replace(range:upTo:initializingWith:)", expected: 0) {
                Self.boundedScratch.replace(range: 0..<0, upTo: 1) { $0.append(3) }
                Self.boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded edit by hand`() {
            Self.record("Buffer.Linear.Bounded.edit(_:)", expected: 0) {
                Self.boundedScratch.edit { $0.append(3) }
                Self.boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded append adding capacity by hand`() {
            Self.record("Buffer.Linear.Bounded.append(addingCapacity:initializingWith:)", expected: 0) {
                Self.boundedScratch.append(addingCapacity: 1) { $0.append(3) }
                Self.boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded reallocate by hand`() {
            Self.record("Buffer.Linear.Bounded.reallocate(capacity:)", expected: 1) {
                Self.boundedScratch.reallocate(capacity: 4)
            }
        }

        @Test
        func `Bounded clone capacity by hand`() {
            Self.record("Buffer.Linear.Bounded.clone(capacity:)", expected: 1) {
                Benchmark.consume(Self.bounded.clone(capacity: 4).count)
            }
        }

        @Test
        func `Bounded swap by hand`() {
            Self.record("Buffer.Linear.Bounded.swap(at:with:)", expected: 0) {
                Self.bounded.swap(at: 0, with: 1)
                Self.bounded.swap(at: 0, with: 1)
            }
        }

        @Test
        func `Bounded swapAt by hand`() {
            Self.record("Buffer.Linear.Bounded.swapAt(_:_:)", expected: 0) {
                Self.bounded.swapAt(0, 1)
                Self.bounded.swapAt(0, 1)
            }
        }

        @Test
        func `Bounded replace by hand`() {
            Self.record("Buffer.Linear.Bounded.replace(at:with:)", expected: 0) {
                Benchmark.consume(Self.bounded.replace(at: 0, with: 1))
            }
        }

        @Test
        func `Bounded append by hand`() {
            Self.record("Buffer.Linear.Bounded.append(_:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(3))
                Benchmark.consume(Self.boundedScratch.remove(from: .back))
            }
        }

        @Test
        func `Bounded remove from by hand`() {
            Self.record("Buffer.Linear.Bounded.remove(from:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(4))
                Benchmark.consume(Self.boundedScratch.remove(from: .front))
            }
        }

        @Test
        func `Bounded remove at by hand`() {
            Self.record("Buffer.Linear.Bounded.remove(at:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(5))
                Benchmark.consume(Self.boundedScratch.remove(at: 0))
            }
        }

        @Test
        func `Bounded truncate by hand`() {
            Self.record("Buffer.Linear.Bounded.truncate(to:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(6))
                Self.boundedScratch.truncate(to: 0)
            }
        }

        @Test
        func `Bounded remove all by hand`() {
            Self.record("Buffer.Linear.Bounded.removeAll()", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(7))
                Self.boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded drain by hand`() {
            Self.record("Buffer.Linear.Bounded.drain(_:)", expected: 0) {
                Benchmark.consume(Self.boundedScratch.append(8))
                Self.boundedScratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Bounded initialize by hand`() {
            Self.record("Buffer.Linear.Bounded.initialize(at:to:)", expected: 0) {
                Self.boundedScratch.initialize(at: 0, to: 9)
                Benchmark.consume(Self.boundedScratch.move(at: 0))
            }
        }

        @Test
        func `Bounded move by hand`() {
            Self.record("Buffer.Linear.Bounded.move(at:)", expected: 0) {
                Self.boundedScratch.initialize(at: 0, to: 10)
                Benchmark.consume(Self.boundedScratch.move(at: 0))
            }
        }

        @Test
        func `Linear build expression element by hand`() {
            Self.record("Buffer.Linear.Builder.buildExpression(_: E)", expected: 1) {
                Benchmark.consume(Linear.Builder.buildExpression(1).count)
            }
        }

        @Test
        func `Linear build expression buffer by hand`() {
            Self.record(
                "Buffer.Linear.Builder.buildExpression(_: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear)",
                expected: 0
            ) {
                Benchmark.consume(Linear.Builder.buildExpression(Linear()).count)
            }
        }

        @Test
        func `Linear build expression optional by hand`() {
            Self.record("Buffer.Linear.Builder.buildExpression(_: E?)", expected: 1) {
                let value: Int? = 1
                Benchmark.consume(Linear.Builder.buildExpression(value).count)
            }
        }

        @Test
        func `Linear build expression sequence by hand`() {
            Self.record("Buffer.Linear.Builder.buildExpression(_: Seq)", expected: 2) {
                let made: Linear = Linear.Builder.buildExpression([1, 2])
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linear build partial block first buffer by hand`() {
            Self.record(
                "Buffer.Linear.Builder.buildPartialBlock(first: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear)",
                expected: 0
            ) {
                Benchmark.consume(Linear.Builder.buildPartialBlock(first: Linear()).count)
            }
        }

        @Test
        func `Linear build partial block first void by hand`() {
            Self.record("Buffer.Linear.Builder.buildPartialBlock(first: Void)", expected: 0) {
                let made: Linear = Linear.Builder.buildPartialBlock(first: ())
                Benchmark.consume(made.count)
            }
        }

        private static func slot<Base: Store.`Protocol` & ~Copyable>(
            _ base: borrowing Base,
            _ index: Index<Base.Element>
        ) -> Base.Element where Base.Element: Copyable {
            base[index]
        }

        @Test
        func `Bounded store subscript by hand`() {
            Self.record("Buffer.Linear.Bounded.subscript(_: Index<S.Element>)", expected: 0) {
                Benchmark.consume(Self.slot(Self.bounded, 1))
            }
        }

        @Test
        func `Bounded element subscript by hand`() {
            Self.record("Buffer.Linear.Bounded.subscript(_: Index<E>)", expected: 0) {
                Benchmark.consume(Self.bounded[1])
            }
        }

        @Test
        func `Bounded scalar next by hand`() {
            Self.record("Buffer.Linear.Bounded.Scalar.next()", expected: 1) {
                var iterator = Self.bounded.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }
    }
#endif
