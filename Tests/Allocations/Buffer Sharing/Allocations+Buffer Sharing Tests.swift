#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Buffer
    import Buffer_Linear
    import Buffer_Ring
    import Buffer_Sharing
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

    private func filled() -> Shared {
        var made = Shared(Linear(minimumCapacity: 4))
        made.append(1)
        made.append(2)
        return made
    }

    extension Allocations {
        @Test
        func `Shared init by hand`() {
            let maker: any Making = Maker<Int>()
            Self.record("__BufferShared.init(_:)", expected: 2) {
                Benchmark.consume(maker.count())
            }
        }

        @Test
        func `Shared init of a pool of move only elements by hand`() throws {
            Self.record(
                "__BufferShared.init(_: Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>) where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>",
                expected: 4
            ) {
                do throws(Memory.Pool.Error) {
                    Benchmark.consume(Buffer<MovePool>.Shared(try MovePool(slotCapacity: 4)).capacity)
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `Shared count by hand`() {
            let shared = filled()
            Self.record("__BufferShared.count", expected: 0) { Benchmark.consume(shared.count) }
        }

        @Test
        func `Shared capacity by hand`() {
            let shared = filled()
            Self.record("__BufferShared.capacity", expected: 0) { Benchmark.consume(shared.capacity) }
        }

        @Test
        func `Shared isUnique by hand`() {
            var shared = filled()
            Self.record("__BufferShared.isUnique", expected: 0) { Benchmark.consume(shared.isUnique) }
        }

        @Test
        func `Shared span by hand`() {
            let shared = filled()
            Self.record("__BufferShared.span", expected: 0) { Benchmark.consume(shared.span.count) }
        }

        @Test
        func `Shared subscript by hand`() throws {
            let shared = filled()
            var pool = SharedPool(try Pool(slotCapacity: 4))
            let held = pool.insert(7)
            Self.record("__BufferShared.subscript(_:)", expected: 0) {
                Benchmark.consume(shared[1])
                Benchmark.consume(pool[held])
            }
        }

        @Test
        func `Shared read by hand`() {
            let shared = filled()
            Self.record("__BufferShared.read(_:)", expected: 0) { Benchmark.consume(shared.read { $0.count }) }
        }

        @Test
        func `Shared modify by hand`() {
            var shared = filled()
            Self.record("__BufferShared.modify(_:)", expected: 0) { Benchmark.consume(shared.modify { $0.count }) }
        }

        @Test
        func `Shared modify consuming by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.modify(consuming:_:)", expected: 0) {
                scratch.modify(consuming: 3) { buffer, value in buffer.append(value) }
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Shared with span by hand`() {
            let shared = filled()
            Self.record("__BufferShared.withSpan(_:)", expected: 0) {
                Benchmark.consume(shared.withSpan { $0.count })
            }
        }

        @Test
        func `Shared with mutable span by hand`() {
            var shared = filled()
            Self.record("__BufferShared.withMutableSpan(_:)", expected: 0) {
                Benchmark.consume(shared.withMutableSpan { $0.count })
            }
        }

        @Test
        func `Shared swapAt by hand`() {
            var shared = filled()
            Self.record("__BufferShared.swapAt(_:_:)", expected: 0) {
                shared.swapAt(0, 1)
                shared.swapAt(0, 1)
            }
        }

        @Test
        func `Shared equal by hand`() {
            let shared = filled()
            Self.record("__BufferShared.==(_:_:)", expected: 0) { Benchmark.consume(shared == shared) }
        }

        @Test
        func `Shared hash by hand`() {
            let shared = filled()
            Self.record("__BufferShared.hash(into:)", expected: 0) {
                var hasher = Hasher()
                shared.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Shared append by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.append(_:)", expected: 0) {
                scratch.append(4)
                Benchmark.consume(scratch.remove(from: .back))
            }
        }

        @Test
        func `Shared remove from by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.remove(from:)", expected: 0) {
                scratch.append(6)
                Benchmark.consume(scratch.remove(from: .front))
            }
        }

        @Test
        func `Shared initialize by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.initialize(at:to:)", expected: 0) {
                scratch.initialize(at: 0, to: 8)
                Benchmark.consume(scratch.move(at: 0))
            }
        }

        @Test
        func `Shared move by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.move(at:)", expected: 0) {
                scratch.initialize(at: 0, to: 9)
                Benchmark.consume(scratch.move(at: 0))
            }
        }

        @Test
        func `Shared reserve by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record(
                "__BufferShared.reserve(minimum: Tagged<Element, Cardinal>) where B == Buffer<Storage<Memory.Allocator<Resource>>.Contiguous<Element>>.Linear, Element: Copyable, Resource: Memory.Growable",
                expected: 0
            ) { scratch.reserve(minimum: 2) }
        }

        @Test
        func `Shared reserve by hand with a checked capacity`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.reserve(minimum: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 0) { scratch.reserve(minimum: .init(clamping: 2)) }
        }

        @Test
        func `Shared reallocate by hand`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.reallocate(capacity: Tagged<Element, Cardinal>)", expected: 1) { scratch.reallocate(capacity: 4) }
        }

        @Test
        func `Shared reallocate by hand with a checked capacity`() {
            var scratch = Shared(Linear(minimumCapacity: 4))
            Self.record("__BufferShared.reallocate(capacity: Storage<Memory.Allocator<Resource>>.Contiguous<Element>.Capacity)", expected: 1) { scratch.reallocate(capacity: .init(clamping: 4)) }
        }

        @Test
        func `Shared unshare by hand`() {
            let shared = filled()
            Self.record("__BufferShared.unshare()", expected: 3) {
                var copy = shared
                copy.unshare()
                Benchmark.consume(copy.count)
            }
        }

        @Test
        func `Shared pool insert by hand`() throws {
            var pool = SharedPool(try Pool(slotCapacity: 4))
            Self.record("__BufferShared.insert(_:)", expected: 0) {
                let handle = pool.insert(10)
                Benchmark.consume(pool.remove(handle))
            }
        }

        @Test
        func `Shared pool remove by hand`() throws {
            var pool = SharedPool(try Pool(slotCapacity: 4))
            Self.record("__BufferShared.remove(_:)", expected: 0) {
                let handle = pool.insert(11)
                Benchmark.consume(pool.remove(handle))
            }
        }

        @Test
        func `Shared pool contains by hand`() throws {
            var pool = SharedPool(try Pool(slotCapacity: 4))
            let held = pool.insert(7)
            Self.record("__BufferShared.contains(_:)", expected: 0) { Benchmark.consume(pool.contains(held)) }
        }

        @Test
        func `Shared pool grow by hand`() throws {
            var pool = SharedPool(try Pool(slotCapacity: 4))
            Self.record("__BufferShared.reserve(minimum: Tagged<Element, Cardinal>) where B == Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>", expected: 0) {
                do {
                    try pool.reserve(minimum: 4)
                } catch {
                    Benchmark.consume(0)
                }
            }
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
        func `Shared init pool by hand`() throws {
            Self.record(
                "__BufferShared.init(_: Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Element>)",
                expected: 4
            ) {
                do throws(Memory.Pool.Error) {
                    Benchmark.consume(SharedPool(try Pool(slotCapacity: 4)).capacity)
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `Shared slot subscript by hand`() {
            let shared = filled()
            Self.record("__BufferShared.subscript(_: Index<Element>)", expected: 0) {
                Benchmark.consume(shared[1])
            }
        }

        @Test
        func `Shared handle subscript by hand`() throws {
            var pool = SharedPool(try Pool(slotCapacity: 4))
            let held = pool.insert(7)
            Self.record("__BufferShared.subscript(_: Store.Generational.Handle)", expected: 0) {
                Benchmark.consume(pool[held])
            }
        }

        @Test
        func `Shared occupied by hand`() {
            let shared = filled()
            Self.record("__BufferShared.occupied(from:)", expected: 0) { Benchmark.consume(shared.occupied(from: 1)) }
        }
    }
#endif
