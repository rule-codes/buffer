#if Slab
    import Buffer_Slab
    import Buffer_Test_Support
    import Index
    import Memory
    import Memory_Small
    import Storage
    import Testing

    private final class Ledger {
        var dropped: [Int] = []
    }

    private struct Tracked: ~Copyable {
        let id: Int
        let ledger: Ledger

        deinit { ledger.dropped.append(id) }
    }

    private typealias Slab = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Tracked>>.Slab

    @Suite
    struct `Buffer.Slab Teardown Tests` {

        @Test
        func `a slab drops each element it still holds once, and no removed one again`() throws {
            let ledger = Ledger()
            do {
                var slab = Slab(minimumCapacity: .init(clamping: 8))
                for id in 0..<5 { try slab.insert(Tracked(id: id, ledger: ledger), at: Index::Index<Bit::Bit>(Ordinal(UInt(id)))) }
                _ = slab.remove(at: 3)
                _ = try slab.update(at: 1, with: Tracked(id: 10, ledger: ledger))
                #expect(ledger.dropped == [3, 1])
            }
            #expect(ledger.dropped == [3, 1, 0, 10, 2, 4])
        }

        @Test
        func `removeAll drops each element at once and the slab can be filled again`() throws {
            let ledger = Ledger()
            do {
                var slab = Slab.Bounded(minimumCapacity: .init(clamping: 2))
                try slab.insert(Tracked(id: 0, ledger: ledger), at: 0)
                try slab.insert(Tracked(id: 1, ledger: ledger), at: 1)
                slab.removeAll()
                #expect(ledger.dropped == [0, 1])
                try slab.insert(Tracked(id: 2, ledger: ledger), at: 0)
            }
            #expect(ledger.dropped == [0, 1, 2])
        }

        @Test
        func `an element that cannot be inserted is dropped`() throws {
            let ledger = Ledger()
            var slab = Slab(minimumCapacity: .init(clamping: 1))
            #expect(throws: Slab.Error.bounds) { try slab.insert(Tracked(id: 7, ledger: ledger), at: 1) }
            #expect(ledger.dropped == [7])
        }

        @Test
        func `a small slab keeps every element through its spill and its growth and drops each once`() throws {
            let ledger = Ledger()
            do {
                var slab = Slab.Small<2>()
                for id in [0, 1, 2, 20] {
                    try slab.insert(Tracked(id: id, ledger: ledger), at: Index::Index<Bit::Bit>(Ordinal(UInt(id))))
                }
                #expect(ledger.dropped.isEmpty)
            }
            #expect(ledger.dropped == [0, 1, 2, 20])
        }

        @Test
        func `a small slab drops its elements when it is emptied, inline and on the heap`() throws {
            let ledger = Ledger()
            var slab = Slab.Small<2>()
            try slab.insert(Tracked(id: 0, ledger: ledger), at: 0)
            slab.removeAll()
            try slab.insert(Tracked(id: 5, ledger: ledger), at: 5)
            slab.removeAll()
            #expect(ledger.dropped == [0, 5])
        }
    }
#endif
