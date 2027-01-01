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
    import Span
    import Storage
    import Store
    import Tagged
    import Testing

    @Suite
    struct `Buffer.Ring Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Buffer.Ring Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Ring Tests`.Unit {

        @Test
        func `FIFO ordering`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            buffer.push(10, to: .back)
            buffer.push(20, to: .back)
            buffer.push(30, to: .back)

            #expect(buffer.count.underlying.rawValue == 3)

            #expect(buffer.pop(from: .front) == 10)
            #expect(buffer.pop(from: .front) == 20)
            #expect(buffer.pop(from: .front) == 30)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `wrap-around behavior`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )

            let cap = buffer.capacity.underlying.rawValue
            var i: UInt = 0
            while i < cap {
                buffer.push(Int(i), to: .back)
                i += 1
            }
            let bufferIsFull = buffer.isFull
            #expect(bufferIsFull)

            _ = buffer.pop(from: .front)
            _ = buffer.pop(from: .front)
            buffer.push(100, to: .back)
            buffer.push(200, to: .back)

            #expect(buffer.pop(from: .front) == 2)
            #expect(buffer.pop(from: .front) == 3)
        }

        @Test
        func `growth doubles capacity`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 2)
            )
            let originalCap = buffer.capacity

            var i = 0
            let needed = Int(originalCap.underlying.rawValue) + 1
            while i < needed {
                buffer.push(i * 10, to: .back)
                i += 1
            }

            #expect(buffer.capacity.underlying.rawValue > originalCap.underlying.rawValue)

            i = 0
            while i < needed {
                #expect(buffer.pop(from: .front) == i * 10)
                i += 1
            }
        }

        @Test
        func `slotCapacity invariant — capacity from storage, not request`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 3)
            )

            #expect(buffer.capacity.underlying.rawValue >= 3)
        }

        @Test
        func `drain removes all elements in FIFO order`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            var drained: [Int] = []
            buffer.drain { drained.append($0) }
            #expect(drained == [10, 20, 30])
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `removeAll clears buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([1, 2, 3])
            buffer.removeAll()
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            #expect(buffer.count.underlying.rawValue == 0)
        }

        @Test
        func `reserveCapacity grows if needed`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 2)
            )
            buffer.reserve(minimum: .init(clamping: 100))
            #expect(buffer.capacity.underlying.rawValue >= 100)
        }

        @Test
        func `peek at the front and the back (Copyable)`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])

            let bufferPeekFront = buffer.peek(at: .front)
            #expect(bufferPeekFront == 10)
            let bufferPeekBack = buffer.peek(at: .back)
            #expect(bufferPeekBack == 30)
        }

        @Test
        func `pushFront and popBack (deque behavior)`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            buffer.push(10, to: .front)
            buffer.push(20, to: .front)

            #expect(buffer.pop(from: .back) == 10)
            #expect(buffer.pop(from: .back) == 20)
        }

        @Test
        func `Iterator iteration (Copyable)`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])

            var collected: [Int] = []
            buffer.forEach { collected.append($0) }
            #expect(collected == [10, 20, 30])
        }

        @Test
        func `single element`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 1)
            )
            buffer.push(42, to: .back)
            #expect(buffer.count.underlying.rawValue == 1)
            #expect(buffer.pop(from: .front) == 42)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `withFront borrows first element`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            let value = buffer.peek(at: .front) { $0 }
            #expect(value == 10)
            #expect(buffer.count.underlying.rawValue == 3)
        }

        @Test
        func `withBack borrows last element`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            let value = buffer.peek(at: .back) { $0 }
            #expect(value == 30)
            #expect(buffer.count.underlying.rawValue == 3)
        }

        @Test
        func `forEach visits all elements in FIFO order`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            var visited: [Int] = []
            buffer.forEach { visited.append($0) }
            #expect(visited == [10, 20, 30])
        }

        @Test
        func `checkpoint saves current position`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            let cp = buffer.checkpoint
            #expect(cp.count.underlying.rawValue == 3)
        }

        @Test
        func `compact reclaims unused capacity`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 100)
            )
            buffer.push(1, to: .back)
            buffer.push(2, to: .back)
            buffer.compact()
            #expect(buffer.capacity.underlying.rawValue <= 4)
            #expect(buffer.pop(from: .front) == 1)
            #expect(buffer.pop(from: .front) == 2)
        }

        @Test
        func `array initialization records the logical count`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            #expect(buffer.count.underlying.rawValue == 3)
        }
    }

    extension `Buffer.Ring Tests`.`Edge Case` {

        @Test
        func `empty buffer operations`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            #expect(buffer.count.underlying.rawValue == 0)
            let bufferIsFull = buffer.isFull
            #expect(!bufferIsFull)
        }

        @Test
        func `push to the back on empty, then pop from the front`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            buffer.push(42, to: .back)
            #expect(buffer.pop(from: .front) == 42)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `checkpoint on empty buffer`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            let cp = buffer.checkpoint
            #expect(cp.count.underlying.rawValue == 0)
        }

        @Test
        func `reserveCapacity with zero is no-op`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            let originalCap = buffer.capacity
            buffer.reserve(minimum: .init(clamping: .zero))
            #expect(buffer.capacity == originalCap)
        }

        @Test
        func `compact on already-compact buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                1, 2, 3, 4,
            ])
            buffer.compact()

            #expect(buffer.count.underlying.rawValue == 4)
            #expect(buffer.pop(from: .front) == 1)
        }
    }

    extension `Buffer.Ring Tests`.Integration {

        @Test
        func `interleaved push/pop maintains order`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 4)
            )
            buffer.push(1, to: .back)
            buffer.push(2, to: .back)
            #expect(buffer.pop(from: .front) == 1)
            buffer.push(3, to: .back)
            #expect(buffer.pop(from: .front) == 2)
            #expect(buffer.pop(from: .front) == 3)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `checkpoint restore skips intermediate elements`() throws {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 8)
            )
            buffer.push(10, to: .back)
            buffer.push(20, to: .back)
            let cp = buffer.checkpoint
            buffer.push(30, to: .back)
            buffer.push(40, to: .back)

            #expect(buffer.restore(to: cp) == true)
            #expect(buffer.count.underlying.rawValue == 2)
            #expect(buffer.pop(from: .front) == 10)
            #expect(buffer.pop(from: .front) == 20)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `drain then reuse buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            buffer.drain { _ in }
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)

            buffer.push(40, to: .back)
            buffer.push(50, to: .back)
            #expect(buffer.pop(from: .front) == 40)
            #expect(buffer.pop(from: .front) == 50)
        }

        @Test
        func `multipass re-iterate`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([1, 2, 3])

            var first: [Int] = []
            buffer.forEach { first.append($0) }

            var collected: [Int] = []
            buffer.forEach { collected.append($0) }
            #expect(first == [1, 2, 3])
            #expect(collected == [1, 2, 3])
        }

        @Test
        func `consuming scalar over wrapped ring is FIFO`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 8)
            )
            for i in 0..<8 { buffer.push(i, to: .back) }
            for _ in 0..<5 { _ = buffer.pop(from: .front) }
            for i in 100..<104 { buffer.push(i, to: .back) }

            var collected: [Int] = []
            buffer.drain { collected.append($0) }
            #expect(collected == [5, 6, 7, 100, 101, 102, 103])
        }

        @Test
        func `consuming scalar with head offset, no wrap, is FIFO`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: .init(clamping: 8)
            )
            for i in 0..<4 { buffer.push(i, to: .back) }
            for _ in 0..<2 { _ = buffer.pop(from: .front) }

            var collected: [Int] = []
            buffer.drain { collected.append($0) }
            #expect(collected == [2, 3])
        }
    }

    private typealias Ring = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring
    private typealias Bounded = Ring.Bounded

    private final class Living { var count = 0 }

    private final class Tracked {
        let value: Int
        let living: Living

        init(_ value: Int, _ living: Living) {
            self.value = value
            self.living = living
            living.count += 1
        }

        deinit { living.count -= 1 }
    }

    private typealias TrackedRing = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Tracked>>.Ring

    private struct Stop: Swift.Error {}

    private func total(_ number: Int) -> Tagged<Int, Cardinal> {
        Tagged<Int, Cardinal>(_unchecked: Cardinal(UInt(number)))
    }

    private func position(_ number: Int) -> Index<Int> {
        Index<Int>(_unchecked: Ordinal(UInt(number)))
    }

    private func number(_ count: Tagged<Int, Cardinal>) -> Int {
        Int(bitPattern: count)
    }

    private func ring(capacity: Int, head: Int, count: Int) -> Bounded {
        var ring = Bounded(minimumCapacity: .init(clamping: total(capacity)))
        for _ in 0..<head {
            _ = ring.push(0, to: .back)
            _ = ring.pop(from: .front)
        }
        for value in 0..<count {
            _ = ring.push(value, to: .back)
        }
        return ring
    }

    private func contents(_ ring: borrowing Bounded) -> [Int] {
        (0..<number(ring.count)).map { ring[position($0)] }
    }

    private func segmented(_ ring: borrowing Bounded) -> [Int] {
        var result: [Int] = []
        while true {
            let span = ring.span(from: position(result.count))
            if span.isEmpty { return result }
            for offset in span.indices {
                result.append(span[offset])
            }
        }
    }

    private func grown(capacity: Int, head: Int, count: Int) -> Ring {
        var ring = Ring(minimumCapacity: .init(clamping: total(capacity)))
        for _ in 0..<head {
            ring.push(0, to: .back)
            _ = ring.pop(from: .front)
        }
        for value in 0..<count {
            ring.push(value, to: .back)
        }
        return ring
    }

    private func elements(_ ring: borrowing Ring) -> [Int] {
        (0..<number(ring.count)).map { ring[position($0)] }
    }

    private func eachShape(_ body: (_ capacity: Int, _ head: Int, _ count: Int) -> Void) {
        for capacity in 1...6 {
            for head in 0..<capacity {
                for count in 0...capacity {
                    body(capacity, head, count)
                }
            }
        }
    }

    extension `Buffer.Ring Tests`.Unit {

        @Test
        func `the head of a growing ring advances with the front and wraps`() {
            var subject = Ring(minimumCapacity: .init(clamping: total(3)))
            for step in 0..<7 {
                #expect(subject.head == position(step % 3))
                subject.push(step, to: .back)
                _ = subject.pop(from: .front)
            }
        }

        @Test
        func `the segments of a growing ring read in order are its elements`() {
            eachShape { capacity, head, count in
                let subject = grown(capacity: capacity, head: head, count: count)
                var result: [Int] = []
                while true {
                    let span = subject.span(from: position(result.count))
                    if span.isEmpty { break }
                    for offset in span.indices {
                        result.append(span[offset])
                    }
                }
                #expect(result == Array(0..<count))
            }
        }

        @Test
        func `a mutable run of a growing ring writes through to its elements`() {
            eachShape { capacity, head, count in
                var subject = grown(capacity: capacity, head: head, count: count)
                var offset = 0
                while offset < count {
                    var run = subject.mutableSpan(from: position(offset))
                    for index in run.indices { run[index] += 100 }
                    offset += run.count
                }
                #expect(elements(subject) == (0..<count).map { $0 + 100 })
            }
        }

        @Test
        func `rotating a growing ring brings the element at an index to the front`() throws {
            eachShape { capacity, head, count in
                for start in 0...count {
                    var subject = grown(capacity: capacity, head: head, count: count)
                    #expect(subject.rotate(to: position(start)) == true)
                    #expect(elements(subject) == Array(start..<count) + Array(0..<start))
                }
            }
        }

        @Test
        func `closing an emptied range of a growing ring keeps the rest in order`() {
            eachShape { capacity, head, count in
                for lower in 0...count {
                    for upper in lower...count {
                        var subject = grown(capacity: capacity, head: head, count: count)
                        var taken: [Int] = []
                        var offset = lower
                        while offset < upper {
                            var run = subject.mutableSpan(from: position(offset))
                            let width = min(run.count, upper - offset)
                            run.withUnsafeMutableBufferPointer { buffer in
                                for index in 0..<width {
                                    unsafe taken.append((buffer.baseAddress! + index).move())
                                }
                            }
                            offset += width
                        }
                        let isDone = unsafe subject.close(emptied: position(lower)..<position(upper))
                        #expect(isDone)
                        var expected = Array(0..<count)
                        expected.removeSubrange(lower..<upper)
                        #expect(taken == Array(lower..<upper))
                        #expect(elements(subject) == expected)
                    }
                }
            }
        }

        @Test
        func `reallocating a growing ring holds its elements in the new capacity`() throws {
            eachShape { capacity, head, count in
                for newCapacity in count...(capacity + 2) {
                    var subject = grown(capacity: capacity, head: head, count: count)
                    subject.reallocate(capacity: .init(clamping: total(newCapacity)))
                    #expect(number(subject.capacity) >= newCapacity)
                    #expect(elements(subject) == Array(0..<count))
                }
            }
        }

        @Test
        func `the segments read in order are the elements`() {
            eachShape { capacity, head, count in
                let ring = ring(capacity: capacity, head: head, count: count)
                #expect(segmented(ring) == Array(0..<count))
            }
        }

        @Test
        func `append equals pushing each initialized element to the back`() throws {
            eachShape { capacity, head, count in
                for requested in 0...(capacity - count) {
                    for supplied in 0...requested {
                        var subject = ring(capacity: capacity, head: head, count: count)
                        var next = 100
                        let isDone = subject.append(upTo: total(requested)) { (span: inout Span<Int>.Output) in
                            while next < 100 + supplied, !span.isFull {
                                span.append(next)
                                next += 1
                            }
                        }
                        #expect(isDone)
                        #expect(contents(subject) == Array(0..<count) + Array(100..<(100 + supplied)))
                    }
                }
            }
        }

        @Test
        func `prepend puts the initialized elements before the front in the order written`() throws {
            eachShape { capacity, head, count in
                for requested in 0...(capacity - count) {
                    for supplied in 0...requested {
                        var subject = ring(capacity: capacity, head: head, count: count)
                        var next = 100
                        let isDone = subject.prepend(upTo: total(requested)) { (span: inout Span<Int>.Output) in
                            while next < 100 + supplied, !span.isFull {
                                span.append(next)
                                next += 1
                            }
                        }
                        #expect(isDone)
                        #expect(contents(subject) == Array(100..<(100 + supplied)) + Array(0..<count))
                    }
                }
            }
        }

        @Test
        func `a throwing append or prepend keeps what was initialized`() {
            eachShape { capacity, head, count in
                let free = capacity - count
                for supplied in 0..<free {
                    var appended = ring(capacity: capacity, head: head, count: count)
                    var prepended = ring(capacity: capacity, head: head, count: count)
                    var next = 100
                    let fill: (inout Span<Int>.Output) throws(Stop) -> Void = { span throws(Stop) in
                        while !span.isFull {
                            if next == 100 + supplied { throw Stop() }
                            span.append(next)
                            next += 1
                        }
                    }
                    #expect(throws: Stop.self) { try appended.append(upTo: total(free), initializingWith: fill) }
                    #expect(contents(appended) == Array(0..<count) + Array(100..<(100 + supplied)))
                    next = 100
                    #expect(throws: Stop.self) { try prepended.prepend(upTo: total(free), initializingWith: fill) }
                    #expect(contents(prepended) == Array(100..<(100 + supplied)) + Array(0..<count))
                }
            }
        }

        @Test
        func `every element of a short prepend is released once`() throws {
            let living = Living()
            do {
                var subject = TrackedRing.Bounded(minimumCapacity: .init(clamping: 5))
                _ = subject.push(Tracked(0, living), to: .back)
                let isDone = subject.prepend(upTo: Tagged(Cardinal(4))) { (span: inout Span<Tracked>.Output) in
                    if span.freeCapacity >= 2 {
                        span.append(Tracked(1, living))
                        span.append(Tracked(2, living))
                    }
                }
                #expect(isDone)
                #expect(living.count == Int(bitPattern: subject.count))
            }
            #expect(living.count == 0)
        }

        @Test
        func `a growing ring makes room before it appends or prepends`() {
            var subject = Ring(minimumCapacity: .init(clamping: total(1)))
            var next = 0
            for round in 0..<20 {
                let fill = { (span: inout Span<Int>.Output) in
                    while !span.isFull {
                        span.append(next)
                        next += 1
                    }
                }
                if round.isMultiple(of: 2) {
                    subject.append(upTo: .init(clamping: total(3)), initializingWith: fill)
                } else {
                    subject.prepend(upTo: .init(clamping: total(3)), initializingWith: fill)
                }
            }
            #expect(number(subject.count) == 60)
            #expect((0..<60).map { subject[position($0)] }.sorted() == Array(0..<60))
        }

        @Test
        func `replace is the array's range replacement, filled or short`() throws {
            eachShape { capacity, head, count in
                for lower in 0...count {
                    for upper in lower...count {
                        for requested in 0...(capacity - count + (upper - lower)) {
                            for supplied in 0...requested {
                                var subject = ring(capacity: capacity, head: head, count: count)
                                var next = 100
                                let isDone = subject.replace(range: position(lower)..<position(upper), upTo: total(requested)) {
                                    (span: inout Span<Int>.Output) in
                                    while next < 100 + supplied, !span.isFull {
                                        span.append(next)
                                        next += 1
                                    }
                                }
                                #expect(isDone)
                                var expected = Array(0..<count)
                                expected.replaceSubrange(lower..<upper, with: 100..<(100 + supplied))
                                #expect(contents(subject) == expected)
                            }
                        }
                    }
                }
            }
        }

        @Test
        func `a throwing replace keeps what was initialized and closes the rest`() {
            eachShape { capacity, head, count in
                let free = capacity - count
                for offset in 0...count {
                    for supplied in 0..<free {
                        var subject = ring(capacity: capacity, head: head, count: count)
                        var next = 100
                        let fill: (inout Span<Int>.Output) throws(Stop) -> Void = { span throws(Stop) in
                            while !span.isFull {
                                if next == 100 + supplied { throw Stop() }
                                span.append(next)
                                next += 1
                            }
                        }
                        #expect(throws: Stop.self) {
                            try subject.replace(range: position(offset)..<position(offset), upTo: total(free), initializingWith: fill)
                        }
                        var expected = Array(0..<count)
                        expected.insert(contentsOf: 100..<(100 + supplied), at: offset)
                        #expect(contents(subject) == expected)
                    }
                }
            }
        }

        @Test
        func `more than a bounded ring has room for is refused and changes nothing`() {
            var subject = ring(capacity: 4, head: 3, count: 3)
            let room = number(subject.capacity) - 3
            let untouched = { (_: inout Span<Int>.Output) in
                Issue.record("nothing is written")
                return
            }
            #expect(subject.append(upTo: total(room + 1), initializingWith: untouched) == false)
            #expect(subject.prepend(upTo: total(room + 1), initializingWith: untouched) == false)
            #expect(
                subject.replace(range: position(0)..<position(1), upTo: total(room + 2), initializingWith: untouched) == false
            )
            #expect(contents(subject) == [0, 1, 2])
        }

        @Test
        func `a replace of a range past the elements is refused and changes nothing`() {
            var bounded = ring(capacity: 4, head: 0, count: 2)
            var growing = grown(capacity: 4, head: 0, count: 2)
            let untouched = { (_: inout Span<Int>.Output) in
                Issue.record("nothing is written")
                return
            }
            let past = position(1)..<position(3)
            #expect(bounded.replace(range: past, upTo: total(1), initializingWith: untouched) == false)
            #expect(growing.replace(range: past, upTo: .init(clamping: total(9)), initializingWith: untouched) == false)
            #expect(contents(bounded) == [0, 1])
            #expect(elements(growing) == [0, 1])
            #expect(number(growing.capacity) == number(bounded.capacity))
        }

        @Test
        func `a growing ring makes room before it replaces`() throws {
            var subject = Ring(minimumCapacity: .init(clamping: total(2)))
            var next = 0
            for _ in 0..<5 {
                let isDone = subject.replace(range: position(0)..<position(0), upTo: .init(clamping: total(3))) { (span: inout Span<Int>.Output) in
                    while !span.isFull {
                        span.append(next)
                        next += 1
                    }
                }
                #expect(isDone)
            }
            #expect(number(subject.count) == 15)
            #expect((0..<15).map { subject[position($0)] }.sorted() == Array(0..<15))
        }

        @Test
        func `a clone of a growing ring to a new capacity holds the same elements`() throws {
            eachShape { capacity, head, count in
                for newCapacity in count...(capacity + 2) {
                    let copy = grown(capacity: capacity, head: head, count: count).clone(capacity: .init(clamping: total(newCapacity)))
                    #expect(number(copy.capacity) >= newCapacity)
                    #expect(elements(copy) == Array(0..<count))
                }
            }
        }

        @Test
        func `compacting a growing ring gives the free slots back and keeps the elements`() {
            eachShape { capacity, head, count in
                var subject = grown(capacity: capacity, head: head, count: count)
                subject.compact()
                #expect(number(subject.capacity) == count)
                #expect(elements(subject) == Array(0..<count))
                subject.push(count, to: .back)
                #expect(elements(subject) == Array(0...count))
            }
        }

        @Test
        func `closing a range past the elements is refused and changes nothing`() {
            var growing = grown(capacity: 4, head: 0, count: 2)
            var bounded = ring(capacity: 4, head: 0, count: 2)
            let isGrowingDone = unsafe growing.close(emptied: position(1)..<position(3))
            let isBoundedDone = unsafe bounded.close(emptied: position(1)..<position(3))
            #expect(isGrowingDone == false)
            #expect(isBoundedDone == false)
            #expect(elements(growing) == [0, 1])
            #expect(contents(bounded) == [0, 1])
        }

        @Test
        func `compacting a full ring leaves its checkpoints valid`() throws {
            var subject = grown(capacity: 3, head: 2, count: 3)
            let checkpoint = subject.checkpoint
            subject.compact()
            #expect(subject.restore(to: checkpoint) == true)
            #expect(elements(subject) == [0, 1, 2])
        }

        @Test
        func `elements that fit exactly do not make a growing ring grow`() {
            var subject = grown(capacity: 6, head: 2, count: 1)
            subject.append(upTo: .init(clamping: total(3))) { while !$0.isFull { $0.append(9) } }
            subject.prepend(upTo: .init(clamping: total(2))) { while !$0.isFull { $0.append(8) } }
            #expect(number(subject.capacity) == 6)
            #expect(elements(subject) == [8, 8, 0, 9, 9, 9])
        }

        @Test
        func `a mutable run writes through to the elements it lends`() {
            eachShape { capacity, head, count in
                var subject = ring(capacity: capacity, head: head, count: count)
                var offset = 0
                while offset < count {
                    var run = subject.mutableSpan(from: position(offset))
                    for index in run.indices { run[index] += 100 }
                    offset += run.count
                }
                #expect(contents(subject) == (0..<count).map { $0 + 100 })
            }
        }

        @Test
        func `a clone to a new capacity holds the same elements`() throws {
            eachShape { capacity, head, count in
                for newCapacity in count...(capacity + 2) {
                    let copy = ring(capacity: capacity, head: head, count: count).clone(capacity: .init(clamping: total(newCapacity)))
                    #expect(number(copy.capacity) >= newCapacity)
                    #expect(contents(copy) == Array(0..<count))
                }
            }
        }

        @Test
        func `closing a range emptied through its mutable runs keeps the rest in order`() {
            eachShape { capacity, head, count in
                for lower in 0...count {
                    for upper in lower...count {
                        var subject = ring(capacity: capacity, head: head, count: count)
                        var taken: [Int] = []
                        var offset = lower
                        while offset < upper {
                            var run = subject.mutableSpan(from: position(offset))
                            let width = min(run.count, upper - offset)
                            run.withUnsafeMutableBufferPointer { buffer in
                                for index in 0..<width {
                                    unsafe taken.append((buffer.baseAddress! + index).move())
                                }
                            }
                            offset += width
                        }
                        let isDone = unsafe subject.close(emptied: position(lower)..<position(upper))
                        #expect(isDone)
                        var expected = Array(0..<count)
                        expected.removeSubrange(lower..<upper)
                        #expect(taken == Array(lower..<upper))
                        #expect(contents(subject) == expected)
                    }
                }
            }
        }

        @Test
        func `reallocating moves the same elements into the new capacity`() throws {
            eachShape { capacity, head, count in
                for newCapacity in count...(capacity + 2) {
                    var subject = ring(capacity: capacity, head: head, count: count)
                    subject.reallocate(capacity: .init(clamping: total(newCapacity)))
                    #expect(number(subject.capacity) >= newCapacity)
                    #expect(contents(subject) == Array(0..<count))
                }
            }
        }

        @Test
        func `every element of a short replace is released once`() throws {
            let living = Living()
            do {
                var subject = TrackedRing.Bounded(minimumCapacity: .init(clamping: 5))
                for value in 0..<4 { _ = subject.push(Tracked(value, living), to: .back) }
                let isDone = subject.replace(range: Tagged<Tracked, Ordinal>(_unchecked: Ordinal(1))..<Tagged<Tracked, Ordinal>(_unchecked: Ordinal(3)), upTo: Tagged(Cardinal(3))) {
                    (span: inout Span<Tracked>.Output) in
                    span.append(Tracked(9, living))
                }
                #expect(isDone)
                #expect(living.count == 3)
                #expect(Int(bitPattern: subject.count) == 3)
            }
            #expect(living.count == 0)
        }
    }
#endif
