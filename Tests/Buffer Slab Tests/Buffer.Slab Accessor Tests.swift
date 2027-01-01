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
        func `growable slab counts and visits its occupied slots`() throws {
            var slab = Slab(minimumCapacity: .init(clamping: 8))
            try slab.insert(1, at: 2)
            try slab.insert(2, at: 5)
            #expect(slab.count == 2)
            var seen: [Index::Index<Bit::Bit>] = []
            slab.forEach.occupied { seen.append($0) }
            #expect(seen == [2, 5])
        }

        @Test
        func `bounded slab counts, fills and visits its occupied slots`() throws {
            var slab = Slab.Bounded(minimumCapacity: .init(clamping: 2))
            try slab.insert(1, at: 0)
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
        func `an inline slab that a closure captures is iterated there`() throws {
            let slab = try Slab.Inline<4>([1, 2])
            let read = { () -> [Int] in
                var iterator = slab.iterableMakeIterator()
                var seen: [Int] = []
                while let element = iterator.next() { seen.append(element) }
                return seen
            }
            #expect(read() == [1, 2])
        }

        @Test
        func `small slab counts its elements`() throws {
            var slab = Slab.Small<4>()
            try slab.insert(1, at: 0)
            let count = slab.count
            #expect(count == 1)
        }

        @Test
        func `a slab is full once its last slot is taken`() throws {
            var slab = Slab(minimumCapacity: .init(clamping: 2))
            var bounded = Slab.Bounded(minimumCapacity: .init(clamping: 2))
            try slab.insert(1, at: 0)
            try bounded.insert(1, at: 0)
            #expect([slab.isFull, bounded.isFull] == [false, false])
            try slab.insert(2, at: 1)
            try bounded.insert(2, at: 1)
            #expect([slab.isFull, bounded.isFull] == [true, true])
        }

        @Test
        func `a small slab on the heap is full once its last slot is taken`() throws {
            var slab = Slab.Small<1>()
            try slab.insert(1, at: 1)
            let partly = slab.isFull
            #expect(slab.isSpilled == true)
            #expect(partly == false)
            try slab.insert(2, at: 0)
            let full = slab.isFull
            #expect(full)
        }

        @Test
        func `a bounded slab takes as many elements as its capacity and no more`() throws {
            let slab = try Slab.Bounded([1, 2], capacity: 2)
            #expect([slab.peek(at: 0), slab.peek(at: 1)] == [1, 2])
            #expect(throws: Slab.Error.capacityExceeded) { _ = try Slab.Bounded([1, 2, 3], capacity: 2) }
        }

        @Test
        func `a bounded slab of more slots than memory has throws`() {
            #expect(throws: Slab.Error.overflow) { _ = try Slab.Bounded([1], capacity: .max) }
        }

        @Test
        func `a slab, bounded or not, has the slots of its checked capacity`() throws {
            typealias Dense = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>
            let slab = Buffer<Dense>.Slab(minimumCapacity: try Dense.Capacity(3))
            var bounded = Buffer<Dense>.Slab.Bounded(minimumCapacity: try Dense.Capacity(5))
            #expect(slab.capacity == 3)
            try bounded.insert(1, at: 4)
            #expect(bounded.count == 1)
            #expect(throws: Buffer<Dense>.Slab.Error.bounds) { try bounded.insert(1, at: 5) }
        }
    }
#endif
