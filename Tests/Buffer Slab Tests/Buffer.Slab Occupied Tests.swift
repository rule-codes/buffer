#if Slab
    import Buffer
    import Buffer_Slab
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    private typealias Slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Slab

    private func walk<B: Buffer<Int>.`Protocol` & ~Copyable>(_ buffer: borrowing B) -> [Index::Index<B.Element>] {
        (0..<4).map { buffer.occupied(from: Index::Index<B.Element>(_unchecked: .init(UInt($0)))) }
    }

    @Suite
    struct `Buffer.Slab Occupied Tests` {

        @Test
        func `the next occupied slot of a slab skips the vacant ones and ends at the capacity`() throws {
            var inline = Slab.Inline<4>()
            try inline.insert(1, at: 0)
            try inline.insert(2, at: 2)
            #expect(walk(inline) == [0, 2, 2, 4])

            var bounded = Slab.Bounded(minimumCapacity: .init(clamping: 4))
            try bounded.insert(1, at: 0)
            try bounded.insert(2, at: 2)
            #expect(walk(bounded) == [0, 2, 2, 4])
        }
    }
#endif
