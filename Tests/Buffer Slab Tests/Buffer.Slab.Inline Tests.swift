#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `Buffer.Slab.Inline Tests` {}

    extension `Buffer.Slab.Inline Tests` {
        @Suite
        struct `Buffer.Slab.Inline` {

            @Test
            func `an array fills the slots from the first, and one element too many throws`() throws {
                typealias Slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<3>
                let slab = try Slab([1, 2, 3])
                var elements: [Int] = []
                var iterator: [Int].Iterator = slab.makeIterator()
                while let element = iterator.next() { elements.append(element) }
                #expect(elements == [1, 2, 3])
                #expect(throws: Slab.Error.capacityExceeded) { _ = try Slab([1, 2, 3, 4]) }
            }

            @Test
            func `insert and remove at specific slots`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<4>()
                let slot: Index::Index<Bit::Bit> = 2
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
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<4>()
                let s0: Index::Index<Bit::Bit> = 0
                let s2: Index::Index<Bit::Bit> = 2
                let s3: Index::Index<Bit::Bit> = 3
                try buffer.insert(10, at: s0)
                try buffer.insert(20, at: s2)
                try buffer.insert(30, at: s3)

                #expect(buffer.occupancy == 3)
                #expect(buffer.isOccupied(at: s0) == true)
                #expect(!buffer.isOccupied(at: 1) == true)
                #expect(buffer.isOccupied(at: s2) == true)
                #expect(buffer.isOccupied(at: s3) == true)
            }

            @Test
            func `slot reuse after removal`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<4>()
                let slot: Index::Index<Bit::Bit> = 1
                try buffer.insert(10, at: slot)
                _ = buffer.remove(at: slot)
                try buffer.insert(20, at: slot)
                #expect(buffer.remove(at: slot) == 20)
            }

            @Test
            func `firstVacant finds available slot`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<4>()
                let s0: Index::Index<Bit::Bit> = 0
                let s1: Index::Index<Bit::Bit> = 1
                try buffer.insert(10, at: s0)
                try buffer.insert(20, at: s1)

                let vacant = buffer.vacancy()
                #expect(vacant == 2)
            }

            @Test
            func `firstVacant returns nil when full`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<4>()
                let s0: Index::Index<Bit::Bit> = 0
                let s1: Index::Index<Bit::Bit> = 1
                let s2: Index::Index<Bit::Bit> = 2
                let s3: Index::Index<Bit::Bit> = 3
                try buffer.insert(10, at: s0)
                try buffer.insert(20, at: s1)
                try buffer.insert(30, at: s2)
                try buffer.insert(40, at: s3)
                #expect(buffer.isFull == true)

                let vacant = buffer.vacancy()
                #expect(vacant == nil)
            }

            @Test
            func `drain removes all elements`() throws {
                var buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<
                    8
                >([10, 20, 30])
                var drained: [Int] = []
                buffer.drain { drained.append($0) }
                #expect(buffer.isEmpty == true)
                #expect(drained.sorted() == [10, 20, 30])
            }

            @Test
            func `removeAll clears buffer`() throws {
                var buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<
                    8
                >([1, 2, 3])
                buffer.removeAll()
                #expect(buffer.isEmpty == true)
                #expect(buffer.occupancy == 0)
            }

            @Test
            func `peek reads without removing (Copyable)`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<8>()
                let slot: Index::Index<Bit::Bit> = 3
                try buffer.insert(42, at: slot)
                #expect(buffer.peek(at: slot) == 42)
                #expect(buffer.isOccupied(at: slot) == true)
            }

            @Test
            func `Sequence.Protocol iteration (Copyable)`() throws {
                let buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab.Inline<
                    8
                >([10, 20, 30])
                var collected: [Int] = []
                var iter: [Int].Iterator =
                    buffer.makeIterator()
                while let value = iter.next() {
                    collected.append(value)
                }
                #expect(collected == [10, 20, 30])
            }
        }
    }
#endif
