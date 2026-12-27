#if Sharing
    import Buffer
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Buffer_Sharing
    import Property
    import Storage
    import Tagged
    import Testing

    private typealias HeapStorage<E: ~Copyable> =
        Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>

    private typealias BoundedLinear<E: ~Copyable> = Buffer<HeapStorage<E>>.Linear.Bounded

    private typealias SharedBoundedLinear<E: ~Copyable> = Buffer<BoundedLinear<E>>.Shared

    enum `Shared+Linear.Bounded Tests` {}

    extension `Shared+Linear.Bounded Tests` {
        @Suite
        struct `Shared Linear Bounded Law Tests` {

            @Test
            func `the shared bounded-linear column obeys the seam ledger laws`() {
                let violations = Seam.Ledger.violations(
                    makeEmpty: {
                        SharedBoundedLinear<Int>(BoundedLinear<Int>(minimumCapacity: Tagged<Int, Cardinal>(4)))
                    },
                    element: { $0 }
                )
                #expect(violations.isEmpty, "\(violations)")
            }
        }
    }

    extension `Shared+Linear.Bounded Tests` {
        @Suite
        struct `Shared Linear Bounded CoW Tests` {

            @Test
            func `copies share the box; a gated write detaches with capacity preserved exactly`() {
                var s = SharedBoundedLinear<Int>(BoundedLinear<Int>(minimumCapacity: Tagged<Int, Cardinal>(4)))
                s.initialize(at: 0, to: 1)
                s.initialize(at: 1, to: 2)
                let capacityBefore = s.capacity
                let t = s
                let sharedBefore = (s._boxID == t._boxID)
                #expect(sharedBefore)
                s[0] = 100
                let diverged = (s._boxID != t._boxID)
                #expect(diverged)
                #expect(s.capacity == capacityBefore)
                let mine = s[0]
                let theirs = t[0]
                #expect(mine == 100)
                #expect(theirs == 1)
            }

            @Test
            func `a move-only bounded column drains through the box deinit`() {
                let tally = Tally()
                do {
                    var s = SharedBoundedLinear<BoundedItem>(
                        BoundedLinear<BoundedItem>(minimumCapacity: Tagged<BoundedItem, Cardinal>(2))
                    )
                    s.initialize(at: 0, to: BoundedItem(id: 7, tally: tally))
                    s.initialize(at: 1, to: BoundedItem(id: 8, tally: tally))
                    let n = s.count
                    #expect(n == Tagged<BoundedItem, Cardinal>(2))
                }
                let all = tally.sorted
                #expect(all == [7, 8])
            }
        }
    }

    private final class Tally {
        var destroyed: [Int] = []
        var sorted: [Int] { destroyed.sorted() }
    }

    private struct BoundedItem: ~Copyable {
        let id: Int
        let tally: Tally
        deinit { tally.destroyed.append(id) }
    }
#endif
