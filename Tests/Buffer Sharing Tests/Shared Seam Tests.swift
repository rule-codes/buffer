#if Sharing
    import Buffer
    import Buffer_Linear
    import Buffer_Ring
    import Buffer_Sharing
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
    private typealias Linear = Buffer<Column>.Linear
    private typealias SharedLinear = Buffer<Linear>.Shared
    private typealias SharedRing = Buffer<Buffer<Column>.Ring.Bounded>.Shared
    private typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>

    private struct Unique: ~Copyable {
        let value: Int
    }

    @Suite
    struct `Shared Seam Tests` {

        @Test
        func `a copy makes the box shared until the copy is dropped`() {
            var first = SharedLinear(Linear(minimumCapacity: .init(clamping: 2)))
            let alone = first.isUnique
            #expect(alone)
            do {
                let second = first
                let whileCopied = first.isUnique
                #expect(whileCopied == false)
                withExtendedLifetime(second) {}
            }
        }

        @Test
        func `swapping through a copy leaves the original in order`() {
            var linear = Linear(minimumCapacity: .init(clamping: 2))
            linear.append(1)
            linear.append(2)
            var first = SharedLinear(linear)
            let second = first
            first.swapAt(0, 1)
            #expect(first[0] == 2)
            #expect(second[0] == 1)
        }

        @Test
        func `an empty shared column has an empty span`() {
            let shared = SharedLinear(Linear(minimumCapacity: .init(clamping: .zero)))
            #expect(shared.span.count == 0)
        }

        @Test
        func `writing a shared bounded ring clones it first`() {
            var ring = Buffer<Column>.Ring.Bounded(minimumCapacity: .init(clamping: 2))
            _ = ring.push(1, to: .back)
            var first = SharedRing(ring)
            let second = first
            _ = first.move(at: 0)
            #expect(second.count == 1)
            #expect(first.count == 0)
        }

        @Test
        func `a shared generational store holds what it is given`() throws {
            var shared = try Buffer<Pool.Generational<Int>>.Shared(Pool.Generational<Int>(slotCapacity: 2))
            let handle = shared.insert(7)
            #expect(shared.contains(handle))
            _ = shared.remove(handle)
            #expect(shared.contains(handle) == false)
        }

        @Test
        func `a shared generational store takes noncopyable elements`() throws {
            var shared = try Buffer<Pool.Generational<Unique>>.Shared(Pool.Generational<Unique>(slotCapacity: 2))
            let handle = shared.insert(Unique(value: 3))
            #expect(shared[handle].value == 3)
        }

        @Test
        func `a linear buffer whose capacity does not fit in the address space is refused`() async {
            await #expect(processExitsWith: .failure) {
                _ =
                    Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear(
                        minimumCapacity: .init(clamping: Tagged<Int, Cardinal>(UInt(Int.max)))
                    ).count
            }
        }

        @Test
        func `a shared generational store that grows past the address space throws`() throws {
            var shared = try Buffer<Pool.Generational<Int>>.Shared(Pool.Generational<Int>(slotCapacity: 2))
            #expect(throws: Memory.Pool.Error.invalidCapacity) {
                try shared.reserve(minimum: Tagged<Int, Cardinal>(UInt(Int.max)))
            }
        }

        @Test
        func `a shared linear buffer reserves and reallocates a checked capacity`() throws {
            typealias Dense = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>
            var shared = Buffer<Buffer<Dense>.Linear>.Shared(Buffer<Dense>.Linear())
            shared.append(1)
            let copy = shared
            shared.reserve(minimum: try Dense.Capacity(6))
            #expect(shared.capacity == 6)
            #expect(copy.capacity == 1)
            shared.reallocate(capacity: try Dense.Capacity(2))
            #expect(shared.capacity == 2)
        }
    }
#endif
