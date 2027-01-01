#if Sharing
    import Buffer
    import Buffer_Linear
    import Buffer_Ring
    import Buffer_Sharing
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    private typealias Column<E: ~Copyable> = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>
    private typealias SharedLinear<E: ~Copyable> = Buffer<Buffer<Column<E>>.Linear>.Shared
    private typealias SharedRing = Buffer<Buffer<Column<Int>>.Ring>.Shared
    private typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Int>
    private typealias SharedPool = Buffer<Pool>.Shared

    private func linear(_ elements: Int...) -> SharedLinear<Int> {
        var shared = SharedLinear<Int>(Buffer<Column<Int>>.Linear(minimumCapacity: .init(clamping: 4)))
        for element in elements { shared.append(element) }
        return shared
    }

    private func pool() throws(Memory.Pool.Error) -> SharedPool { SharedPool(try Pool(slotCapacity: 2)) }

    private func generic<E: ~Copyable>(linearOf _: E.Type) -> SharedLinear<E> {
        SharedLinear<E>(Buffer<Column<E>>.Linear(minimumCapacity: .init(clamping: 1)))
    }

    private func generic<E: ~Copyable>(boundedLinearOf _: E.Type) -> Buffer<Buffer<Column<E>>.Linear.Bounded>.Shared {
        .init(Buffer<Column<E>>.Linear.Bounded(minimumCapacity: .init(clamping: 1)))
    }

    private func generic<E: ~Copyable>(ringOf _: E.Type) -> Buffer<Buffer<Column<E>>.Ring>.Shared {
        .init(Buffer<Column<E>>.Ring(minimumCapacity: .init(clamping: 1)))
    }

    private func generic<E: ~Copyable>(boundedRingOf _: E.Type) -> Buffer<Buffer<Column<E>>.Ring.Bounded>.Shared {
        .init(Buffer<Column<E>>.Ring.Bounded(minimumCapacity: .init(clamping: 1)))
    }

    private func generic<E: ~Copyable>(
        poolOf _: E.Type
    ) throws -> Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>>.Shared {
        .init(try Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<E>(slotCapacity: 1))
    }

    @Suite
    struct `Shared Uniqueness Tests` {

        @Test
        func `a write to one copy of a linear buffer leaves the other as it was`() {
            let kept = linear(1, 2)
            var written = kept
            written.initialize(at: 2, to: 3)
            #expect(written.capacity == kept.capacity)
            #expect(kept.count == 2)
            #expect(written.count == 3)

            var removed = kept
            #expect(removed.remove(from: .front) == 1)
            #expect(kept[0] == 1)

            var spanned = kept
            spanned.withMutableSpan { $0[0] = 9 }
            #expect(kept[0] == 1)
            #expect(spanned[0] == 9)
        }

        @Test
        func `room made in one copy of a linear buffer is not in the other`() {
            let kept = linear(1, 2)
            let capacity = kept.capacity
            var reserved = kept
            reserved.reserve(minimum: .init(clamping: 64))
            var moved = kept
            moved.reallocate(capacity: .init(clamping: 32))
            #expect(kept.capacity == capacity)
            #expect(reserved.capacity >= 64)
            #expect(moved.capacity >= 32)
            #expect(kept == reserved)
            #expect(kept == moved)
        }

        @Test
        func `a write to one copy of a generational store leaves the other as it was`() throws {
            var kept = try pool()
            let handle = kept.insert(1)

            var inserted = kept
            let second = inserted.insert(2)
            #expect(inserted.contains(second))
            #expect(!kept.contains(second))

            var removed = kept
            #expect(removed.remove(handle) == 1)
            #expect(kept.contains(handle))

            var written = kept
            written[handle] = 5
            #expect(kept[handle] == 1)
            #expect(written[handle] == 5)

            var grown = kept
            try grown.reserve(minimum: 8)
            #expect(kept.capacity == 2)
            #expect(grown.capacity == 8)
        }

        @Test
        func `stores with a gap are equal where the same slots hold the same elements`() throws {
            func gapped(_ elements: Int...) throws(Memory.Pool.Error) -> SharedPool {
                var shared = try pool()
                let first = shared.insert(0)
                for element in elements { _ = shared.insert(element) }
                _ = shared.remove(first)
                return shared
            }
            var first = try pool()
            _ = first.insert(5)
            #expect(try gapped(5) == gapped(5))
            #expect(try gapped(5).hashValue == gapped(5).hashValue)
            #expect(try gapped(5) != gapped(6))
            #expect(try gapped(5) != first)
            #expect(try first != gapped(5))
            #expect(try gapped() == pool())
        }

        @Test
        func `a linear buffer made for elements that need not be copyable is copied on a write`() {
            let kept = generic(linearOf: Int.self)
            var written = kept
            written.append(1)
            #expect(kept.count == 0)
            #expect(written.count == 1)
        }

        @Test
        func `a bounded linear buffer made for elements that need not be copyable is copied on a write`() {
            let kept = generic(boundedLinearOf: Int.self)
            var written = kept
            written.initialize(at: 0, to: 1)
            #expect(kept.count == 0)
            #expect(written.count == 1)
        }

        @Test
        func `a ring made for elements that need not be copyable is copied on a write`() {
            let kept = generic(ringOf: Int.self)
            var written = kept
            written.initialize(at: 0, to: 1)
            #expect(kept.count == 0)
            #expect(written.count == 1)
        }

        @Test
        func `a bounded ring made for elements that need not be copyable is copied on a write`() {
            let kept = generic(boundedRingOf: Int.self)
            var written = kept
            written.initialize(at: 0, to: 1)
            #expect(kept.count == 0)
            #expect(written.count == 1)
        }

        @Test
        func `a generational store made for elements that need not be copyable is copied on a write`() throws {
            let kept = try generic(poolOf: Int.self)
            var written = kept
            _ = written.insert(1)
            #expect(kept.count == 0)
            #expect(written.count == 1)
        }

        @Test
        func `equal counts with other elements are not equal and hash apart`() {
            #expect(linear(1, 2) != linear(1, 3))
            #expect(linear(1, 2).hashValue != linear(1, 3).hashValue)
            #expect(linear(1, 2).hashValue == linear(1, 2).hashValue)
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.hang)
            func `reading at the count of a ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = SharedRing(Buffer<Column<Int>>.Ring(minimumCapacity: .init(clamping: 2)))
                    shared.initialize(at: 0, to: 1)
                    _ = shared[1]
                }
            }

            @Test(.hang)
            func `writing at the count of a ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = SharedRing(Buffer<Column<Int>>.Ring(minimumCapacity: .init(clamping: 2)))
                    shared.initialize(at: 0, to: 1)
                    shared[1] = 2
                }
            }

            @Test(.hang)
            func `initialize past the count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = linear(1)
                    shared.initialize(at: 2, to: 2)
                }
            }

            @Test(.hang)
            func `move from an empty buffer traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = linear()
                    _ = shared.move(at: 0)
                }
            }

            @Test(.hang)
            func `swapping past the capacity traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = linear(1)
                    shared.swapAt(0, 99)
                }
            }

            @Test(.hang)
            func `reading with a handle whose element is gone traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = try pool()
                    let handle = shared.insert(1)
                    _ = shared.remove(handle)
                    _ = shared[handle]
                }
            }

            @Test(.hang)
            func `writing with a handle whose element is gone traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = try pool()
                    let handle = shared.insert(1)
                    _ = shared.remove(handle)
                    shared[handle] = 2
                }
            }

            @Test(.hang)
            func `inserting into a full store traps`() async {
                await #expect(processExitsWith: .failure) {
                    var shared = try pool()
                    for element in 0..<3 { _ = shared.insert(element) }
                }
            }
        #endif
    }
#endif
