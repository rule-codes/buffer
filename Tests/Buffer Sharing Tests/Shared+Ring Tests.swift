#if Sharing
    import Buffer
    import Buffer_Ring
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

    private typealias GrowableRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring
    private typealias BoundedRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring.Bounded

    private typealias SharedRing<E: ~Copyable> = Buffer<GrowableRing<E>>.Shared
    private typealias SharedBoundedRing<E: ~Copyable> = Buffer<BoundedRing<E>>.Shared

    enum `Shared+Ring Tests` {}

    extension `Shared+Ring Tests` {
        @Suite
        struct `Shared Ring Law Tests` {

            @Test
            func `the shared growable-ring column obeys the seam ledger laws`() {
                let violations = Seam.Ledger.violations(
                    makeEmpty: { SharedRing<Int>(GrowableRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(4))) },
                    element: { $0 }
                )
                #expect(violations.isEmpty, "\(violations)")
            }

            @Test
            func `the shared bounded-ring column obeys the seam ledger laws`() {
                let violations = Seam.Ledger.violations(
                    makeEmpty: {
                        SharedBoundedRing<Int>(BoundedRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(4)))
                    },
                    element: { $0 }
                )
                #expect(violations.isEmpty, "\(violations)")
            }
        }
    }

    extension `Shared+Ring Tests` {
        @Suite
        struct `Shared Ring CoW Tests` {

            @Test
            func `copies share the box until a gated seam write diverges them`() {
                var s = SharedRing<Int>(GrowableRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(4)))
                s.initialize(at: 0, to: 1)
                s.initialize(at: 1, to: 2)
                let t = s
                let sharedBefore = (s._boxID == t._boxID)
                #expect(sharedBefore)
                s[0] = 100
                let diverged = (s._boxID != t._boxID)
                #expect(diverged)
                let mine = s[0]
                let theirs = t[0]
                #expect(mine == 100)
                #expect(theirs == 1)
            }

            @Test
            func `a front move through the seam detaches from the sibling`() {
                var s = SharedRing<Int>(GrowableRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(4)))
                s.initialize(at: 0, to: 7)
                s.initialize(at: 1, to: 8)
                let t = s
                let popped = s.move(at: 0)
                #expect(popped == 7)
                let mine = s.count
                let theirs = t.count
                #expect(mine == Tagged<Int, Cardinal>(1))
                #expect(theirs == Tagged<Int, Cardinal>(2))
                let myFront = s[0]
                let theirFront = t[0]
                #expect(myFront == 8)
                #expect(theirFront == 7)
            }
        }
    }

    extension `Shared+Ring Tests` {
        @Suite
        struct `Shared Ring Scoped Access Tests` {

            @Test
            func `withUnique detaches first and reaches ops the seam cannot spell`() {
                var s = SharedRing<Int>(GrowableRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(4)))
                s.initialize(at: 0, to: 2)
                let t = s
                s.modify { ring in
                    ring.push(1, to: .front)
                }
                let myFront = s[0]
                let myCount = s.count
                #expect(myFront == 1)
                #expect(myCount == Tagged<Int, Cardinal>(2))
                let theirCount = t.count
                #expect(theirCount == Tagged<Int, Cardinal>(1))
                let theirFront = t[0]
                #expect(theirFront == 2)
            }

            @Test
            func `withUnique(consuming:) threads a move-only payload into the column`() {
                let tally = Tally()
                do {
                    var s = SharedRing<ScopedItem>(
                        GrowableRing<ScopedItem>(minimumCapacity: Tagged<ScopedItem, Cardinal>(2))
                    )
                    s.modify(consuming: ScopedItem(id: 1, tally: tally)) { ring, item in
                        ring.push(item, to: .back)
                    }
                    let n = s.count
                    #expect(n == Tagged<ScopedItem, Cardinal>(1))
                    let lived = tally.sorted
                    #expect(lived.isEmpty)
                }
                let all = tally.sorted
                #expect(all == [1])
            }

            @Test
            func `withColumn reads without detaching`() {
                var s = SharedRing<Int>(GrowableRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(2)))
                s.initialize(at: 0, to: 42)
                let t = s
                let read = s.read { ring in ring[0] }
                #expect(read == 42)
                let stillShared = (s._boxID == t._boxID)
                #expect(stillShared)
                _ = t
            }

            @Test
            func `the bounded column rejects on full through the box`() {
                var s = SharedBoundedRing<Int>(BoundedRing<Int>(minimumCapacity: Tagged<Int, Cardinal>(2)))
                s.initialize(at: 0, to: 1)
                s.initialize(at: 1, to: 2)
                let rejected = s.modify { ring in
                    ring.push(3, to: .back)
                }
                #expect(rejected == 3)
                let n = s.count
                #expect(n == Tagged<Int, Cardinal>(2))
            }
        }
    }

    private final class Tally {
        var destroyed: [Int] = []
        var sorted: [Int] { destroyed.sorted() }
    }

    private struct ScopedItem: ~Copyable {
        let id: Int
        let tally: Tally
        deinit { tally.destroyed.append(id) }
    }

    extension `Shared+Ring Tests` {
        @Suite
        struct `Shared Ring Teardown Tests` {

            @Test
            func `the box drain destroys live move-only elements exactly once`() {
                let tally = Tally()
                do {
                    var s = SharedRing<DrainItem>(
                        GrowableRing<DrainItem>(minimumCapacity: Tagged<DrainItem, Cardinal>(4))
                    )
                    s.initialize(at: 0, to: DrainItem(id: 1, tally: tally))
                    s.initialize(at: 1, to: DrainItem(id: 2, tally: tally))
                    let taken = s.move(at: 0)
                    let tid = taken.id
                    #expect(tid == 1)
                    _ = consume taken
                    let mid = tally.sorted
                    #expect(mid == [1])
                }
                let all = tally.sorted
                #expect(all == [1, 2])
            }

            @Test
            func `the bounded box drain tears down its live elements`() {
                let tally = Tally()
                do {
                    var s = SharedBoundedRing<DrainItem>(
                        BoundedRing<DrainItem>(minimumCapacity: Tagged<DrainItem, Cardinal>(2))
                    )
                    s.initialize(at: 0, to: DrainItem(id: 5, tally: tally))
                }
                let all = tally.sorted
                #expect(all == [5])
            }
        }
    }

    private struct DrainItem: ~Copyable {
        let id: Int
        let tally: Tally
        deinit { tally.destroyed.append(id) }
    }
#endif
