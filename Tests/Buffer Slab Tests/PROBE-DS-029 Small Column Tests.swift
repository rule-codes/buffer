#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `PROBE-DS-029 Small Column Tests` {}

    extension `PROBE-DS-029 Small Column Tests` {
        @Suite
        struct `Buffer.Slab — DS-029 Small-column probe` {

            typealias SmallColumn = Storage<Memory.Allocator<Memory.Small<64>>>.Contiguous<Int>

            @Test
            func `construct, insert, remove, and occupancy-walk a Memory.Small<64> column`() throws {

                var buffer = Buffer<SmallColumn>.Slab(minimumCapacity: .init(clamping: 8))
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 2)
                try buffer.insert(30, at: 5)

                #expect(buffer.occupancy == 3)

                var seen: [Index::Index<Bit::Bit>] = []
                buffer.occupied.forEach { seen.append($0) }
                #expect(seen.count == 3)
                #expect(buffer.isOccupied(at: 0) == true)
                #expect(buffer.isOccupied(at: 1) == false)
                #expect(buffer.isOccupied(at: 2) == true)
                #expect(buffer.isOccupied(at: 5) == true)

                #expect(buffer.remove(at: 2) == 20)
                #expect(buffer.occupancy == 2)
                #expect(buffer.isOccupied(at: 2) == false)
            }

            @Test
            func `clone a Memory.Small<64> column`() throws {

                var original = Buffer<SmallColumn>.Slab(minimumCapacity: .init(clamping: 8))
                try original.insert(10, at: 0)
                try original.insert(20, at: 3)

                var copy = original.clone()
                #expect(copy.occupancy == 2)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(0 as UInt))) == 10)
                #expect(copy.peek(at: Index::Index<Bit::Bit>(Ordinal(3 as UInt))) == 20)

                try copy.insert(99, at: 6)
                #expect(original.isOccupied(at: 6) == false)
                #expect(original.occupancy == 2)
            }
        }
    }
#endif
