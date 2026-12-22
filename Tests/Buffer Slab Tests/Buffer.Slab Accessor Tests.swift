#if Slab
    import Buffer
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
    private typealias Slab = Buffer<Column>.Slab

    @Suite
    struct `Buffer.Slab Accessor Tests` {

        @Test
        func `growable slab counts and visits its occupied slots`() {
            var slab = Slab(minimumCapacity: 8)
            slab.insert(1, at: 2)
            slab.insert(2, at: 5)
            #expect(slab.count == 2)
            var seen: [Index::Index<Bit::Bit>] = []
            slab.forEach.occupied { seen.append($0) }
            #expect(seen == [2, 5])
        }

        @Test
        func `bounded slab counts, fills and visits its occupied slots`() {
            var slab = Slab.Bounded(minimumCapacity: 2)
            slab.insert(1, at: 0)
            #expect(slab.count == 1)
            let partly = slab.isFull
            #expect(partly == false)
            var seen: [Index::Index<Bit::Bit>] = []
            slab.forEach.occupied { seen.append($0) }
            #expect(seen == [0])
        }

        @Test
        func `inline slab counts and iterates its elements`() throws {
            let slab = try Slab.Inline<4>([1, 2])
            let count = slab.count
            #expect(count == 2)
            var iterator = slab.iterableMakeIterator()
            var seen: [Int] = []
            while let element = iterator.next() { seen.append(element) }
            #expect(seen == [1, 2])
        }

        @Test
        func `small slab counts its elements`() {
            var slab = Slab.Small<4>()
            slab.insert(1, at: 0)
            let count = slab.count
            #expect(count == 1)
        }

        @Test
        func `static header is full once every bit of its words is set`() {
            var header = Slab.Header.Static<1>()
            let empty = header.isFull
            #expect(empty == false)
            for bit in 0..<UInt.bitWidth {
                header.bitmap[Index::Index<Bit::Bit>(Ordinal(UInt(bit)))] = true
            }
            let full = header.isFull
            #expect(full)
        }
    }
#endif
