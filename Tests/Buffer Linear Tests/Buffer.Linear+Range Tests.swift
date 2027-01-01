#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    private final class Log {
        var ended: [Int] = []
    }

    private struct Item: ~Copyable {
        let id: Int
        let log: Log

        init(_ id: Int, _ log: Log) {
            self.id = id
            self.log = log
        }

        deinit { log.ended.append(id) }
    }

    private enum Failure: Swift::Error {
        case stopped
    }

    private typealias Linear = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Item>>.Linear
    private typealias Numbers = Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>>.Linear

    private func total(_ count: Int) -> Tagged<Item, Cardinal> { Tagged<Item, Cardinal>(UInt(count)) }

    private func slot(_ offset: Int) -> Index<Item> { Index<Item>(Ordinal(UInt(offset))) }

    private func slots(_ range: Swift.Range<Int>) -> Swift.Range<Index<Item>> {
        slot(range.lowerBound)..<slot(range.upperBound)
    }

    private func bounded(_ count: Int, capacity: Int, _ log: Log) -> Linear.Bounded {
        Linear.Bounded(capacity: .init(clamping: total(capacity))) { output in
            for id in 0..<count { output.append(Item(id, log)) }
        }
    }

    private func id(_ item: consuming Item?) -> Int? {
        switch consume item {
        case .some(let held): held.id
        case .none: nil
        }
    }

    private func ids(_ span: borrowing Swift::Span<Item>) -> [Int] {
        var found: [Int] = []
        for position in span.indices { found.append(span[position].id) }
        return found
    }

    @Suite
    struct `Buffer.Linear+Range Tests` {

        @Test(arguments: 0...4)
        func `an insertion opens one slot and keeps the order`(offset: Int) {
            let log = Log()
            var expected = Array(0..<4)
            expected.insert(9, at: offset)

            var fixed = bounded(4, capacity: 5, log)
            let accepted = fixed.insert(Item(9, log), at: slot(offset)) == nil
            #expect(accepted)
            #expect(ids(fixed.span) == expected)

            var growing = Linear()
            for id in 0..<4 { growing.append(Item(id, log)) }
            #expect(growing.capacity == total(4))
            let taken = growing.insert(Item(9, log), at: slot(offset)) == nil
            #expect(taken)
            #expect(growing.capacity == total(8))
            #expect(ids(growing.span) == expected)
            #expect(log.ended.isEmpty)
        }

        @Test
        func `a full bounded buffer hands the element back`() {
            let log = Log()
            var buffer = bounded(2, capacity: 2, log)
            switch buffer.insert(Item(9, log), at: slot(1)) {
            case .some(let refused): #expect(refused.id == 9)
            case .none: Issue.record("A full buffer took an element")
            }
            #expect(ids(buffer.span) == [0, 1])
        }

        @Test(arguments: [0..<0, 0..<2, 1..<3, 3..<5, 0..<5])
        func `a removed range ends each element once and closes the gap`(range: Swift.Range<Int>) {
            let log = Log()
            var kept = Array(0..<5)
            kept.removeSubrange(range)

            var fixed = bounded(5, capacity: 6, log)
            let done = fixed.remove(range: slots(range))
            #expect(done)
            #expect(ids(fixed.span) == kept)
            #expect(log.ended == Array(range))

            log.ended = []
            var growing = Linear()
            for id in 0..<5 { growing.append(Item(id, log)) }
            let done2 = growing.remove(range: slots(range))
            #expect(done2)
            #expect(ids(growing.span) == kept)
            #expect(log.ended == Array(range))
        }

        @Test
        func `a range whose elements were moved out is closed without ending them again`() {
            let log = Log()
            var fixed = bounded(5, capacity: 5, log)
            var growing = Linear()
            for id in 0..<5 { growing.append(Item(id, log)) }

            fixed.edit { output in
                unsafe output.withUnsafeMutableBufferPointer { elements, _ in
                    _ = unsafe elements.extracting(1..<3).deinitialize()
                }
            }
            let done = unsafe fixed.close(emptied: slots(1..<3))
            #expect(done)
            growing.edit { output in
                unsafe output.withUnsafeMutableBufferPointer { elements, _ in
                    _ = unsafe elements.extracting(1..<3).deinitialize()
                }
            }
            let done2 = unsafe growing.close(emptied: slots(1..<3))
            #expect(done2)

            #expect(ids(fixed.span) == [0, 3, 4])
            #expect(ids(growing.span) == [0, 3, 4])
            #expect(log.ended == [1, 2, 1, 2])
        }

        @Test(arguments: [0, 1, 2, 4], [0, 1, 4])
        func `a replacement keeps what was written and closes the rest`(promised: Int, written: Int) {
            let log = Log()
            let written = min(promised, written)
            let expected = [0] + Array(10..<10 + written) + [3, 4]
            let body = { (output: inout OutputSpan<Item>) in
                #expect(output.capacity == promised)
                for id in 0..<written { output.append(Item(10 + id, log)) }
            }

            var fixed = bounded(5, capacity: 7, log)
            let done = fixed.replace(range: slots(1..<3), upTo: total(promised), initializingWith: body)
            #expect(done)
            #expect(ids(fixed.span) == expected)
            #expect(log.ended == [1, 2])

            var growing = Linear()
            for id in 0..<5 { growing.append(Item(id, log)) }
            let done2 = growing.replace(range: slots(1..<3), upTo: .init(clamping: total(promised)), initializingWith: body)
            #expect(done2)
            #expect(ids(growing.span) == expected)
            #expect(log.ended == [1, 2, 1, 2])
        }

        @Test
        func `a replacement that throws keeps the elements written before the error`() {
            let log = Log()
            var buffer = bounded(4, capacity: 6, log)
            #expect(throws: Failure.stopped) {
                try buffer.replace(range: slots(1..<2), upTo: total(3)) { output throws(Failure) in
                    output.append(Item(9, log))
                    throw .stopped
                }
            }
            #expect(ids(buffer.span) == [0, 9, 2, 3])
            #expect(log.ended == [1])
        }

        @Test
        func `a bounded buffer appends, edits and changes its capacity in place`() {
            let log = Log()
            var buffer = bounded(2, capacity: 4, log)
            let appended = buffer.append(addingCapacity: total(2)) { output in
                #expect(output.capacity == 2)
                output.append(Item(2, log))
            }
            #expect(appended)
            let last = buffer.edit { output in output.removeLast().id }
            #expect(last == 2)
            buffer.reallocate(capacity: .init(clamping: total(2)))
            #expect(buffer.capacity == total(2))
            let full = buffer.isFull
            #expect(full)
            #expect(ids(buffer.span) == [0, 1])
            #expect(log.ended == [2])
        }

        @Test
        func `a clone of a bounded buffer has the capacity it is asked for`() {
            var buffer = Numbers.Bounded(minimumCapacity: .init(clamping: 4))
            _ = buffer.append(1)
            _ = buffer.append(2)
            let exact = buffer.clone(capacity: .init(clamping: 2))
            let same = buffer.clone()
            #expect(exact.capacity == 2)
            #expect(same.capacity == 4)
            #expect(exact.span[1] == 2)
            #expect(same.count == 2)
        }

        @Test
        func `a bounded buffer refuses a replacement or an append past its capacity`() {
            var buffer = Numbers.Bounded(minimumCapacity: .init(clamping: 2))
            _ = buffer.append(1)
            let start: Index<Int> = 0
            let refused = !buffer.replace(range: start..<start, upTo: 2) { $0.append(9) }
            #expect(refused)
            let refused2 = !buffer.append(addingCapacity: 2) { $0.append(9) }
            #expect(refused2)
            #expect(buffer.count == 1)
            let done3 = buffer.replace(range: start..<start, upTo: 1) { $0.append(9) }
            #expect(done3)
            #expect(buffer.span[0] == 9)
            #expect(buffer.span[1] == 1)
            let done4 = buffer.append(addingCapacity: 0) { _ in }
            #expect(done4)
        }

        @Test
        func `an index at or past the count is refused and changes nothing`() {
            let log = Log()
            var fixed = bounded(2, capacity: 4, log)
            var growing = Linear(minimumCapacity: .init(clamping: total(4)))
            for id in 0..<2 { growing.append(Item(id, log)) }
            for offset in [2, 3, 4, Int.max] {
                let refused = fixed.remove(at: slot(offset)) == nil
                #expect(refused)
                let refused2 = growing.remove(at: slot(offset)) == nil
                #expect(refused2)
                let refused3 = !fixed.swap(at: slot(0), with: slot(offset))
                #expect(refused3)
                let refused4 = !fixed.swap(at: slot(offset), with: slot(0))
                #expect(refused4)
                let refused5 = !growing.swap(at: slot(0), with: slot(offset))
                #expect(refused5)
                let refused6 = !growing.swap(at: slot(offset), with: slot(0))
                #expect(refused6)
            }
            #expect(log.ended.isEmpty)
            let refused7 = fixed.replace(at: slot(2), with: Item(9, log)) == nil
            #expect(refused7)
            let refused8 = growing.replace(at: slot(2), with: Item(9, log)) == nil
            #expect(refused8)
            #expect(log.ended == [9, 9])
            #expect(ids(fixed.span) == [0, 1])
            #expect(ids(growing.span) == [0, 1])
        }

        @Test
        func `an insertion past the count hands the element back`() {
            let log = Log()
            var fixed = bounded(2, capacity: 4, log)
            var growing = Linear()
            for id in 0..<2 { growing.append(Item(id, log)) }
            let capacity = growing.capacity
            let refused = id(fixed.insert(Item(9, log), at: slot(3))) == 9
            #expect(refused)
            let refused2 = id(growing.insert(Item(8, log), at: slot(3))) == 8
            #expect(refused2)
            #expect(growing.capacity == capacity)
            #expect(ids(fixed.span) == [0, 1])
            #expect(ids(growing.span) == [0, 1])
        }

        @Test(arguments: [0..<3, 2..<3, 3..<3, 5..<Int.max])
        func `a range past the count is refused and changes nothing`(range: Swift.Range<Int>) {
            let log = Log()
            var fixed = bounded(2, capacity: 4, log)
            var growing = Linear()
            for id in 0..<2 { growing.append(Item(id, log)) }
            let refused = !fixed.remove(range: slots(range))
            #expect(refused)
            let refused2 = !growing.remove(range: slots(range))
            #expect(refused2)
            let refused3 = !(unsafe fixed.close(emptied: slots(range)))
            #expect(refused3)
            let refused4 = !(unsafe growing.close(emptied: slots(range)))
            #expect(refused4)
            let refused5 = !fixed.replace(range: slots(range), upTo: total(1)) { $0.append(Item(9, log)) }
            #expect(refused5)
            let refused6 = !growing.replace(range: slots(range), upTo: .init(clamping: total(1))) { $0.append(Item(9, log)) }
            #expect(refused6)
            #expect(ids(fixed.span) == [0, 1])
            #expect(ids(growing.span) == [0, 1])
            #expect(log.ended.isEmpty)
        }

        @Test
        func `a capacity below the count becomes the count`() {
            var growing = Numbers()
            for value in 1...3 { growing.append(value) }
            #expect(growing.clone(capacity: .init(clamping: 1)).capacity == 3)
            growing.reallocate(capacity: .init(clamping: 2))
            #expect(growing.capacity == 3)
            #expect(growing.count == 3)

            var fixed = Numbers.Bounded(minimumCapacity: .init(clamping: 4))
            for value in 1...3 { _ = fixed.append(value) }
            let copy = fixed.clone(capacity: .init(clamping: 0))
            #expect(copy.capacity == 3)
            #expect(copy.back == 3)
            fixed.reallocate(capacity: .init(clamping: 0))
            #expect(fixed.capacity == 3)
            #expect(fixed.back == 3)
        }

        @Test
        func `an array longer than the capacity is refused`() throws {
            #expect(throws: Numbers.Bounded.Error.capacityExceeded) {
                _ = try Numbers.Bounded([1, 2], capacity: 1).count
            }
            #expect(try Numbers.Bounded([1, 2], capacity: 2).count == 2)
        }

        @Test
        func `truncation ends the elements past the new count and ignores a larger one`() {
            let log = Log()
            var fixed = bounded(4, capacity: 4, log)
            fixed.truncate(to: total(2))
            #expect(log.ended == [2, 3])
            fixed.truncate(to: total(3))
            #expect(ids(fixed.span) == [0, 1])
            fixed.truncate(to: total(0))
            #expect(log.ended == [2, 3, 0, 1])
        }

        @Test
        func `an initializer that throws ends the elements it had written`() {
            let log = Log()
            #expect(throws: Failure.stopped) {
                _ = try Linear(capacity: .init(clamping: total(3))) { output throws(Failure) in
                    output.append(Item(0, log))
                    output.append(Item(1, log))
                    throw .stopped
                }
                .count
            }
            #expect(log.ended == [0, 1])
            #expect(throws: Failure.stopped) {
                _ = try Linear.Bounded(capacity: .init(clamping: total(3))) { output throws(Failure) in
                    output.append(Item(2, log))
                    throw .stopped
                }
                .count
            }
            #expect(log.ended == [0, 1, 2])
        }

        @Test
        func `removal of all elements keeps or releases the storage as asked`() {
            let log = Log()
            var buffer = Linear(minimumCapacity: .init(clamping: total(4)))
            buffer.append(Item(0, log))
            buffer.removeAll(capacity: .kept)
            #expect(log.ended == [0])
            #expect(buffer.count == .zero)
            #expect(buffer.capacity == total(4))
            buffer.append(Item(1, log))
            buffer.removeAll(capacity: .released)
            #expect(log.ended == [0, 1])
            #expect(buffer.count == .zero)
            #expect(buffer.capacity == .zero)
        }

        @Test
        func `a replacement at the end of a full growable buffer makes the room it needs`() {
            let log = Log()
            var buffer = Linear(minimumCapacity: .init(clamping: total(2)))
            for id in 0..<2 { buffer.append(Item(id, log)) }
            let done = buffer.replace(range: slots(2..<2), upTo: .init(clamping: total(3))) { output in
                for id in 2..<5 { output.append(Item(id, log)) }
            }
            #expect(done)
            #expect(ids(buffer.span) == [0, 1, 2, 3, 4])
            #expect(log.ended.isEmpty)
        }

        @Test
        func `a builder fills a bounded buffer to its capacity and no further`() throws {
            let full = try Numbers.Bounded(minimumCapacity: .init(clamping: 2)) {
                1
                2
            }
            #expect(full.count == 2)
            #expect(full.isFull == true)
            #expect(throws: Numbers.Bounded.Error.capacityExceeded) {
                _ = try Numbers.Bounded(minimumCapacity: .init(clamping: 1)) {
                    1
                    2
                }
                .count
            }
        }

        @Test
        func `a sequence with a negative estimate is appended in full`() {
            var buffer = Numbers()
            buffer.append(contentsOf: Pessimist(values: [1, 2, 3]))
            #expect(buffer.count == 3)
            #expect(buffer.back == 3)
        }
    }

    private struct Pessimist: Swift.Sequence {
        let values: [Int]
        var underestimatedCount: Int { -1 }
        func makeIterator() -> IndexingIterator<[Int]> { values.makeIterator() }
    }
#endif
