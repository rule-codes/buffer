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
    import Standard_Library_Extensions_Test_Support
    import Testing

    private final class Tally {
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
                    var ring = Ring(minimumCapacity: .init(clamping: 4))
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
                    var ring = BoundedRing(minimumCapacity: .init(clamping: 4))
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
                    var ring = Ring(minimumCapacity: .init(clamping: 4))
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
                    var ring = BoundedRing(minimumCapacity: .init(clamping: 4))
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
                    var ring = Ring(minimumCapacity: .init(clamping: 4))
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
            func `restore destroys the elements pushed since the checkpoint`() throws {
                let tally = Tally()
                do {
                    var ring = Ring(minimumCapacity: .init(clamping: 8))
                    ring.push(Tracked(id: 0, tally: tally), to: .back)
                    ring.push(Tracked(id: 1, tally: tally), to: .back)
                    let checkpoint = ring.checkpoint
                    ring.push(Tracked(id: 2, tally: tally), to: .back)
                    ring.push(Tracked(id: 3, tally: tally), to: .back)
                    #expect(ring.restore(to: checkpoint) == true)
                    #expect(tally.destroyed.sorted() == [2, 3])
                    #expect(ring.count.underlying.rawValue == 2)
                }
                #expect(tally.destroyed.sorted() == [0, 1, 2, 3])
            }

            @Test
            func `bounded restore destroys the elements pushed since the checkpoint`() throws {
                let tally = Tally()
                do {
                    var ring = BoundedRing(minimumCapacity: .init(clamping: 8))
                    _ = ring.push(Tracked(id: 0, tally: tally), to: .back)
                    let checkpoint = ring.checkpoint
                    _ = ring.push(Tracked(id: 1, tally: tally), to: .back)
                    _ = ring.push(Tracked(id: 2, tally: tally), to: .back)
                    #expect(ring.restore(to: checkpoint) == true)
                    #expect(tally.destroyed.sorted() == [1, 2])
                    #expect(ring.count.underlying.rawValue == 1)
                }
                #expect(tally.destroyed.sorted() == [0, 1, 2])
            }
        }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct Refusals {

            @Test
            func `restore after the front was popped is refused and changes nothing`() {
                var ring = IntRing(minimumCapacity: .init(clamping: 8))
                ring.push(1, to: .back)
                ring.push(2, to: .back)
                let checkpoint = ring.checkpoint
                #expect(ring.pop(from: .front) == 1)
                #expect(ring.restore(to: checkpoint) == false)
                #expect(ring.count == 1)
                #expect(ring.front == 2)
            }

            @Test
            func `restore to a checkpoint just taken changes nothing`() throws {
                var ring = IntRing(minimumCapacity: .init(clamping: 4))
                ring.push(1, to: .back)
                #expect(ring.restore(to: ring.checkpoint) == true)
                #expect(ring.count == 1)
                #expect(ring.front == 1)
            }

            @Test
            func `restore after growth is refused`() {
                var ring = IntRing(minimumCapacity: .init(clamping: 1))
                let checkpoint = ring.checkpoint
                ring.reserve(minimum: .init(clamping: 64))
                #expect(ring.restore(to: checkpoint) == false)
            }

            @Test
            func `restore to a checkpoint of more elements is refused and changes nothing`() {
                var ring = IntRing(minimumCapacity: .init(clamping: 4))
                ring.push(1, to: .back)
                ring.push(2, to: .back)
                let checkpoint = ring.checkpoint
                _ = ring.pop(from: .back)
                #expect(ring.restore(to: checkpoint) == false)
                #expect(ring.count == 1)
            }

            @Test
            func `an empty ring has no element at either end`() {
                var ring = IntRing(minimumCapacity: .init(clamping: 4))
                for position in [Buffer<Never>.Position.front, .back] {
                    #expect(ring.pop(from: position) == nil)
                    #expect(ring.peek(at: position) == nil)
                    #expect(ring.peek(at: position) { $0 + 1 } == nil)
                }
                #expect(ring.front == nil)
                #expect(ring.back == nil)
                #expect(ring.isEmpty == true)
            }

            @Test
            func `an empty bounded ring has no element at either end`() {
                var ring = IntBoundedRing(minimumCapacity: .init(clamping: 4))
                for position in [Buffer<Never>.Position.front, .back] {
                    #expect(ring.pop(from: position) == nil)
                    #expect(ring.peek(at: position) == nil)
                    #expect(ring.peek(at: position) { $0 + 1 } == nil)
                }
                #expect(ring.front == nil)
                #expect(ring.back == nil)
                #expect(ring.isEmpty == true)
            }

            @Test
            func `a capacity below the count becomes the count`() {
                var ring = IntRing(minimumCapacity: .init(clamping: 4))
                var bounded = IntBoundedRing(minimumCapacity: .init(clamping: 4))
                for value in 0..<3 {
                    ring.push(value, to: .back)
                    bounded.push(value, to: .back)
                }
                #expect(ring.clone(capacity: .init(clamping: 2)).capacity == 3)
                #expect(bounded.clone(capacity: .init(clamping: 2)).capacity == 3)
                ring.reallocate(capacity: .init(clamping: 2))
                bounded.reallocate(capacity: .init(clamping: 2))
                #expect(ring.capacity == 3)
                #expect(bounded.capacity == 3)
                #expect(ring.count == 3)
                #expect(ring.back == 2)
                #expect(bounded.count == 3)
                #expect(bounded.back == 2)
            }
        }
    }

    extension `Buffer.Ring Tests` {
        @Suite
        struct Preconditions {

            @Test
            func `removeAll destroys every element at once and leaves the ring usable`() {
                let tally = Tally()
                var ring = Ring(minimumCapacity: .init(clamping: 4))
                let live = wrap(&ring, tally: tally)
                ring.removeAll()
                #expect(tally.destroyed == [0, 1] + live)
                ring.push(Tracked(id: 9, tally: tally), to: .back)
                #expect(ring.count == 1)
            }

            @Test(.hang)
            func `subscript at count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntRing(minimumCapacity: .init(clamping: 4))
                    ring.push(1, to: .back)
                    _ = ring[Index<Int>(_unchecked: Ordinal(1))]
                }
            }

            @Test(.hang)
            func `writing through the subscript at count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntRing(minimumCapacity: .init(clamping: 4))
                    ring.push(1, to: .back)
                    ring[Index<Int>(_unchecked: Ordinal(1))] = 2
                }
            }

            @Test(.hang)
            func `bounded subscript at count traps`() async {
                await #expect(processExitsWith: .failure) {
                    var ring = IntBoundedRing(minimumCapacity: .init(clamping: 4))
                    _ = ring.push(1, to: .back)
                    _ = ring[Index<Int>(_unchecked: Ordinal(1))]
                }
            }
        }
    }
#endif
