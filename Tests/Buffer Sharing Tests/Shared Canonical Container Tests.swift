#if Sharing
    import Buffer
    import Buffer_Linear
    import Cardinal
    import Index
    import Memory
    import Buffer_Sharing
    import Storage
    import Tagged
    import Testing

    extension `Shared Tests` {
        @Suite
        struct `Canonical Container` {
            @Test
            func `Shared spells the CoW column over the heap backing`() {
                var a = Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear>.Shared(
                    Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear(minimumCapacity: Tagged<Int, Cardinal>(Cardinal(UInt(4))))
                )
                a.modify { $0.append(1) }
                let b = a
                a.modify { $0.append(2) }
                #expect(a.count == 2)
                #expect(b.count == 1)
            }
        }
    }
#endif
