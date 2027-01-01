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

    enum `Buffer.Slab Occupancy Safety Tests` {}

    extension `Buffer.Slab Occupancy Safety Tests` {
        @Suite
        struct `Buffer.Slab - Occupancy Safety` {

            @Test
            func `insert at an occupied slot throws and keeps the element that is there`() throws {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                try buffer.insert(1, at: 1)
                #expect(throws: Slab.Error.occupied) { try buffer.insert(2, at: 1) }
                #expect(buffer.peek(at: 1) == 1)
                #expect(buffer.occupancy == 1)
            }

            @Test
            func `insert outside the slots throws and changes nothing`() {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                #expect(throws: Slab.Error.bounds) { try buffer.insert(1, at: 4) }
                #expect(throws: Slab.Error.bounds) { try buffer.insert(1, at: last) }
                #expect(buffer.isEmpty == true)
            }

            @Test
            func `remove at a vacant slot or outside the slots gives nothing`() throws {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                try buffer.insert(1, at: 0)
                #expect(buffer.remove(at: 1) == nil)
                #expect(buffer.remove(at: 4) == nil)
                #expect(buffer.remove(at: last) == nil)
                #expect(buffer.occupancy == 1)
            }

            @Test
            func `update at a vacant slot or outside the slots throws and changes nothing`() throws {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                try buffer.insert(1, at: 0)
                #expect(throws: Slab.Error.vacant) { try buffer.update(at: 1, with: 2) }
                #expect(throws: Slab.Error.vacant) { try buffer.update(at: 4, with: 2) }
                #expect(buffer.occupancy == 1)
                #expect(buffer.peek(at: 0) == 1)
            }

            @Test
            func `reading a vacant or removed slot or outside the slots gives nothing`() throws {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                try buffer.insert(1, at: 1)
                #expect(buffer.peek(at: 0) == nil)
                #expect(buffer.peek(at: 4) == nil)
                #expect(buffer.peek(at: last) == nil)
                _ = buffer.remove(at: 1)
                #expect(buffer.peek(at: 1) == nil)
            }

            @Test
            func `a slot outside the slots is not occupied`() throws {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                try buffer.insert(1, at: 3)
                #expect(buffer.isOccupied(at: 3) == true)
                #expect(buffer.isOccupied(at: 4) == false)
                #expect(buffer.isOccupied(at: last) == false)
            }

            @Test
            func `withElement reads an occupied slot in place and throws at a vacant one`() throws {
                var buffer = Slab(minimumCapacity: .init(clamping: 4))
                try buffer.insert(7, at: 1)
                #expect(try buffer.withElement(at: 1) { $0 } == 7)
                #expect(throws: Slab.Error.vacant) { try buffer.withElement(at: 0) { $0 } }
                #expect(throws: Slab.Error.vacant) { try buffer.withElement(at: 4) { $0 } }
            }

            @Test
            func `occupied-slot operations still succeed`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(minimumCapacity: .init(clamping: 4))

                try buffer.insert(1, at: 1)
                #expect(buffer.peek(at: 1) == 1)
                #expect(try buffer.update(at: 1, with: 2) == 1)
                #expect(buffer.remove(at: 1) == 2)
                try buffer.insert(3, at: 1)
                #expect(buffer.peek(at: 1) == 3)
            }
        }
    }
#endif
