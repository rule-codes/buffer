#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `Buffer.Slab.Bounded Tests` {}

    extension `Buffer.Slab.Bounded Tests` {
        @Suite
        struct `Buffer.Slab.Bounded` {

            @Test
            func `insert and remove at specific slots`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                    minimumCapacity: .init(clamping: 8)
                )
                let slot: Index::Index<Bit::Bit> = 3
                try buffer.insert(42, at: slot)
                #expect(buffer.isOccupied(at: slot) == true)
                #expect(buffer.occupancy == 1)

                let value = buffer.remove(at: slot)
                #expect(value == 42)
                #expect(!buffer.isOccupied(at: slot) == true)
                #expect(buffer.isEmpty == true)
            }

            @Test
            func `sparse occupancy — non-contiguous slots`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 3)
                try buffer.insert(30, at: 7)

                #expect(buffer.occupancy == 3)
                #expect(buffer.isOccupied(at: 0) == true)
                #expect(!buffer.isOccupied(at: 1) == true)
                #expect(buffer.isOccupied(at: 3) == true)
                #expect(buffer.isOccupied(at: 7) == true)
            }

            @Test
            func `slot reuse after removal`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                    minimumCapacity: .init(clamping: 4)
                )
                let slot: Index::Index<Bit::Bit> = 1
                try buffer.insert(10, at: slot)
                _ = buffer.remove(at: slot)
                try buffer.insert(20, at: slot)
                #expect(buffer.remove(at: slot) == 20)
            }

            @Test
            func `firstVacant finds available slot`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                    minimumCapacity: .init(clamping: 4)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 1)

                let vacant = buffer.vacancy()
                #expect(vacant == 2)
            }

            @Test
            func `drain removes all elements`() throws {
                var buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab
                    .Bounded([10, 20, 30], capacity: 8)
                var drained: [Int] = []
                buffer.drain { drained.append($0) }
                #expect(buffer.isEmpty == true)
                #expect(drained.sorted() == [10, 20, 30])
            }

            @Test
            func `removeAll clears buffer`() throws {
                var buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab
                    .Bounded([1, 2, 3], capacity: 8)
                buffer.removeAll()
                #expect(buffer.isEmpty == true)
                #expect(buffer.occupancy == 0)
            }

            @Test
            func `peek reads without removing (Copyable)`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                    minimumCapacity: .init(clamping: 8)
                )
                let slot: Index::Index<Bit::Bit> = 5
                try buffer.insert(42, at: slot)
                #expect(buffer.peek(at: slot) == 42)
                #expect(buffer.isOccupied(at: slot) == true)
            }

            @Test
            func `deinit cleans up occupied slots`() throws {

                var buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded? =
                    Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                        minimumCapacity: .init(clamping: 4)
                    )
                try buffer!.insert(10, at: 0)
                try buffer!.insert(20, at: 2)
                buffer = nil

            }
        }
    }
#endif
