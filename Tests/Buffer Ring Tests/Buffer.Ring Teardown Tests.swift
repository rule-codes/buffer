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
    import Sequence
    import Storage
    import Store
    import Tagged
    import Testing

    private final class Tally: @unchecked Sendable {
        var destroyed: [Int] = []
    }

    private struct Tracked: ~Copyable {
        let id: Int
        let tally: Tally

        deinit { tally.destroyed.append(id) }
    }

    private typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Tracked>>.Ring
    private typealias BoundedRing = Ring.Bounded
    private typealias IntRing = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring
    private typealias IntBoundedRing = IntRing.Bounded

    private func wrap(_ ring: inout Ring, tally: Tally) -> [Int] {
        let capacity = Int(ring.capacity.underlying.rawValue)
        var next = 0
        while next < capacity {
            ring.push(Tracked(id: next, tally: tally), to: .back)
            next += 1
        }
        _ = ring.pop(from: .front)
        _ = ring.pop(from: .front)
        while !ring.isFull {
            ring.push(Tracked(id: next, tally: tally), to: .back)
            next += 1
        }
        return Array(2..<next)
    }

    private func wrap(_ ring: inout BoundedRing, tally: Tally) -> [Int] {
        let capacity = Int(ring.capacity.underlying.rawValue)
        var next = 0
        while next < capacity {
            _ = ring.push(Tracked(id: next, tally: tally), to: .back)
            next += 1
        }
        _ = ring.pop(from: .front)
        _ = ring.pop(from: .front)
        while !ring.isFull {
            _ = ring.push(Tracked(id: next, tally: tally), to: .back)
            next += 1
        }
        return Array(2..<next)
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct Teardown {

            @Test
            func `draining a wrapped ring destroys each element exactly once`() {
                let tally = Tally()
                var live: [Int] = []
                do {
                    var ring = Ring(minimumCapacity: 4)
                    live = wrap(&ring, tally: tally)
                    var drained: [Int] = []
                    ring.drain { element in drained.append(element.id) }
                    #expect(drained == live)
                }
                #expect(tally.destroyed.sorted() == Array(0..<(live.count + 2)))
            }

            @Test
            func `draining a wrapped bounded ring destroys each element exactly once`() {
                let tally = Tally()
                var live: [Int] = []
                do {
                    var ring = BoundedRing(minimumCapacity: 4)
                    live = wrap(&ring, tally: tally)
                    var drained: [Int] = []
                    ring.drain { element in drained.append(element.id) }
                    #expect(drained == live)
                }
                #expect(tally.destroyed.sorted() == Array(0..<(live.count + 2)))
            }

            @Test
            func `dropping a wrapped ring destroys each live element exactly once, as the ring keeps the ledger`() {
                let tally = Tally()
                var total = 0
                do {
                    var ring = Ring(minimumCapacity: 4)
                    total = wrap(&ring, tally: tally).count + 2
                    #expect(tally.destroyed.sorted() == [0, 1])
                }
                #expect(tally.destroyed.sorted() == Array(0..<total))
            }

            @Test
            func `dropping a wrapped bounded ring destroys each live element exactly once`() {
                let tally = Tally()
                var total = 0
                do {
                    var ring = BoundedRing(minimumCapacity: 4)
                    total = wrap(&ring, tally: tally).count + 2
                    #expect(tally.destroyed.sorted() == [0, 1])
                }
                #expect(tally.destroyed.sorted() == Array(0..<total))
            }

            @Test
            func `growing a wrapped ring destroys each element exactly once`() {
                let tally = Tally()
                var total = 0
                do {
                    var ring = Ring(minimumCapacity: 4)
                    var live = wrap(&ring, tally: tally)
                    total = live.count + 2
                    ring.push(Tracked(id: total, tally: tally), to: .back)
                    live.append(total)
                    total += 1
                    #expect(ring.count.underlying.rawValue == UInt(live.count))
                    var order: [Int] = []
                    ring.forEach { order.append($0.id) }
                    #expect(order == live)
                }
                #expect(tally.destroyed.sorted() == Array(0..<total))
            }

            @Test
            func `restore destroys the elements pushed since the checkpoint`() {
                let tally = Tally()
                do {
                    var ring = Ring(minimumCapacity: 8)
                    ring.push(Tracked(id: 0, tally: tally), to: .back)
                    ring.push(Tracked(id: 1, tally: tally), to: .back)
                    let checkpoint = ring.checkpoint
                    ring.push(Tracked(id: 2, tally: tally), to: .back)
                    ring.push(Tracked(id: 3, tally: tally), to: .back)
                    ring.restore(to: checkpoint)
                    #expect(tally.destroyed.sorted() == [2, 3])
                    #expect(ring.count.underlying.rawValue == 2)
                }
                #expect(tally.destroyed.sorted() == [0, 1, 2, 3])
            }

            @Test
            func `bounded restore destroys the elements pushed since the checkpoint`() {
                let tally = Tally()
                do {
                    var ring = BoundedRing(minimumCapacity: 8)
                    _ = ring.push(Tracked(id: 0, tally: tally), to: .back)
                    let checkpoint = ring.checkpoint
                    _ = ring.push(Tracked(id: 1, tally: tally), to: .back)
                    _ = ring.push(Tracked(id: 2, tally: tally), to: .back)
                    ring.restore(to: checkpoint)
                    #expect(tally.destroyed.sorted() == [1, 2])
                    #expect(ring.count.underlying.rawValue == 1)
                }
                #expect(tally.destroyed.sorted() == [0, 1, 2])
            }
        }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct Preconditions {

            @Test(.timeLimit(.minutes(1)))
            func `restore after the front was popped traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntRing(minimumCapacity: 8)
                    ring.push(1, to: .back)
                    ring.push(2, to: .back)
                    let checkpoint = ring.checkpoint
                    _ = ring.pop(from: .front)
                    ring.restore(to: checkpoint)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `restore after growth traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntRing(minimumCapacity: 1)
                    let checkpoint = ring.checkpoint
                    ring.reserve(minimum: 64)
                    ring.restore(to: checkpoint)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `pop front on an empty ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntRing(minimumCapacity: 4)
                    _ = ring.pop(from: .front)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `pop back on an empty bounded ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntBoundedRing(minimumCapacity: 4)
                    _ = ring.pop(from: .back)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `peek front on an empty ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    let ring = IntRing(minimumCapacity: 4)
                    _ = ring.peek(at: .front)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `peek back on an empty bounded ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    let ring = IntBoundedRing(minimumCapacity: 4)
                    _ = ring.peek(at: .back)
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `withFront on an empty ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    let ring = IntRing(minimumCapacity: 4)
                    _ = ring.peek(at: .front) { $0 }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `withBack on an empty bounded ring traps`() async {
                await #expect(processExitsWith: .failure) {
                    let ring = IntBoundedRing(minimumCapacity: 4)
                    _ = ring.peek(at: .back) { $0 }
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `subscript at count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntRing(minimumCapacity: 4)
                    ring.push(1, to: .back)
                    _ = ring[Index<Int>(_unchecked: Ordinal(1))]
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `bounded subscript at count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntBoundedRing(minimumCapacity: 4)
                    _ = ring.push(1, to: .back)
                    _ = ring[Index<Int>(_unchecked: Ordinal(1))]
                }
            }
        }
    }
#endif
