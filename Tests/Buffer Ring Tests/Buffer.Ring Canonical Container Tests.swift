#if Ring
    import Buffer
    import Buffer_Ring
    import Index
    import Memory
    import Storage
    import Testing

    extension `Buffer.Ring Tests` {
        @Suite
        struct `Canonical Container` {
            @Test
            func `Ring spells the cyclic column; the bounded ring chains through the alias`() throws {
                var r = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring(minimumCapacity: .init(clamping: 4))
                r.push(1, to: .back)
                r.push(2, to: .back)
                #expect(r.count == 2)
                let b = try Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Ring.Bounded([10, 20], capacity: 4)
                #expect(b.count == 2)
            }
        }
    }
#endif
