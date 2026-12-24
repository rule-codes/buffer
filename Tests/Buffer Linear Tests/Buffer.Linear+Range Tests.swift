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
        Linear.Bounded(capacity: total(capacity)) { output in
            for id in 0..<count { output.append(Item(id, log)) }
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
            growing.insert(Item(9, log), at: slot(offset))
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
            fixed.remove(range: slots(range))
            #expect(ids(fixed.span) == kept)
            #expect(log.ended == Array(range))

            log.ended = []
            var growing = Linear()
            for id in 0..<5 { growing.append(Item(id, log)) }
            growing.remove(range: slots(range))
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
            unsafe fixed.close(emptied: slots(1..<3))
            growing.edit { output in
                unsafe output.withUnsafeMutableBufferPointer { elements, _ in
                    _ = unsafe elements.extracting(1..<3).deinitialize()
                }
            }
            unsafe growing.close(emptied: slots(1..<3))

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
            fixed.replace(range: slots(1..<3), upTo: total(promised), initializingWith: body)
            #expect(ids(fixed.span) == expected)
            #expect(log.ended == [1, 2])

            var growing = Linear()
            for id in 0..<5 { growing.append(Item(id, log)) }
            growing.replace(range: slots(1..<3), upTo: total(promised), initializingWith: body)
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
            buffer.append(addingCapacity: total(2)) { output in
                #expect(output.capacity == 2)
                output.append(Item(2, log))
            }
            let last = buffer.edit { output in output.removeLast().id }
            #expect(last == 2)
            buffer.reallocate(capacity: total(2))
            #expect(buffer.capacity == total(2))
            let full = buffer.isFull
            #expect(full)
            #expect(ids(buffer.span) == [0, 1])
            #expect(log.ended == [2])
        }

        @Test
        func `a clone of a bounded buffer has the capacity it is asked for`() {
            var buffer = Numbers.Bounded(minimumCapacity: 4)
            _ = buffer.append(1)
            _ = buffer.append(2)
            let exact = buffer.clone(capacity: 2)
            let same = buffer.clone()
            #expect(exact.capacity == 2)
            #expect(same.capacity == 4)
            #expect(exact.span[1] == 2)
            #expect(same.count == 2)
        }

        @Test
        func `a replacement past the capacity of a bounded buffer traps`() async {
            await #expect(processExitsWith: .failure) {
                var buffer = Numbers.Bounded(minimumCapacity: 2)
                _ = buffer.append(1)
                let start: Index<Int> = 0
                buffer.replace(range: start..<start, upTo: 2) { _ in }
            }
        }
    }
#endif
