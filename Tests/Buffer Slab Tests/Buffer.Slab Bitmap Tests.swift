#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `Buffer.Slab Bitmap Tests` {}

    extension `Buffer.Slab Bitmap Tests` {
        @Suite
        struct `Buffer.Slab Bitmap` {

            @Test
            func `init creates empty bitmap`() {
                let slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(minimumCapacity: .init(clamping: 8))
                #expect(slab.isEmpty == true)
                #expect(!slab.isFull == true)
                #expect(slab.occupancy == 0)
            }

            @Test
            func `isOccupied tracks bitmap state`() throws {
                var slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(minimumCapacity: .init(clamping: 8))
                let slot: Index::Index<Bit::Bit> = 3
                #expect(!slab.isOccupied(at: slot) == true)

                try slab.insert(1, at: slot)
                #expect(slab.isOccupied(at: slot) == true)
            }

            @Test
            func `occupancy reflects popcount`() throws {
                var slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(minimumCapacity: .init(clamping: 8))
                try slab.insert(1, at: 0)
                try slab.insert(1, at: 3)
                try slab.insert(1, at: 7)
                #expect(slab.occupancy == 3)
            }

            @Test
            func `firstVacant scans for empty slot`() throws {
                var slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(minimumCapacity: .init(clamping: 4))
                try slab.insert(1, at: 0)
                try slab.insert(1, at: 1)
                let vacant = slab.vacancy()
                #expect(vacant == 2)
            }

            @Test
            func `firstVacant returns nil when full`() throws {
                var slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(minimumCapacity: .init(clamping: 4))
                try slab.insert(1, at: 0)
                try slab.insert(1, at: 1)
                try slab.insert(1, at: 2)
                try slab.insert(1, at: 3)
                let vacant = slab.vacancy()
                #expect(vacant == nil)
            }
        }
    }
#endif
