#if Ring
    import Buffer_Ring
    import Buffer_Test_Support
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Property
    import Storage
    import Store
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    private typealias HeapStorage<E: ~Copyable> =
        Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<E>

    private typealias GrowableRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring
    private typealias BoundedRing<E: ~Copyable> = Buffer<HeapStorage<E>>.Ring.Bounded

    extension `Buffer.Ring Tests` {
        @Suite
        struct `Seam Law` {

            @Test
            func `the growable ring preserves FIFO order through its public seam`() {
                var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                ring.push(1, to: .back)
                ring.push(2, to: .back)
                ring.push(3, to: .back)
                #expect(ring.pop(from: .front) == 1)
                #expect(ring.pop(from: .front) == 2)
                #expect(ring.pop(from: .front) == 3)
                let isEmpty = ring.isEmpty
                #expect(isEmpty)
            }

            @Test
            func `the bounded ring rejects overflow through its public seam`() {
                var ring = BoundedRing<Int>(minimumCapacity: .init(clamping: 2))
                #expect(ring.push(1, to: .back) == nil)
                #expect(ring.push(2, to: .back) == nil)
                #expect(ring.push(3, to: .back) == 3)
                #expect(ring.pop(from: .front) == 1)
                #expect(ring.pop(from: .front) == 2)
            }
        }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct `Seam Discipline` {

            @Test
            func `FIFO order survives a physical wrap driven purely through seam ops`() {
                var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                ring.initialize(at: 0, to: 1)
                ring.initialize(at: 1, to: 2)
                ring.initialize(at: 2, to: 3)
                ring.initialize(at: 3, to: 4)
                let a = ring.move(at: 0)
                let b = ring.move(at: 0)
                #expect(a == 1)
                #expect(b == 2)
                ring.initialize(at: 2, to: 5)
                ring.initialize(at: 3, to: 6)
                var seen: [Int] = []
                while !ring.isEmpty {
                    seen.append(ring.move(at: 0))
                }
                #expect(seen == [3, 4, 5, 6])
            }

            @Test
            func `the logical subscript re-anchors after a front move`() {
                var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                ring.initialize(at: 0, to: 10)
                ring.initialize(at: 1, to: 20)
                ring.initialize(at: 2, to: 30)
                _ = ring.move(at: 0)
                let front = ring[0]
                #expect(front == 20)
                ring[1] = 33
                let e1 = ring[1]
                #expect(e1 == 33)
                let n = ring.count
                #expect(n == Tagged<Int, Cardinal>(2))
            }

            @Test
            func `back moves retreat the tail without touching the head`() {
                var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 3))
                ring.initialize(at: 0, to: 1)
                ring.initialize(at: 1, to: 2)
                ring.initialize(at: 2, to: 3)
                let back = ring.move(at: 2)
                #expect(back == 3)
                let front = ring[0]
                #expect(front == 1)
                let n = ring.count
                #expect(n == Tagged<Int, Cardinal>(2))
            }

            @Test
            func `the bounded ring rides the same seam discipline`() {
                var ring = BoundedRing<Int>(minimumCapacity: .init(clamping: 3))
                ring.initialize(at: 0, to: 7)
                ring.initialize(at: 1, to: 8)
                _ = ring.move(at: 0)
                ring.initialize(at: 1, to: 9)
                var seen: [Int] = []
                while !ring.isEmpty {
                    seen.append(ring.move(at: 0))
                }
                #expect(seen == [8, 9])
            }
        }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct `Seam Teardown` {

            @Test
            func `dropping a WRAPPED ring destroys exactly the live elements`() {
                let ledger = Ledger()
                do {
                    var ring = GrowableRing<SeamItem>(minimumCapacity: .init(clamping: 4))
                    ring.initialize(at: Index<SeamItem>(_unchecked: Ordinal(UInt(0))), to: SeamItem(1, ledger))
                    ring.initialize(at: Index<SeamItem>(_unchecked: Ordinal(UInt(1))), to: SeamItem(2, ledger))
                    ring.initialize(at: Index<SeamItem>(_unchecked: Ordinal(UInt(2))), to: SeamItem(3, ledger))
                    ring.initialize(at: Index<SeamItem>(_unchecked: Ordinal(UInt(3))), to: SeamItem(4, ledger))
                    _ = ring.move(at: Index<SeamItem>(_unchecked: Ordinal(UInt(0))))
                    _ = ring.move(at: Index<SeamItem>(_unchecked: Ordinal(UInt(0))))
                    ring.initialize(at: Index<SeamItem>(_unchecked: Ordinal(UInt(2))), to: SeamItem(5, ledger))
                    ring.initialize(at: Index<SeamItem>(_unchecked: Ordinal(UInt(3))), to: SeamItem(6, ledger))
                    let mid = ledger.destroyed.sorted()
                    #expect(mid == [1, 2])
                }
                let all = ledger.destroyed.sorted()
                #expect(all == [1, 2, 3, 4, 5, 6])
            }
        }
    }

    private final class Ledger {
        var destroyed: [Int] = []
    }

    private struct SeamItem: ~Copyable {
        let id: Int
        let ledger: Ledger
        init(_ id: Int, _ ledger: Ledger) {
            self.id = id
            self.ledger = ledger
        }
        deinit { ledger.destroyed.append(id) }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct `Seam Preconditions` {

            @Test(.hang)
            func `initialize at any slot but the one past the back traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                    ring.initialize(at: 0, to: 1)
                    ring.initialize(at: 2, to: 2)
                }
            }

            @Test(.hang)
            func `initialize on a full ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 1))
                    while !ring.isFull { ring.push(1, to: .back) }
                    ring.initialize(at: ring.count.map(Ordinal.init), to: 2)
                }
            }

            @Test(.hang)
            func `move on an empty ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                    _ = ring.move(at: 0)
                }
            }

            @Test(.hang)
            func `move between the front and the back traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                    for slot in 0..<3 { ring.push(slot, to: .back) }
                    _ = ring.move(at: 1)
                }
            }
        }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct Cloning {

            @Test
            func `cloning a WRAPPED ring preserves logical order and detaches storage`() {
                var ring = GrowableRing<Int>(minimumCapacity: .init(clamping: 4))
                ring.initialize(at: 0, to: 1)
                ring.initialize(at: 1, to: 2)
                ring.initialize(at: 2, to: 3)
                ring.initialize(at: 3, to: 4)
                _ = ring.move(at: 0)
                _ = ring.move(at: 0)
                ring.initialize(at: 2, to: 5)
                var copy = ring.clone()
                let copyCount = copy.count
                #expect(copyCount == Tagged<Int, Cardinal>(3))
                copy[0] = 300
                let mine = ring[0]
                let theirs = copy[0]
                #expect(mine == 3)
                #expect(theirs == 300)
                var seen: [Int] = []
                while !copy.isEmpty {
                    seen.append(copy.move(at: 0))
                }
                #expect(seen == [300, 4, 5])
            }

            @Test
            func `cloning a bounded ring preserves the fixed capacity`() {
                var ring = BoundedRing<Int>(minimumCapacity: .init(clamping: 3))
                ring.initialize(at: 0, to: 7)
                ring.initialize(at: 1, to: 8)
                let copy = ring.clone()
                let cap = copy.capacity
                let n = copy.count
                #expect(cap == ring.capacity)
                #expect(n == Tagged<Int, Cardinal>(2))
                let front = copy[0]
                #expect(front == 7)
            }
        }
    }
#endif
