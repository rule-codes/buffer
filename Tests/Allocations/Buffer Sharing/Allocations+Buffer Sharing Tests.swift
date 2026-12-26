#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Buffer_Ring
    import Buffer_Sharing
    import Buffer_Storage
    import Index
    import Memory
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>
    private typealias Linear = Buffer<Column>.Linear
    private typealias Shared = Buffer<Linear>.Shared
    private typealias Ring = Buffer<Column>.Ring
    private typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Int>
    private struct Move: ~Copyable {}
    private typealias MovePool = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Move>
    private typealias SharedPool = Buffer<Pool>.Shared

    private protocol Making {
        func count() -> Int
    }

    private struct Maker<Element>: Making {
        func count() -> Int {
            let column = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Element>>.Linear(minimumCapacity: .zero)
            return Int(bitPattern: Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Element>>.Linear>.Shared(column).count)
        }
    }

    extension Allocations {
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var shared: Shared = {
            var made = Shared(Linear(minimumCapacity: 4))
            made.append(1)
            made.append(2)
            return made
        }()
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var scratch = Shared(Linear(minimumCapacity: 4))
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static var pool = SharedPool(Pool.create(slotCapacity: 4))
        // SAFETY: the counted suite is serialized; only its tests touch this fixture, one at a time.
        nonisolated(unsafe) private static let held = Self.pool.insert(7)

        @Test
        func `Shared init by hand`() {
            let maker: any Making = Maker<Int>()
            Self.record("__BufferShared.init(_:)", expected: 1) {
                Benchmark.consume(maker.count())
            }
        }

        @Test
        func `Shared init of a pool of move only elements by hand`() {
            Self.record(
                "__BufferShared.init(_: Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>) where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>",
                expected: 4
            ) {
                Benchmark.consume(Buffer<MovePool>.Shared(MovePool.create(slotCapacity: 4)).count)
            }
        }

        @Test
        func `Shared count by hand`() {
            Self.record("__BufferShared.count", expected: 0) { Benchmark.consume(Self.shared.count) }
        }

        @Test
        func `Shared capacity by hand`() {
            Self.record("__BufferShared.capacity", expected: 0) { Benchmark.consume(Self.shared.capacity) }
        }

        @Test
        func `Shared isUnique by hand`() {
            Self.record("__BufferShared.isUnique", expected: 0) { Benchmark.consume(Self.shared.isUnique) }
        }

        @Test
        func `Shared span by hand`() {
            Self.record("__BufferShared.span", expected: 0) { Benchmark.consume(Self.shared.span.count) }
        }

        @Test
        func `Shared subscript by hand`() {
            Self.record("__BufferShared.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.shared[1])
                Benchmark.consume(Self.pool[Self.held])
            }
        }

        @Test
        func `Shared read by hand`() {
            Self.record("__BufferShared.read(_:)", expected: 0) { Benchmark.consume(Self.shared.read { $0.count }) }
        }

        @Test
        func `Shared modify by hand`() {
            Self.record("__BufferShared.modify(_:)", expected: 0) { Benchmark.consume(Self.shared.modify { $0.count }) }
        }

        @Test
        func `Shared modify consuming by hand`() {
            Self.record("__BufferShared.modify(consuming:_:)", expected: 0) {
                Self.scratch.modify(consuming: 3) { buffer, value in buffer.append(value) }
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Shared with span by hand`() {
            Self.record("__BufferShared.withSpan(_:)", expected: 0) {
                Benchmark.consume(Self.shared.withSpan { $0.count })
            }
        }

        @Test
        func `Shared with mutable span by hand`() {
            Self.record("__BufferShared.withMutableSpan(_:)", expected: 0) {
                Benchmark.consume(Self.shared.withMutableSpan { $0.count })
            }
        }

        @Test
        func `Shared with mutable span unique by hand`() {
            Self.record("__BufferShared.withMutableSpan(assumingUnique:)", expected: 0) {
                Benchmark.consume(Self.shared.withMutableSpan(assumingUnique: { $0.count }))
            }
        }

        @Test
        func `Shared swapAt by hand`() {
            Self.record("__BufferShared.swapAt(_:_:)", expected: 0) {
                Self.shared.swapAt(0, 1)
                Self.shared.swapAt(0, 1)
            }
        }

        @Test
        func `Shared equal by hand`() {
            Self.record("__BufferShared.==(_:_:)", expected: 0) { Benchmark.consume(Self.shared == Self.shared) }
        }

        @Test
        func `Shared hash by hand`() {
            Self.record("__BufferShared.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Self.shared.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Shared append by hand`() {
            Self.record("__BufferShared.append(_:)", expected: 0) {
                Self.scratch.append(4)
                Benchmark.consume(Self.scratch.remove(from: .back))
            }
        }

        @Test
        func `Shared append unique by hand`() {
            Self.record("__BufferShared.append(assumingUnique:)", expected: 0) {
                Self.scratch.append(assumingUnique: 5)
                Benchmark.consume(Self.scratch.remove(assumingUnique: .back))
            }
        }

        @Test
        func `Shared remove from by hand`() {
            Self.record("__BufferShared.remove(from:)", expected: 0) {
                Self.scratch.append(6)
                Benchmark.consume(Self.scratch.remove(from: .front))
            }
        }

        @Test
        func `Shared remove unique by hand`() {
            Self.record("__BufferShared.remove(assumingUnique:)", expected: 0) {
                Self.scratch.append(assumingUnique: 7)
                Benchmark.consume(Self.scratch.remove(assumingUnique: .front))
            }
        }

        @Test
        func `Shared initialize by hand`() {
            Self.record("__BufferShared.initialize(at:to:)", expected: 0) {
                Self.scratch.initialize(at: 0, to: 8)
                Benchmark.consume(Self.scratch.move(at: 0))
            }
        }

        @Test
        func `Shared move by hand`() {
            Self.record("__BufferShared.move(at:)", expected: 0) {
                Self.scratch.initialize(at: 0, to: 9)
                Benchmark.consume(Self.scratch.move(at: 0))
            }
        }

        @Test
        func `Shared reserve by hand`() {
            Self.record("__BufferShared.reserve(minimum:)", expected: 0) { Self.scratch.reserve(minimum: 2) }
        }

        @Test
        func `Shared reallocate by hand`() {
            Self.record("__BufferShared.reallocate(capacity:)", expected: 1) { Self.scratch.reallocate(capacity: 4) }
        }

        @Test
        func `Shared unshare by hand`() {
            Self.record("__BufferShared.unshare()", expected: 3) {
                var copy = Self.shared
                copy.unshare()
                Benchmark.consume(copy.count)
            }
        }

        @Test
        func `Shared pool insert by hand`() {
            Self.record("__BufferShared.insert(_:)", expected: 0) {
                let handle = Self.pool.insert(10)
                Benchmark.consume(Self.pool.remove(handle))
            }
        }

        @Test
        func `Shared pool remove by hand`() {
            Self.record("__BufferShared.remove(_:)", expected: 0) {
                let handle = Self.pool.insert(11)
                Benchmark.consume(Self.pool.remove(handle))
            }
        }

        @Test
        func `Shared pool contains by hand`() {
            Self.record("__BufferShared.contains(_:)", expected: 0) { Benchmark.consume(Self.pool.contains(Self.held)) }
        }

        @Test
        func `Shared pool grow by hand`() {
            Self.record("__BufferShared.grow(to:)", expected: 0) { Self.pool.grow(to: 4) }
        }

        @Test
        func `Shared init linear by hand`() {
            Self.record(
                "__BufferShared.init(_: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear)",
                expected: 2
            ) {
                Benchmark.consume(Shared(Linear(minimumCapacity: 4)).count)
            }
        }

        @Test
        func `Shared init linear bounded by hand`() {
            Self.record(
                "__BufferShared.init(_: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear.Bounded)",
                expected: 2
            ) {
                Benchmark.consume(Buffer<Linear.Bounded>.Shared(Linear.Bounded(minimumCapacity: 4)).count)
            }
        }

        @Test
        func `Shared init ring by hand`() {
            Self.record(
                "__BufferShared.init(_: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring)",
                expected: 2
            ) {
                Benchmark.consume(Buffer<Ring>.Shared(Ring(minimumCapacity: 4)).count)
            }
        }

        @Test
        func `Shared init ring bounded by hand`() {
            Self.record(
                "__BufferShared.init(_: Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Ring.Bounded)",
                expected: 2
            ) {
                Benchmark.consume(Buffer<Ring.Bounded>.Shared(Ring.Bounded(minimumCapacity: 4)).count)
            }
        }

        @Test
        func `Shared init pool by hand`() {
            Self.record(
                "__BufferShared.init(_: Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>)",
                expected: 4
            ) {
                Benchmark.consume(SharedPool(Pool.create(slotCapacity: 4)).count)
            }
        }

        @Test
        func `Shared slot subscript by hand`() {
            Self.record("__BufferShared.subscript(_: Index<Element>)", expected: 0) {
                Benchmark.consume(Self.shared[1])
            }
        }

        @Test
        func `Shared handle subscript by hand`() {
            Self.record("__BufferShared.subscript(_: Store.Generational.Handle)", expected: 0) {
                Benchmark.consume(Self.pool[Self.held])
            }
        }
    }
#endif
