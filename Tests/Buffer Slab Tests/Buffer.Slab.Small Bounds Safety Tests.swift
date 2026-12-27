#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    private typealias Slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab
    private let last = Index::Index<Bit::Bit>(Ordinal(UInt.max))

    enum `Buffer.Slab.Small Bounds Safety Tests` {}

    extension `Buffer.Slab.Small Bounds Safety Tests` {
        @Suite
        struct `Buffer.Slab.Small - Bounds Safety` {

            @Test(.timeLimit(.minutes(1)))
            func
                `insert at slot equal to inlineCapacity with vacancies forces a spill instead of an out-of-bounds write`()
                async throws
            {
                await #expect(processExitsWith: .success) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab
                        .Small<4>()
                    try buffer.insert(10, at: 0)
                    try buffer.insert(99, at: 4)
                    precondition(buffer.isSpilled, "slot >= inlineCapacity must force a heap spill")
                    precondition(buffer.occupancy == 2, "both elements must survive the spill")
                    precondition(
                        buffer.peek(at: 0) == 10,
                        "the pre-spill element must survive the move"
                    )
                    precondition(
                        buffer.peek(at: 4) == 99,
                        "the out-of-range insert must land at its own slot on heap"
                    )
                }

            }

            @Test(.timeLimit(.minutes(1)))
            func `insert at slot equal to 2 times inlineCapacity sizes the heap spill to cover it`() async throws {
                await #expect(processExitsWith: .success) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()

                    try buffer.insert(7, at: 8)
                    precondition(buffer.isSpilled, "must spill")
                    precondition(buffer.isOccupied(at: 8), "the far slot must be reachable post-spill")
                    precondition(buffer.peek(at: 8) == 7, "the far slot's value must be intact")
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `isOccupied at an out-of-inline-range slot reads vacant instead of trapping`() async {
                await #expect(processExitsWith: .success) {
                    let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()

                    precondition(
                        buffer.isOccupied(at: 4) == false,
                        "slot 4 was never occupiable inline — must read vacant, not trap"
                    )
                    precondition(buffer.isOccupied(at: 100) == false, "same for a slot far past capacity")
                }
            }

            @Test
            func `remove, update and peek outside the inline slots give nothing or throw`() {
                var buffer = Slab.Small<4>()
                #expect(buffer.remove(at: 4) == nil)
                #expect(buffer.peek(at: 4) == nil)
                #expect(throws: Slab.Error.vacant) { try buffer.update(at: 4, with: 1) }
                #expect(buffer.isEmpty == true)
            }

            @Test(.timeLimit(.minutes(1)))
            func `heap-mode insert past the heap capacity grows instead of writing out of bounds`() async throws {
                await #expect(processExitsWith: .success) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()
                    try buffer.insert(1, at: 0)
                    try buffer.insert(2, at: 8)
                    precondition(buffer.isSpilled, "must spill")
                    try buffer.insert(3, at: 1000)
                    precondition(buffer.isSpilled, "must stay on the heap")
                    precondition(buffer.occupancy == 3, "every element must survive the growth")
                    precondition(buffer.peek(at: 0) == 1, "slot 0 must keep its element")
                    precondition(buffer.peek(at: 8) == 2, "slot 8 must keep its element")
                    precondition(buffer.peek(at: 1000) == 3, "the far insert must land at its own slot")
                }
            }

            @Test
            func `insert at an occupied slot throws, inline and on the heap`() throws {
                var buffer = Slab.Small<4>()
                try buffer.insert(1, at: 3)
                #expect(throws: Slab.Error.occupied) { try buffer.insert(2, at: 3) }
                #expect(buffer.isSpilled == false)
                try buffer.insert(3, at: 8)
                #expect(throws: Slab.Error.occupied) { try buffer.insert(4, at: 8) }
                #expect(buffer.peek(at: 3) == 1)
                #expect(buffer.peek(at: 8) == 3)
                #expect(buffer.occupancy == 2)
            }

            @Test
            func `a vacant heap slot gives nothing or throws`() throws {
                var buffer = Slab.Small<4>()
                try buffer.insert(1, at: 8)
                #expect(buffer.remove(at: 7) == nil)
                #expect(buffer.peek(at: 7) == nil)
                #expect(throws: Slab.Error.vacant) { try buffer.update(at: 7, with: 2) }
                #expect(buffer.occupancy == 1)
            }

            @Test
            func `insert at a slot no storage can hold throws and keeps every element`() throws {
                var buffer = Slab.Small<4>()
                try buffer.insert(1, at: 0)
                #expect(throws: Slab.Error.overflow) { try buffer.insert(2, at: last) }
                #expect(buffer.isSpilled == false)
                #expect(buffer.peek(at: 0) == 1)
                try buffer.insert(3, at: 8)
                #expect(throws: Slab.Error.overflow) { try buffer.insert(4, at: last) }
                #expect(buffer.peek(at: 0) == 1)
                #expect(buffer.peek(at: 8) == 3)
                #expect(buffer.occupancy == 2)
            }
        }
    }
#endif
