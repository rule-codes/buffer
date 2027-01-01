#if Sharing
    import Buffer
    import Buffer_Linear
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

    private final class Tally {
        var destroyed: [Int] = []
        var sorted: [Int] { destroyed.sorted() }
    }

    private struct Item: ~Copyable {
        let id: Int
        let tally: Tally
        deinit { tally.destroyed.append(id) }
    }

    private final class Payload {
        let id: Int
        let tally: Tally
        init(_ id: Int, _ tally: Tally) {
            self.id = id
            self.tally = tally
        }
        deinit { tally.destroyed.append(id) }
    }

    private typealias HeapColumn<E: ~Copyable> =
        Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>>.Linear

    private typealias SharedColumn<E: ~Copyable> = Buffer<HeapColumn<E>>.Shared

    private func makeShared<E>(capacity: UInt) -> SharedColumn<E> {
        SharedColumn<E>(HeapColumn<E>(minimumCapacity: .init(clamping: Tagged<E, Cardinal>(capacity))))
    }

    private func makeSharedMoveOnly(capacity: UInt) -> SharedColumn<Item> {
        SharedColumn<Item>(HeapColumn<Item>(minimumCapacity: .init(clamping: Tagged<Item, Cardinal>(capacity))))
    }

    @Suite
    struct `Shared Tests` {

        @Test
        func `copy shares the box; first mutation diverges (value semantics)`() {
            let tally = Tally()
            var a: SharedColumn<Payload> = makeShared(capacity: 4)
            a.append(Payload(1, tally))
            a.append(Payload(2, tally))
            let idBefore = a._boxID
            let b = a
            let sharedAfterCopy = (b._boxID == idBefore)
            #expect(sharedAfterCopy)
            a.append(Payload(3, tally))
            let diverged = (a._boxID != b._boxID)
            #expect(diverged)
            let aCount = a.count
            let bCount = b.count
            #expect(aCount == Tagged<Payload, Cardinal>(3))
            #expect(bCount == Tagged<Payload, Cardinal>(2))
            let b0 = b[.zero].id
            #expect(b0 == 1)
        }

        @Test
        func `unique mutation stays in place (no clone)`() {
            let tally = Tally()
            var a: SharedColumn<Payload> = makeShared(capacity: 4)
            a.append(Payload(1, tally))
            let id0 = a._boxID
            a.append(Payload(2, tally))
            let id1 = a._boxID
            #expect(id0 == id1)
        }

        @Test
        func `teardown drains each payload exactly once — shared, no mutation`() {
            let tally = Tally()
            do {
                var a: SharedColumn<Payload> = makeShared(capacity: 2)
                a.append(Payload(10, tally))
                a.append(Payload(11, tally))
                let b = a
                let bCount = b.count
                #expect(bCount == Tagged<Payload, Cardinal>(2))
            }
            let ds = tally.sorted
            #expect(ds == [10, 11])
        }

        @Test
        func `teardown after clone drains both boxes; each payload once`() {
            let tally = Tally()
            do {
                var a: SharedColumn<Payload> = makeShared(capacity: 4)
                a.append(Payload(20, tally))
                a.append(Payload(21, tally))
                var b = a
                b.append(Payload(22, tally))
                let diverged = (a._boxID != b._boxID)
                #expect(diverged)
            }
            let ds = tally.sorted
            #expect(ds == [20, 21, 22])
        }

        @Test
        func `move-only column is statically unique and drains through the box`() {
            let tally = Tally()
            do {
                var a: SharedColumn<Item> = makeSharedMoveOnly(capacity: 2)
                a.append(Item(id: 5, tally: tally))
                a.append(Item(id: 6, tally: tally))
                guard let taken = a.remove(from: .back) else {
                    Issue.record("The buffer gave no element")
                    return
                }
                let tid = taken.id
                #expect(tid == 6)
                _ = consume taken
                let mid = tally.sorted
                #expect(mid == [6])
            }
            let ds = tally.sorted
            #expect(ds == [5, 6])
        }

        @Test
        func `Equatable and Hashable carry through the direct Element parameter`() {
            var a: SharedColumn<Int> = makeShared(capacity: 4)
            a.append(1)
            a.append(2)
            var b: SharedColumn<Int> = makeShared(capacity: 8)
            b.append(1)
            b.append(2)
            #expect(a == b)
            b.append(3)
            #expect(a != b)
            var h1 = Hasher()
            var h2 = Hasher()
            a.hash(into: &h1)
            var a2 = a
            a2.unshare()
            a2.hash(into: &h2)
            #expect(h1.finalize() == h2.finalize())
        }

        @Test
        func `withSpan reads; withMutableSpan restores uniqueness before vending`() {
            var a: SharedColumn<Int> = makeShared(capacity: 4)
            a.append(1)
            a.append(2)
            a.append(3)
            let sum = a.withSpan { span in
                var acc = 0
                for i in span.indices { acc += span[i] }
                return acc
            }
            #expect(sum == 6)

            let b = a
            let bIDBefore = b._boxID
            a.withMutableSpan { span in
                span[0] = 100
            }
            let diverged = (a._boxID != bIDBefore)
            #expect(diverged)
            let aSees = a[.zero]
            let bSees = b[.zero]
            #expect(aSees == 100)
            #expect(bSees == 1)
        }

        @Test
        func `the seam's own mutators self-gate — writes through Store-Protocol diverge`() {
            var a: SharedColumn<Int> = makeShared(capacity: 2)
            a.append(1)
            a.append(2)
            let b = a
            let bIDBefore = b._boxID
            a[.zero] = 100
            let diverged = (a._boxID != bIDBefore)
            #expect(diverged)
            let aSees = a[.zero]
            let bSees = b[.zero]
            #expect(aSees == 100)
            #expect(bSees == 1)

            var c: SharedColumn<Int> = makeShared(capacity: 2)
            c.append(7)
            let d = c
            let moved = c.move(at: .zero)
            #expect(moved == 7)
            let dSees = d[.zero]
            #expect(dSees == 7)
        }

        @Test
        func `sendable composes through the chain`() {
            let a: SharedColumn<Int> = makeShared(capacity: 1)
            requireSendable(a)
            #expect(Bool(true))
        }
    }

    private func requireSendable<T: Sendable & ~Copyable>(_ value: borrowing T) {}
#endif
