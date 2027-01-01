#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    enum `Buffer.Slab Tests` {}

    extension `Buffer.Slab Tests` {
        @Suite
        struct `Buffer.Slab` {

            @Test
            func `init creates empty growable slab`() {
                let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                #expect(buffer.isEmpty == true)
                #expect(buffer.occupancy == .zero)
                #expect(buffer.isFull == false)
            }

            @Test
            func `insert and remove at specific slots`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                let slot: Index::Index<Bit::Bit> = 3
                try buffer.insert(42, at: slot)
                #expect(buffer.occupancy == 1)

                let value = buffer.remove(at: slot)
                #expect(value == 42)
                #expect(buffer.isEmpty == true)
            }

            @Test
            func `sparse occupancy — non-contiguous slots`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 3)
                try buffer.insert(30, at: 7)

                #expect(buffer.occupancy == 3)
            }

            @Test
            func `firstVacant returns correct slot`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 4)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 1)

                let vacant = buffer.vacancy()
                #expect(vacant == 2)
            }

            @Test
            func `slot reuse after removal`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 4)
                )
                let slot: Index::Index<Bit::Bit> = 1
                try buffer.insert(10, at: slot)
                _ = buffer.remove(at: slot)
                try buffer.insert(20, at: slot)
                #expect(buffer.remove(at: slot) == 20)
            }

            @Test
            func `multiple insert and remove`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 1)
                try buffer.insert(30, at: 2)
                #expect(buffer.occupancy == 3)

                let v1 = buffer.remove(at: 1)
                #expect(v1 == 20)
                #expect(buffer.occupancy == 2)

                try buffer.insert(40, at: 1)
                #expect(buffer.occupancy == 3)
                #expect(buffer.remove(at: 1) == 40)
            }

            @Test
            func `update replaces element`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)

                let old = try buffer.update(at: 0, with: 99)
                #expect(old == 10)
                #expect(buffer.remove(at: 0) == 99)
            }

            @Test
            func `drain removes all elements`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 3)
                try buffer.insert(30, at: 7)

                var drained: [Int] = []
                buffer.drain { drained.append($0) }
                #expect(buffer.isEmpty == true)
                #expect(drained.sorted() == [10, 20, 30])
            }

            @Test
            func `removeAll clears buffer`() throws {
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab(
                    minimumCapacity: .init(clamping: 8)
                )
                try buffer.insert(10, at: 0)
                try buffer.insert(20, at: 1)
                try buffer.insert(30, at: 2)
                buffer.removeAll()

                #expect(buffer.isEmpty == true)
                #expect(buffer.occupancy == .zero)
            }

            @Test
            func `deinit cleans up occupied slots`() throws {
                var buffer: Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab? = Buffer<
                    Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
                >.Slab(minimumCapacity: .init(clamping: 4))
                try buffer!.insert(10, at: 0)
                try buffer!.insert(20, at: 2)
                buffer = nil

            }
        }
    }
#endif
