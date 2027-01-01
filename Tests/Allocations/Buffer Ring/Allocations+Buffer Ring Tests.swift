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
        private static func filled() -> Ring {
            var made = Ring(minimumCapacity: 4)
            made.push(1, to: .back)
            made.push(2, to: .back)
            return made
        }

        private static func filledBounded() -> Bounded {
            var made = Bounded(minimumCapacity: 4)
            _ = made.push(1, to: .back)
            _ = made.push(2, to: .back)
            return made
        }

        @Test
        func `Ring init by hand`() {
            Self.record("Buffer.Ring.init()", expected: 0) { Benchmark.consume(Ring().capacity) }
        }

        @Test
        func `Ring init minimum capacity by hand`() {
            Self.record("Buffer.Ring.init(minimumCapacity: Tagged<Element, Cardinal>)", expected: 1) {
                Benchmark.consume(Ring(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Ring init minimum capacity by hand with a checked capacity`() {
            Self.record("Buffer.Ring.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                Benchmark.consume(Ring(minimumCapacity: .init(clamping: 4)).capacity)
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
            let ring = Self.filled()
            Self.record("Buffer.Ring.count", expected: 0) { Benchmark.consume(ring.count) }
        }

        @Test
        func `Ring capacity by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.capacity", expected: 0) { Benchmark.consume(ring.capacity) }
        }

        @Test
        func `Ring isEmpty by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.isEmpty", expected: 0) { Benchmark.consume(ring.isEmpty) }
        }

        @Test
        func `Ring isFull by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.isFull", expected: 0) { Benchmark.consume(ring.isFull) }
        }

        @Test
        func `Ring front by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.front", expected: 0) { Benchmark.consume(ring.front) }
        }

        @Test
        func `Ring back by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.back", expected: 0) { Benchmark.consume(ring.back) }
        }

        @Test
        func `Ring peek by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.peek(at:)", expected: 0) { Benchmark.consume(ring.peek(at: .back)) }
        }

        @Test
        func `Ring peek body by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.peek(at:_:)", expected: 0) { Benchmark.consume(ring.peek(at: .front) { $0 }) }
        }

        @Test
        func `Ring subscript by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.subscript(_:)", expected: 0) { Benchmark.consume(ring[1]) }
        }

        @Test
        func `Ring substrate by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.substrate", expected: 0) { Benchmark.consume(ring.substrate.capacity) }
        }

        @Test
        func `Ring checkpoint by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.checkpoint", expected: 0) { Benchmark.consume(ring.checkpoint) }
        }

        @Test
        func `Ring for each by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.forEach(_:)", expected: 0) { ring.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Ring sequenceable iterator by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.sequenceableMakeIterator()", expected: 1) {
                var iterator = ring.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Ring scalar next by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.Scalar.next()", expected: 1) {
                var iterator = ring.clone().sequenceableMakeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Ring clone by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.clone()", expected: 1) { Benchmark.consume(ring.clone().count) }
        }

        @Test
        func `Ring push by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.push(_:to:)", expected: 0) {
                scratch.push(3, to: .back)
                Benchmark.consume(scratch.pop(from: .front))
            }
        }

        @Test
        func `Ring pop by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.pop(from:)", expected: 0) {
                scratch.push(4, to: .front)
                Benchmark.consume(scratch.pop(from: .back))
            }
        }

        @Test
        func `Ring insert by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.insert(_:at:)", expected: 0) {
                Benchmark.consume(scratch.insert(3, at: 0))
                Benchmark.consume(scratch.pop(from: .front))
            }
        }

        @Test
        func `Ring remove at by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.remove(at:)", expected: 0) {
                scratch.push(4, to: .front)
                Benchmark.consume(scratch.remove(at: 0))
            }
        }

        @Test
        func `Ring remove range by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.remove(range:)", expected: 0) {
                scratch.push(5, to: .back)
                Benchmark.consume(scratch.remove(range: 0..<1))
            }
        }

        @Test
        func `Ring restore by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.restore(to:)", expected: 0) {
                let checkpoint = scratch.checkpoint
                scratch.push(5, to: .back)
                Benchmark.consume(scratch.restore(to: checkpoint))
            }
        }

        @Test
        func `Ring remove all by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.removeAll()", expected: 0) {
                scratch.push(6, to: .back)
                scratch.removeAll()
            }
        }

        @Test
        func `Ring drain by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.drain(_:)", expected: 0) {
                scratch.push(7, to: .back)
                scratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Ring compact by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.compact()", expected: 0) {
                scratch.push(8, to: .back)
                scratch.compact()
                Benchmark.consume(scratch.pop(from: .back))
            }
        }

        @Test
        func `Ring reserve by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.reserve(minimum: Tagged<Element, Cardinal>)", expected: 0) { scratch.reserve(minimum: 2) }
        }

        @Test
        func `Ring reserve by hand with a checked capacity`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 0) { scratch.reserve(minimum: .init(clamping: 2)) }
        }

        @Test
        func `Ring initialize by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.initialize(at:to:)", expected: 0) {
                scratch.initialize(at: 0, to: 9)
                Benchmark.consume(scratch.move(at: 0))
            }
        }

        @Test
        func `Ring move by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.move(at:)", expected: 0) {
                scratch.initialize(at: 0, to: 10)
                Benchmark.consume(scratch.move(at: 0))
            }
        }

        @Test
        func `Ring rotate by hand`() {
            var ring = Self.filled()
            Self.record("Buffer.Ring.rotate(to:)", expected: 0) {
                Benchmark.consume(ring.rotate(to: 1))
            }
        }

        @Test
        func `Ring clone capacity by hand`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.clone(capacity: Tagged<Element, Cardinal>)", expected: 1) {
                let copy = ring.clone(capacity: 4)
                Benchmark.consume(copy.count)
            }
        }

        @Test
        func `Ring clone capacity by hand with a checked capacity`() {
            let ring = Self.filled()
            Self.record("Buffer.Ring.clone(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                let copy = ring.clone(capacity: .init(clamping: 4))
                Benchmark.consume(copy.count)
            }
        }

        @Test
        func `Ring reallocate by hand`() {
            var ring = Self.filled()
            Self.record("Buffer.Ring.reallocate(capacity: Tagged<Element, Cardinal>)", expected: 1) {
                ring.reallocate(capacity: 4)
            }
        }

        @Test
        func `Ring reallocate by hand with a checked capacity`() {
            var ring = Self.filled()
            Self.record("Buffer.Ring.reallocate(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                ring.reallocate(capacity: .init(clamping: 4))
            }
        }

        @Test
        func `Ring replace by hand`() {
            var ring = Self.filled()
            Self.record("Buffer.Ring.replace(range: Swift.Range<Index<Element>>, upTo: Tagged<Element, Cardinal>, initializingWith: (inout Span<Element>.Output) throws(Failure) -> Void)", expected: 0)
            {
                Benchmark.consume(ring.replace(range: 0..<1, upTo: 1) { $0.append(3) })
            }
        }

        @Test
        func `Ring replace by hand with a checked capacity`() {
            var ring = Self.filled()
            Self.record(
                "Buffer.Ring.replace(range: Swift.Range<Index<Element>>, upTo: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity, initializingWith: (inout Span<Element>.Output) throws(Failure) -> Void)",
                expected: 0
            ) {
                Benchmark.consume(ring.replace(range: 0..<1, upTo: .init(clamping: 1)) { $0.append(3) })
            }
        }

        @Test
        func `Ring checkpoint equal by hand`() {
            let ring = Self.filled()
            let scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.Checkpoint.==(_:_:)", expected: 0) {
                Benchmark.consume(ring.checkpoint == scratch.checkpoint)
            }
        }

        @Test
        func `Ring checkpoint less by hand`() {
            let ring = Self.filled()
            let scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.Checkpoint.<(_:_:)", expected: 0) {
                Benchmark.consume(ring.checkpoint < scratch.checkpoint)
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
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity: Tagged<Element, Cardinal>)", expected: 1) {
                Benchmark.consume(Bounded(minimumCapacity: 4).capacity)
            }
        }

        @Test
        func `Ring bounded init minimum capacity by hand with a checked capacity`() {
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                Benchmark.consume(Bounded(minimumCapacity: .init(clamping: 4)).capacity)
            }
        }

        @Test
        func `Ring bounded init builder by hand`() {
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity: Tagged<E, Cardinal>, _: () ->\n                Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring)", expected: 2) {
                do {
                    let made = try Bounded(minimumCapacity: 4) { 1 }
                    Benchmark.consume(made.count)
                } catch {}
            }
        }

        @Test
        func `Ring bounded init builder by hand with a checked capacity`() {
            Self.record(
                "Buffer.Ring.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<E>.Capacity, _: () ->\n                Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<E>>.Ring)",
                expected: 2
            ) {
                do {
                    let made = try Bounded(minimumCapacity: .init(clamping: 4)) { 1 }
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
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.count", expected: 0) { Benchmark.consume(bounded.count) }
        }

        @Test
        func `Ring bounded capacity by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.capacity", expected: 0) { Benchmark.consume(bounded.capacity) }
        }

        @Test
        func `Ring bounded isEmpty by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.isEmpty", expected: 0) { Benchmark.consume(bounded.isEmpty) }
        }

        @Test
        func `Ring bounded isFull by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.isFull", expected: 0) { Benchmark.consume(bounded.isFull) }
        }

        @Test
        func `Ring bounded front by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.front", expected: 0) { Benchmark.consume(bounded.front) }
        }

        @Test
        func `Ring bounded back by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.back", expected: 0) { Benchmark.consume(bounded.back) }
        }

        @Test
        func `Ring bounded peek by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.peek(at:)", expected: 0) {
                Benchmark.consume(bounded.peek(at: .back))
            }
        }

        @Test
        func `Ring bounded peek body by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.peek(at:_:)", expected: 0) {
                Benchmark.consume(bounded.peek(at: .front) { $0 })
            }
        }

        @Test
        func `Ring bounded subscript by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.subscript(_:)", expected: 0) {
                Benchmark.consume(bounded[1])
            }
        }

        @Test
        func `Ring bounded checkpoint by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.checkpoint", expected: 0) { Benchmark.consume(bounded.checkpoint) }
        }

        @Test
        func `Ring bounded for each by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.forEach(_:)", expected: 0) {
                bounded.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Ring bounded clone by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.clone()", expected: 1) { Benchmark.consume(bounded.clone().count) }
        }

        @Test
        func `Ring bounded clone to a capacity by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.clone(capacity: Tagged<Element, Cardinal>)", expected: 1) {
                Benchmark.consume(bounded.clone(capacity: 4).count)
            }
        }

        @Test
        func `Ring bounded clone to a checked capacity by hand`() {
            let bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.clone(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                Benchmark.consume(bounded.clone(capacity: .init(clamping: 4)).count)
            }
        }

        @Test
        func `Ring bounded push by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.push(_:to:)", expected: 0) {
                Benchmark.consume(boundedScratch.push(3, to: .back))
                Benchmark.consume(boundedScratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded pop by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.pop(from:)", expected: 0) {
                Benchmark.consume(boundedScratch.push(4, to: .front))
                Benchmark.consume(boundedScratch.pop(from: .back))
            }
        }

        @Test
        func `Ring bounded insert by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.insert(_:at:)", expected: 0) {
                Benchmark.consume(boundedScratch.insert(3, at: 0))
                Benchmark.consume(boundedScratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded remove at by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.remove(at:)", expected: 0) {
                Benchmark.consume(boundedScratch.push(4, to: .front))
                Benchmark.consume(boundedScratch.remove(at: 0))
            }
        }

        @Test
        func `Ring bounded rotate by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.rotate(to:)", expected: 0) {
                Benchmark.consume(boundedScratch.push(5, to: .back))
                Benchmark.consume(boundedScratch.push(6, to: .back))
                Benchmark.consume(boundedScratch.rotate(to: 1))
                Benchmark.consume(boundedScratch.pop(from: .back))
                Benchmark.consume(boundedScratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded remove range by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.remove(range:)", expected: 0) {
                Benchmark.consume(boundedScratch.push(5, to: .back))
                Benchmark.consume(boundedScratch.remove(range: 0..<1))
            }
        }

        @Test
        func `Ring bounded restore by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.restore(to:)", expected: 0) {
                let checkpoint = boundedScratch.checkpoint
                Benchmark.consume(boundedScratch.push(5, to: .back))
                Benchmark.consume(boundedScratch.restore(to: checkpoint))
            }
        }

        @Test
        func `Ring bounded remove all by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.removeAll()", expected: 0) {
                Benchmark.consume(boundedScratch.push(6, to: .back))
                boundedScratch.removeAll()
            }
        }

        @Test
        func `Ring bounded drain by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.drain(_:)", expected: 0) {
                Benchmark.consume(boundedScratch.push(7, to: .back))
                boundedScratch.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Ring bounded initialize by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.initialize(at:to:)", expected: 0) {
                boundedScratch.initialize(at: 0, to: 8)
                Benchmark.consume(boundedScratch.move(at: 0))
            }
        }

        @Test
        func `Ring bounded move by hand`() {
            var boundedScratch = Bounded(minimumCapacity: 4)
            Self.record("Buffer.Ring.Bounded.move(at:)", expected: 0) {
                boundedScratch.initialize(at: 0, to: 9)
                Benchmark.consume(boundedScratch.move(at: 0))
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
        func `Ring bounded init head by hand`() {
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity: Tagged<Element, Cardinal>, head: Index<Element>)", expected: 1) {
                if let made = Bounded(minimumCapacity: 4, head: 1) { Benchmark.consume(made.capacity) }
            }
        }

        @Test
        func `Ring bounded reallocate by hand`() {
            var bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.reallocate(capacity: Tagged<Element, Cardinal>)", expected: 1) {
                bounded.reallocate(capacity: 4)
            }
        }

        @Test
        func `Ring append up to by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.append(upTo: Tagged<Element, Cardinal>, initializingWith: (inout Span<Element>.Output) throws(Failure) -> Void)", expected: 0) {
                scratch.append(upTo: 1) { $0.append(3) }
                Benchmark.consume(scratch.pop(from: .back))
            }
        }

        @Test
        func `Ring prepend up to by hand`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record("Buffer.Ring.prepend(upTo: Tagged<Element, Cardinal>, initializingWith: (inout Span<Element>.Output) throws(Failure) -> Void)", expected: 0) {
                scratch.prepend(upTo: 1) { $0.append(3) }
                Benchmark.consume(scratch.pop(from: .front))
            }
        }

        @Test
        func `Ring bounded init head by hand with a checked capacity`() {
            Self.record("Buffer.Ring.Bounded.init(minimumCapacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity, head: Index<Element>)", expected: 1) {
                if let made = Bounded(minimumCapacity: .init(clamping: 4), head: 1) { Benchmark.consume(made.capacity) }
            }
        }

        @Test
        func `Ring bounded reallocate by hand with a checked capacity`() {
            var bounded = Self.filledBounded()
            Self.record("Buffer.Ring.Bounded.reallocate(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) {
                bounded.reallocate(capacity: .init(clamping: 4))
            }
        }

        @Test
        func `Ring append up to by hand with a checked capacity`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record(
                "Buffer.Ring.append(upTo: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity, initializingWith: (inout Span<Element>.Output) throws(Failure) -> Void)",
                expected: 0
            ) {
                scratch.append(upTo: .init(clamping: 1)) { $0.append(3) }
                Benchmark.consume(scratch.pop(from: .back))
            }
        }

        @Test
        func `Ring prepend up to by hand with a checked capacity`() {
            var scratch = Ring(minimumCapacity: 4)
            Self.record(
                "Buffer.Ring.prepend(upTo: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity, initializingWith: (inout Span<Element>.Output) throws(Failure) -> Void)",
                expected: 0
            ) {
                scratch.prepend(upTo: .init(clamping: 1)) { $0.append(3) }
                Benchmark.consume(scratch.pop(from: .front))
            }
        }
    }
#endif
