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
        private static func linear() -> Linear {
            var made = Linear(minimumCapacity: 4)
            made.append(1)
            made.append(2)
            return made
        }

        private static func bounded() -> Bounded {
            var made = Bounded(minimumCapacity: 4)
            _ = made.append(1)
            _ = made.append(2)
            return made
        }

        @inline(never)
        private static func touch<Value: ~Copyable & ~Escapable>(_ value: borrowing Value) {}

        @Test
        func `Linear init by hand`() {
            Self.record("Buffer.Linear.init()", expected: 0) { Benchmark.consume(Linear().capacity) }
        }

        @Test
        func `Linear init minimum capacity by hand`() {
            Self.record("Buffer.Linear.init(minimumCapacity: Tagged<Element, Cardinal>)", expected: 1) {
                Benchmark.consume(Linear(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Linear init minimum capacity by hand with a checked capacity`() {
            Self.record("Buffer.Linear.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                Benchmark.consume(Linear(minimumCapacity: .init(clamping: 4)).capacity)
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
            Self.record("Buffer.Linear.init(capacity: Tagged<E, Cardinal>, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)", expected: 1) {
                let made = Linear(capacity: 2) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linear init capacity initializing by hand with a checked capacity`() {
            Self.record("Buffer.Linear.init(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)", expected: 1) {
                let made = Linear(capacity: .init(clamping: 2)) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Linear count by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.count", expected: 0) { Benchmark.consume(linear.count) }
        }

        @Test
        func `Linear capacity by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.capacity", expected: 0) { Benchmark.consume(linear.capacity) }
        }

        @Test
        func `Linear isEmpty by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.isEmpty", expected: 0) { Benchmark.consume(linear.isEmpty) }
        }

        @Test
        func `Linear isFull by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.isFull", expected: 0) { Benchmark.consume(linear.isFull) }
        }

        @Test
        func `Linear front by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.front", expected: 0) { Benchmark.consume(linear.front) }
        }

        @Test
        func `Linear back by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.back", expected: 0) { Benchmark.consume(linear.back) }
        }

        @Test
        func `Linear peek by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.peek(at:)", expected: 0) { Benchmark.consume(linear.peek(at: .back)) }
        }

        @Test
        func `Linear peek body by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.peek(at:_:)", expected: 0) {
                Benchmark.consume(linear.peek(at: .front) { $0 })
            }
        }

        @Test
        func `Linear subscript by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.subscript(_:)", expected: 0) { Benchmark.consume(linear[1]) }
        }

        @Test
        func `Linear substrate by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.substrate", expected: 0) { Benchmark.consume(linear.substrate.capacity) }
        }

        @Test
        func `Linear initialization by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.initialization", expected: 0) {
                Benchmark.consume(linear.initialization.count)
            }
        }

        @Test
        func `Linear span by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.span", expected: 0) { Benchmark.consume(linear.span.count) }
        }

        @Test
        func `Linear mutable span by hand`() {
            var linear = Self.linear()
            Self.record("Buffer.Linear.mutableSpan()", expected: 0) {
                Benchmark.consume(linear.mutableSpan().count)
            }
        }

        @Test
        func `Linear for each by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.forEach(_:)", expected: 0) { linear.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Linear iterable iterator by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.iterableMakeIterator()", expected: 0) {
                Self.touch(linear.iterableMakeIterator())
            }
        }

        @Test
        func `Linear sequenceable iterator by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.sequenceableMakeIterator()", expected: 1) {
                var iterator = linear.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Bounded sequenceable iterator by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.sequenceableMakeIterator()", expected: 1) {
                var iterator = bounded.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linear scalar next by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.Scalar.next()", expected: 1) {
                var iterator = linear.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Linear unsafe buffer pointer by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe linear.withUnsafeBufferPointer { unsafe $0.count })
            }
        }

        @Test
        func `Linear swap by hand`() {
            var linear = Self.linear()
            Self.record("Buffer.Linear.swap(at:with:)", expected: 0) {
                _ = linear.swap(at: 0, with: 1)
                _ = linear.swap(at: 0, with: 1)
            }
        }

        @Test
        func `Linear swapAt by hand`() {
            var linear = Self.linear()
            Self.record("Buffer.Linear.swapAt(_:_:)", expected: 0) {
                linear.swapAt(0, 1)
                linear.swapAt(0, 1)
            }
        }

        @Test
        func `Linear replace by hand`() {
            var linear = Self.linear()
            Self.record("Buffer.Linear.replace(at:with:)", expected: 0) {
                Benchmark.consume(linear.replace(at: 0, with: 1))
            }
        }

        @Test
        func `Linear append by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.append(_:)", expected: 0) {
                scratch.append(3)
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear remove from by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.remove(from:)", expected: 0) {
                scratch.append(4)
                Benchmark.consume(scratch.remove(from: .front))
            }
        }

        @Test
        func `Linear remove at by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.remove(at:)", expected: 0) {
                scratch.append(5)
                Benchmark.consume(scratch.remove(at: 0))
            }
        }

        @Test
        func `Linear truncate by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.truncate(to:)", expected: 0) {
                scratch.append(6)
                scratch.truncate(to: 0)
            }
        }

        @Test
        func `Linear remove all by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.removeAll()", expected: 0) {
                scratch.append(7)
                scratch.removeAll()
            }
        }

        @Test
        func `Linear remove all capacity by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.removeAll(capacity:)", expected: 0) {
                scratch.append(8)
                scratch.removeAll(capacity: .kept)
            }
        }

        @Test
        func `Linear drain by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.drain(_:)", expected: 0) {
                scratch.append(9)
                scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Linear initialize by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.initialize(at:to:)", expected: 0) {
                scratch.initialize(at: 0, to: 10)
                Benchmark.consume(scratch.move(at: 0))
            }
        }

        @Test
        func `Linear move by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.move(at:)", expected: 0) {
                scratch.initialize(at: 0, to: 11)
                Benchmark.consume(scratch.move(at: 0))
            }
        }

        @Test
        func `Linear edit by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.edit(_:)", expected: 0) {
                scratch.edit { $0.append(12) }
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear append adding capacity by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.append(addingCapacity: Tagged<E, Cardinal>, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)", expected: 0) {
                scratch.append(addingCapacity: 1) { $0.append(13) }
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear append adding capacity by hand with a checked capacity`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record(
                "Buffer.Linear.append(addingCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)",
                expected: 0
            ) {
                scratch.append(addingCapacity: .init(clamping: 1)) { $0.append(13) }
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear append contents of by hand`() {
            let elements = [13]
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.append(contentsOf:)", expected: 0) {
                scratch.append(contentsOf: elements)
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear insert by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.insert(_:at:)", expected: 0) {
                Benchmark.consume(scratch.insert(3, at: 0))
                Benchmark.consume(scratch.remove(at: 0))
            }
        }

        @Test
        func `Linear remove range by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.remove(range:)", expected: 0) {
                scratch.append(3)
                _ = scratch.remove(range: 0..<1)
            }
        }

        @Test
        func `Linear close by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.close(emptied:)", expected: 0) {
                _ = unsafe scratch.close(emptied: 0..<0)
            }
        }

        @Test
        func `Linear replace range by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.replace(range: Swift.Range<Index<E>>, upTo: Tagged<E, Cardinal>, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)", expected: 0) {
                _ = scratch.replace(range: 0..<0, upTo: 1) { $0.append(3) }
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear replace range by hand with a checked capacity`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record(
                "Buffer.Linear.replace(range: Swift.Range<Index<E>>, upTo: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)",
                expected: 0
            ) {
                _ = scratch.replace(range: 0..<0, upTo: .init(clamping: 1)) { $0.append(3) }
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Linear reserve by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.reserve(minimum: Tagged<Element, Cardinal>)", expected: 0) { scratch.reserve(minimum: 2) }
        }

        @Test
        func `Linear reserve by hand with a checked capacity`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 0) { scratch.reserve(minimum: .init(clamping: 2)) }
        }

        @Test
        func `Linear reallocate by hand`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.reallocate(capacity: Tagged<E, Cardinal>)", expected: 1) { scratch.reallocate(capacity: 4) }
        }

        @Test
        func `Linear reallocate by hand with a checked capacity`() {
            var scratch = Linear(minimumCapacity: 4)
            Self.record("Buffer.Linear.reallocate(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 1) { scratch.reallocate(capacity: .init(clamping: 4)) }
        }

        @Test
        func `Linear clone by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.clone()", expected: 1) { Benchmark.consume(linear.clone().count) }
        }

        @Test
        func `Linear clone capacity by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.clone(capacity: Tagged<E, Cardinal>)", expected: 1) {
                Benchmark.consume(linear.clone(capacity: 4).count)
            }
        }

        @Test
        func `Linear clone capacity by hand with a checked capacity`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.clone(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 1) {
                Benchmark.consume(linear.clone(capacity: .init(clamping: 4)).count)
            }
        }

        @Test
        func `Linear split by hand`() {
            let linear = Self.linear()
            Self.record("Buffer.Linear.split(maximum:)", expected: 3) {
                let split = linear.clone().split(maximum: 1)
                Benchmark.consume(split.prefix.count)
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
            Self.record("Buffer.Linear.Header.isEmpty", expected: 0) { Benchmark.consume(Linear.Header().isEmpty) }
        }

        @Test
        func `Linear header initialization by hand`() {
            Self.record("Buffer.Linear.Header.initialization", expected: 0) {
                Benchmark.consume(Linear.Header().initialization.count)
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
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity: Tagged<E, Cardinal>)", expected: 1) {
                Benchmark.consume(Bounded(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Bounded init minimum capacity by hand with a checked capacity`() {
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 1) {
                Benchmark.consume(Bounded(minimumCapacity: .init(clamping: 4)).capacity)
            }
        }

        @Test
        func `Bounded init builder by hand`() {
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity: Tagged<E, Cardinal>, _: ()\n                -> Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear)", expected: 2) {
                do {
                    let made = try Bounded(minimumCapacity: 4) { 1 }
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Bounded init builder by hand with a checked capacity`() {
            Self.record(
                "Buffer.Linear.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, _: ()\n                -> Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Linear)",
                expected: 2
            ) {
                do {
                    let made = try Bounded(minimumCapacity: .init(clamping: 4)) { 1 }
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Bounded init initializing count by hand`() {
            Self.record("Buffer.Linear.Bounded.init(minimumCapacity: Tagged<E, Cardinal>, initializingCount: Tagged<E, Cardinal>, with: (inout Span<E>.Output) -> Void)", expected: 1) {
                let made = Bounded(minimumCapacity: 4, initializingCount: 1) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Bounded init initializing count by hand with a checked capacity`() {
            Self.record(
                "Buffer.Linear.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, initializingCount: Tagged<E, Cardinal>, with: (inout Span<E>.Output) -> Void)",
                expected: 1
            ) {
                let made = Bounded(minimumCapacity: .init(clamping: 4), initializingCount: 1) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Bounded init capacity initializing by hand`() {
            Self.record("Buffer.Linear.Bounded.init(capacity: Tagged<E, Cardinal>, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)", expected: 1) {
                let made = Bounded(capacity: 2) { $0.append(1) }
                Benchmark.consume(made.count)
            }
        }

        @Test
        func `Bounded init capacity initializing by hand with a checked capacity`() {
            Self.record(
                "Buffer.Linear.Bounded.init(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, initializingWith: (inout Span<E>.Output) throws(Failure) -> Void)",
                expected: 1
            ) {
                let made = Bounded(capacity: .init(clamping: 2)) { $0.append(1) }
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
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.count", expected: 0) { Benchmark.consume(bounded.count) }
        }

        @Test
        func `Bounded capacity by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.capacity", expected: 0) { Benchmark.consume(bounded.capacity) }
        }

        @Test
        func `Bounded isEmpty by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.isEmpty", expected: 0) { Benchmark.consume(bounded.isEmpty) }
        }

        @Test
        func `Bounded isFull by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.isFull", expected: 0) { Benchmark.consume(bounded.isFull) }
        }

        @Test
        func `Bounded front by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.front", expected: 0) { Benchmark.consume(bounded.front) }
        }

        @Test
        func `Bounded back by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.back", expected: 0) { Benchmark.consume(bounded.back) }
        }

        @Test
        func `Bounded peek by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.peek(at:)", expected: 0) {
                Benchmark.consume(bounded.peek(at: .back))
            }
        }

        @Test
        func `Bounded peek body by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.peek(at:_:)", expected: 0) {
                Benchmark.consume(bounded.peek(at: .front) { $0 })
            }
        }

        @Test
        func `Bounded subscript by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.subscript(_:)", expected: 0) {
                Benchmark.consume(bounded[1])
            }
        }

        @Test
        func `Bounded span by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.span", expected: 0) { Benchmark.consume(bounded.span.count) }
        }

        @Test
        func `Bounded mutable span by hand`() {
            var bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.mutableSpan()", expected: 0) {
                Benchmark.consume(bounded.mutableSpan().count)
            }
        }

        @Test
        func `Bounded for each by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.forEach(_:)", expected: 0) {
                bounded.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Bounded iterable iterator by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.iterableMakeIterator()", expected: 0) {
                Self.touch(bounded.iterableMakeIterator())
            }
        }

        @Test
        func `Bounded unsafe buffer pointer by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.withUnsafeBufferPointer(_:)", expected: 0) {
                Benchmark.consume(unsafe bounded.withUnsafeBufferPointer { unsafe $0.count })
            }
        }

        @Test
        func `Bounded clone by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.clone()", expected: 1) { Benchmark.consume(bounded.clone().count) }
        }

        @Test
        func `Bounded insert by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.insert(_:at:)", expected: 0) {
                Benchmark.consume(boundedScratch.insert(3, at: 0))
                boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded remove range by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.remove(range:)", expected: 0) {
                Benchmark.consume(boundedScratch.append(3))
                _ = boundedScratch.remove(range: 0..<1)
            }
        }

        @Test
        func `Bounded close by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.close(emptied:)", expected: 0) {
                _ = unsafe boundedScratch.close(emptied: 0..<0)
            }
        }

        @Test
        func `Bounded replace range by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.replace(range:upTo:initializingWith:)", expected: 0) {
                _ = boundedScratch.replace(range: 0..<0, upTo: 1) { $0.append(3) }
                boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded edit by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.edit(_:)", expected: 0) {
                boundedScratch.edit { $0.append(3) }
                boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded append adding capacity by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.append(addingCapacity:initializingWith:)", expected: 0) {
                _ = boundedScratch.append(addingCapacity: 1) { $0.append(3) }
                boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded reallocate by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.reallocate(capacity: Tagged<E, Cardinal>)", expected: 1) {
                boundedScratch.reallocate(capacity: 4)
            }
        }

        @Test
        func `Bounded reallocate by hand with a checked capacity`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.reallocate(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 1) {
                boundedScratch.reallocate(capacity: .init(clamping: 4))
            }
        }

        @Test
        func `Bounded clone capacity by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.clone(capacity: Tagged<E, Cardinal>)", expected: 1) {
                Benchmark.consume(bounded.clone(capacity: 4).count)
            }
        }

        @Test
        func `Bounded clone capacity by hand with a checked capacity`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.clone(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity)", expected: 1) {
                Benchmark.consume(bounded.clone(capacity: .init(clamping: 4)).count)
            }
        }

        @Test
        func `Bounded swap by hand`() {
            var bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.swap(at:with:)", expected: 0) {
                _ = bounded.swap(at: 0, with: 1)
                _ = bounded.swap(at: 0, with: 1)
            }
        }

        @Test
        func `Bounded swapAt by hand`() {
            var bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.swapAt(_:_:)", expected: 0) {
                bounded.swapAt(0, 1)
                bounded.swapAt(0, 1)
            }
        }

        @Test
        func `Bounded replace by hand`() {
            var bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.replace(at:with:)", expected: 0) {
                Benchmark.consume(bounded.replace(at: 0, with: 1))
            }
        }

        @Test
        func `Bounded append by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.append(_:)", expected: 0) {
                Benchmark.consume(boundedScratch.append(3))
                Benchmark.consume(boundedScratch.remove(from: .back))
            }
        }

        @Test
        func `Bounded remove from by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.remove(from:)", expected: 0) {
                Benchmark.consume(boundedScratch.append(4))
                Benchmark.consume(boundedScratch.remove(from: .front))
            }
        }

        @Test
        func `Bounded remove at by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.remove(at:)", expected: 0) {
                Benchmark.consume(boundedScratch.append(5))
                Benchmark.consume(boundedScratch.remove(at: 0))
            }
        }

        @Test
        func `Bounded truncate by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.truncate(to:)", expected: 0) {
                Benchmark.consume(boundedScratch.append(6))
                boundedScratch.truncate(to: 0)
            }
        }

        @Test
        func `Bounded remove all by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.removeAll()", expected: 0) {
                Benchmark.consume(boundedScratch.append(7))
                boundedScratch.removeAll()
            }
        }

        @Test
        func `Bounded drain by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.drain(_:)", expected: 0) {
                Benchmark.consume(boundedScratch.append(8))
                boundedScratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Bounded initialize by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.initialize(at:to:)", expected: 0) {
                boundedScratch.initialize(at: 0, to: 9)
                Benchmark.consume(boundedScratch.move(at: 0))
            }
        }

        @Test
        func `Bounded move by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Linear.Bounded.move(at:)", expected: 0) {
                boundedScratch.initialize(at: 0, to: 10)
                Benchmark.consume(boundedScratch.move(at: 0))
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
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.subscript(_: Index<S.Element>)", expected: 0) {
                Benchmark.consume(Self.slot(bounded, 1))
            }
        }

        @Test
        func `Bounded element subscript by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.subscript(_: Index<E>)", expected: 0) {
                Benchmark.consume(bounded[1])
            }
        }

        @Test
        func `Bounded scalar next by hand`() {
            let bounded = Self.bounded()
            Self.record("Buffer.Linear.Bounded.Scalar.next()", expected: 1) {
                var iterator = bounded.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }
    }
#endif
