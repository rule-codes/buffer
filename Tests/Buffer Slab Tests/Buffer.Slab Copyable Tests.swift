#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `Buffer.Slab Copyable Tests` {}

    extension `Buffer.Slab Copyable Tests` {
        @Suite
        struct `Buffer.Slab Clone & Teardown` {

            @Test
            func `clone preserves the occupied slots`() throws {
                var original = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try original.insert(10, at: 0)
                try original.insert(20, at: 3)
                try original.insert(30, at: 7)

                let copy = original.clone()
                #expect(copy.occupancy == 3)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(0 as UInt))) == 10)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(3 as UInt))) == 20)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(7 as UInt))) == 30)

                #expect(original.occupancy == 3)
            }

            @Test
            func `clone yields an independent copy`() throws {
                var original = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try original.insert(10, at: 0)
                try original.insert(20, at: 3)

                var copy = original.clone()

                #expect(copy.occupancy == 2)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(0 as UInt))) == 10)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(3 as UInt))) == 20)

                try copy.insert(77, at: 5)
                _ = copy.remove(at: 0)
                #expect(original.isOccupied(at: 5) == false)
                #expect(original.isOccupied(at: 0) == true)
                #expect(original.occupancy == 2)

                try original.insert(99, at: 6)
                #expect(copy.isOccupied(at: 6) == false)
            }

            @Test
            func `clone of an empty slab is empty`() {
                let original = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 4)
                )
                let copy = original.clone()
                #expect(copy.isEmpty == true)
                #expect(copy.occupancy == .zero)
            }

            @Test
            func `original and clone each free exactly once`() throws {

                var original = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 4)
                )
                try original.insert(10, at: 0)
                try original.insert(20, at: 2)
                do {
                    let copy = original.clone()
                    #expect(copy.occupancy == 2)
                }

                #expect(original.occupancy == 2)
            }

            @Test
            func `Bounded clone preserves the occupied slots`() throws {
                var original = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Bounded(
                    minimumCapacity: .init(clamping: 8)
                )
                try original.insert(10, at: 0)
                try original.insert(20, at: 3)

                let copy = original.clone()
                #expect(copy.occupancy == 2)
                #expect(copy.peek(at: 0) == 10)
                #expect(copy.peek(at: 3) == 20)
                #expect(original.occupancy == 2)
            }

            @Test
            func `bitmap stays synced after insert-remove cycle`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 1)
                try buffer.insert(30, at: 2)
                _ = buffer.remove(at: 1)

                #expect(buffer.occupancy == 2)
                #expect(buffer.isOccupied(at: 0) == true)
                #expect(buffer.isOccupied(at: 1) == false)
                #expect(buffer.isOccupied(at: 2) == true)
            }

            @Test
            func `bitmap stays synced after removeAll`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 3)
                buffer.removeAll()

                #expect(buffer.isEmpty == true)
                #expect(buffer.occupancy == .zero)
            }

            @Test
            func `bitmap stays synced after drain`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 3)
                buffer.drain { _ in }

                #expect(buffer.isEmpty == true)
            }

            @Test
            func `update preserves the new value`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                _ = try buffer.update(at: 0, with: 99)
                #expect(buffer.peek(at: Index::Index<Bit::Bit>(Ordinal(0 as UInt))) == 99)
            }
        }
    }
#endif
