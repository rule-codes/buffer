#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `Buffer.Slab.Small Bounds Safety Tests` {}

    extension `Buffer.Slab.Small Bounds Safety Tests` {
        @Suite
        struct `Buffer.Slab.Small - Bounds Safety` {

            @Test(.timeLimit(.minutes(1)))
            func
                `insert at slot equal to inlineCapacity with vacancies forces a spill instead of an out-of-bounds write`()
                async
            {
                await #expect(processExitsWith: .success) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab
                        .Small<4>()
                    buffer.insert(10, at: 0)
                    buffer.insert(99, at: 4)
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
            func `insert at slot equal to 2 times inlineCapacity sizes the heap spill to cover it`() async {
                await #expect(processExitsWith: .success) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()

                    buffer.insert(7, at: 8)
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

            @Test(.timeLimit(.minutes(1)))
            func `remove and update at an out-of-inline-range slot trap instead of reading out of bounds`()
                async
            {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()
                    _ = buffer.remove(at: 4)
                }
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()
                    _ = buffer.update(at: 4, with: 1)
                }
            }
            @Test(.timeLimit(.minutes(1)))
            func `heap-mode insert past the heap capacity grows instead of writing out of bounds`() async {
                await #expect(processExitsWith: .success) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()
                    buffer.insert(1, at: 0)
                    buffer.insert(2, at: 8)
                    precondition(buffer.isSpilled, "must spill")
                    buffer.insert(3, at: 1000)
                    precondition(buffer.isSpilled, "must stay on the heap")
                    precondition(buffer.occupancy == 3, "every element must survive the growth")
                    precondition(buffer.peek(at: 0) == 1, "slot 0 must keep its element")
                    precondition(buffer.peek(at: 8) == 2, "slot 8 must keep its element")
                    precondition(buffer.peek(at: 1000) == 3, "the far insert must land at its own slot")
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `heap-mode insert at an occupied slot traps`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()
                    buffer.insert(1, at: 8)
                    buffer.insert(2, at: 8)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `heap-mode remove at a vacant slot traps`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Small<
                        4
                    >()
                    buffer.insert(1, at: 8)
                    _ = buffer.remove(at: 7)
                }
            }
        }
    }
#endif
