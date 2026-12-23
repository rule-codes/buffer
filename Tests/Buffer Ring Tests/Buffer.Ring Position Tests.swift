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
    import Testing

    private struct Counting: ~Copyable, Store.`Protocol` {
        typealias Element = Int

        var slots: [Int?]
        var initialized = 0

        init(capacity: Int) { slots = Array(repeating: nil, count: capacity) }

        var capacity: Index<Int>.Count { Index<Int>.Count(_unchecked: Cardinal(UInt(slots.count))) }

        subscript(slot: Index<Int>) -> Int {
            get { slots[number(slot)]! }
            set { slots[number(slot)] = newValue }
        }

        mutating func initialize(at slot: Index<Int>, to element: consuming Int) {
            precondition(slots[number(slot)] == nil, "the slot already holds an element")
            slots[number(slot)] = element
            initialized += 1
        }

        mutating func move(at slot: Index<Int>) -> Int {
            let element = slots[number(slot)]!
            slots[number(slot)] = nil
            return element
        }

        mutating func deinitialize(range: Swift.Range<Index<Int>>) {
            for slot in number(range.lowerBound)..<number(range.upperBound) {
                precondition(slots[slot] != nil, "the slot holds no element")
                slots[slot] = nil
            }
        }
    }

    private typealias Counted = Buffer<Counting>.Ring
    private typealias Tracked = Model.Element.Tracked
    private typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Tracked>>.Ring
    private typealias BoundedRing = Ring.Bounded
    private typealias IntRing = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring

    private func number<Element: ~Copyable & ~Escapable>(_ index: Index<Element>) -> Int {
        Int(index.ordinal.rawValue)
    }

    private func index<Element: ~Copyable & ~Escapable>(_ number: Int, of _: Element.Type = Element.self) -> Index<Element> {
        Index<Element>(_unchecked: Ordinal(UInt(number)))
    }

    private func filled(capacity: Int, head: Int, count: Int) -> (header: Counted.Header, slots: [Int?]) {
        var storage = Counting(capacity: capacity)
        var header = Counted.Header(capacity: storage.capacity)
        header.head = index(head)
        for value in 0..<count { Counted.push(value, to: .back, header: &header, storage: &storage) }
        return (header, storage.slots)
    }

    private func elements(_ header: Counted.Header, _ storage: borrowing Counting) -> [Int] {
        (0..<Int(header.count.underlying.rawValue)).map {
            storage[Counted.slot(forLogical: index($0), header: header)]
        }
    }

    private func eachRing(_ body: (_ header: Counted.Header, _ slots: [Int?], _ count: Int) -> Void) {
        for capacity in 1...7 {
            for head in 0..<capacity {
                for count in 0...capacity {
                    let ring = filled(capacity: capacity, head: head, count: count)
                    body(ring.header, ring.slots, count)
                }
            }
        }
    }

    @Suite
    struct `Buffer.Ring Position Tests` {

        @Test
        func `insert at every position of every ring moves only the shorter side`() {
            eachRing { start, slots, count in
                guard !start.isFull else { return }
                for position in 0...count {
                    var header = start
                    var storage = Counting(capacity: slots.count)
                    storage.slots = slots
                    var model = Array(0..<count)
                    model.insert(99, at: position)
                    Counted.insert(99, at: index(position), header: &header, storage: &storage)
                    #expect(elements(header, storage) == model)
                    let live = storage.slots.count { $0 != nil }
                    #expect(live == count + 1)
                    let moved = storage.initialized - 1
                    #expect(moved == min(position, count - position))
                    #expect(moved <= count / 2)
                }
            }
        }

        @Test
        func `remove at every position of every ring moves only the shorter side`() {
            eachRing { start, slots, count in
                for position in 0..<count {
                    var header = start
                    var storage = Counting(capacity: slots.count)
                    storage.slots = slots
                    var model = Array(0..<count)
                    let expected = model.remove(at: position)
                    let removed = Counted.remove(at: index(position), header: &header, storage: &storage)
                    #expect(removed == expected)
                    #expect(elements(header, storage) == model)
                    let live = storage.slots.count { $0 != nil }
                    #expect(live == count - 1)
                    let moved = storage.initialized
                    #expect(moved == min(position, count - position - 1))
                    #expect(moved <= count / 2)
                }
            }
        }

        @Test
        func `remove of every range of every ring moves only the shorter side`() {
            eachRing { start, slots, count in
                for lower in 0...count {
                    for upper in lower...count {
                        var header = start
                        var storage = Counting(capacity: slots.count)
                        storage.slots = slots
                        var model = Array(0..<count)
                        model.removeSubrange(lower..<upper)
                        Counted.remove(range: index(lower)..<index(upper), header: &header, storage: &storage)
                        #expect(elements(header, storage) == model)
                        let live = storage.slots.count { $0 != nil }
                        #expect(live == model.count)
                        let moved = storage.initialized
                        #expect(moved == (lower == upper ? 0 : min(lower, count - upper)))
                        #expect(moved <= count / 2)
                    }
                }
            }
        }

        @Test(arguments: Model.seeds(default: [0x1, 0xD0_0D, 0xBEE_F00D, 0x5EED_5EED]))
        func `a growing ring of move-only elements follows an array`(seed: UInt64) {
            let census = Model.Census()
            do {
                var random = Model.Random(seed: seed)
                var ring = Ring(minimumCapacity: .zero)
                var model: [Int] = []
                for step in 0..<Int(bitPattern: Model.operations(default: 2_000)) {
                    let count = model.count
                    let draw = Int(random.below(100).rawValue)
                    if draw < 55 || count == 0 {
                        let position = Int(random.below(Cardinal(UInt(count + 1))).rawValue)
                        ring.insert(Tracked(id: Ordinal(UInt(step)), census: census), at: index(position))
                        model.insert(step, at: position)
                    } else if draw < 90 {
                        let position = Int(random.below(Cardinal(UInt(count))).rawValue)
                        let removed = ring.remove(at: index(position)).id
                        #expect(Int(removed.rawValue) == model.remove(at: position))
                    } else {
                        let lower = Int(random.below(Cardinal(UInt(count + 1))).rawValue)
                        let width = Int(random.below(Cardinal(UInt(min(8, count - lower) + 1))).rawValue)
                        ring.remove(range: index(lower)..<index(lower + width))
                        model.removeSubrange(lower..<(lower + width))
                    }
                    var seen: [Int] = []
                    ring.forEach { seen.append(Int($0.id.rawValue)) }
                    #expect(seen == model)
                    #expect(census.born.count - census.died.count == model.count)
                }
            }
            #expect(census.isExact)
        }

        @Test(arguments: Model.seeds(default: [0x2, 0xCAFE, 0xF1_7ED]))
        func `a bounded ring of move-only elements follows an array and gives back what does not fit`(seed: UInt64) {
            let census = Model.Census()
            do {
                var random = Model.Random(seed: seed)
                var ring = BoundedRing(minimumCapacity: 9)
                let capacity = Int(ring.capacity.underlying.rawValue)
                var model: [Int] = []
                for step in 0..<Int(bitPattern: Model.operations(default: 2_000)) {
                    let count = model.count
                    let draw = Int(random.below(100).rawValue)
                    if draw < 60 || count == 0 {
                        let position = Int(random.below(Cardinal(UInt(count + 1))).rawValue)
                        let refused = ring.insert(
                            Tracked(id: Ordinal(UInt(step)), census: census),
                            at: index(position)
                        )
                        let isRefused = refused != nil
                        #expect(isRefused == (count == capacity))
                        if count < capacity { model.insert(step, at: position) }
                    } else if draw < 95 {
                        let position = Int(random.below(Cardinal(UInt(count))).rawValue)
                        let removed = ring.remove(at: index(position)).id
                        #expect(Int(removed.rawValue) == model.remove(at: position))
                    } else {
                        let lower = Int(random.below(Cardinal(UInt(count + 1))).rawValue)
                        let upper = lower + Int(random.below(Cardinal(UInt(count - lower + 1))).rawValue)
                        ring.remove(range: index(lower)..<index(upper))
                        model.removeSubrange(lower..<upper)
                    }
                    var seen: [Int] = []
                    ring.forEach { seen.append(Int($0.id.rawValue)) }
                    #expect(seen == model)
                }
            }
            #expect(census.isExact)
        }

        @Test
        func `an empty range of a ring without storage removes nothing`() {
            var ring = IntRing()
            ring.remove(range: index(0)..<index(0))
            let isEmpty = ring.isEmpty
            #expect(isEmpty)
        }

        @Test
        func `insert past the count traps`() async {
            await #expect(processExitsWith: .failure) {
                var ring = IntRing(minimumCapacity: 4)
                ring.insert(1, at: Index<Int>(_unchecked: Ordinal(1)))
            }
        }

        @Test
        func `remove at the count traps`() async {
            await #expect(processExitsWith: .failure) {
                var ring = IntRing(minimumCapacity: 4)
                ring.push(1, to: .back)
                _ = ring.remove(at: Index<Int>(_unchecked: Ordinal(1)))
            }
        }

        @Test
        func `remove of a range past the count traps`() async {
            await #expect(processExitsWith: .failure) {
                var ring = IntRing(minimumCapacity: 4)
                ring.push(1, to: .back)
                ring.remove(range: Index<Int>(_unchecked: Ordinal(0))..<Index<Int>(_unchecked: Ordinal(2)))
            }
        }
    }
#endif
