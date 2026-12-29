#if Linked
    import Buffer_Linked
    import Buffer_Test_Support
    import Testing

    @Suite
    struct `Buffer.Linked.Shared Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        private func collect(_ list: borrowing DoublyLinkedShared<Int>) -> [Int] {
            var out: [Int] = []
            list.forEach { (e: borrowing Int) in out.append(copy e) }
            return out
        }

        @Test
        func `insert, forEach, remove on the Shared column`() throws {
            var list: DoublyLinkedShared<Int> = try .init(minimumCapacity: 4)
            try list.insert(1, at: .back)
            try list.insert(2, at: .back)
            try list.insert(0, at: .front)
            #expect(list.count == 3)
            #expect(collect(list) == [0, 1, 2])
            #expect(list.remove(from: .front) == 0)
            #expect(list.remove(from: .back) == 2)
            #expect(collect(list) == [1])
        }

        @Test
        func `copy then mutate leaves the original untouched`() throws {
            let a: DoublyLinkedShared<Int> = try .init([1, 2, 3], minimumCapacity: 8)
            var b = a
            try b.insert(4, at: .back)
            #expect(collect(a) == [1, 2, 3])
            #expect(collect(b) == [1, 2, 3, 4])
            #expect(a.count == 3)
            #expect(b.count == 4)
        }

        @Test
        func `both copies are independently mutable after a detach`() throws {
            var a: DoublyLinkedShared<Int> = try .init([1, 2, 3], minimumCapacity: 8)
            var b = a
            try b.insert(4, at: .back)
            #expect(a.remove(from: .front) == 1)
            try a.insert(9, at: .back)
            #expect(collect(a) == [2, 3, 9])
            #expect(collect(b) == [1, 2, 3, 4])
        }

        @Test
        func `removeFront on a shared copy does not disturb the sibling`() throws {
            let a: DoublyLinkedShared<Int> = try .init([10, 20, 30], minimumCapacity: 8)
            var b = a
            _ = b.remove(from: .front)
            _ = b.remove(from: .front)
            #expect(collect(a) == [10, 20, 30])
            #expect(collect(b) == [30])
        }

        @Test
        func `growth preserves order and value semantics`() throws {
            var a: DoublyLinkedShared<Int> = try .init(minimumCapacity: 2)
            try a.insert(1, at: .back)
            try a.insert(2, at: .back)
            #expect(a.isFull)
            var b = a
            try b.reserve(minimum: 8)
            try b.insert(3, at: .back)
            #expect(collect(a) == [1, 2])
            #expect(collect(b) == [1, 2, 3])
            #expect(b.capacity >= 8)
            #expect(a.capacity == 2)
        }

        @Test
        func `makeIterator walks head to tail`() throws {
            let list: DoublyLinkedShared<Int> = try .init([1, 2, 3, 4], minimumCapacity: 8)
            var walked: [Int] = []
            var it = list.iterator()
            while let e = it.next() { walked.append(e) }
            #expect(walked == [1, 2, 3, 4])
        }

        @Test
        func `iterator is a snapshot — mutating the source does not disturb it`() throws {
            var a: DoublyLinkedShared<Int> = try .init([1, 2, 3], minimumCapacity: 8)
            var it = a.iterator()
            try a.insert(4, at: .back)
            var walked: [Int] = []
            while let e = it.next() { walked.append(e) }
            #expect(walked == [1, 2, 3])
            #expect(a.count == 4)
        }

        @Test
        func `first and last lift the boundary elements`() throws {
            let list: DoublyLinkedShared<Int> = try .init([10, 20, 30], minimumCapacity: 8)
            #expect(list.first() == 10)
            #expect(list.last() == 30)
            let empty: DoublyLinkedShared<Int> = try .init(minimumCapacity: 4)
            #expect(empty.first() == Int?.none)
            #expect(empty.last() == Int?.none)
        }

        @Test
        func `singly-linked Shared column round-trips`() throws {
            var list: SinglyLinkedShared<Int> = try .init([5, 6, 7], minimumCapacity: 4)
            #expect(list.remove(from: .front) == 5)
            #expect(list.remove(from: .back) == 7)
            #expect(list.remove(from: .front) == 6)
            #expect(list.isEmpty)
        }

        @Test
        func `push grows past capacity and leaves a copy untouched`() throws {
            var a: DoublyLinkedShared<Int> = try .init(minimumCapacity: 1)
            a.push(1, to: .back)
            let b = a
            a.push(0, to: .front)
            a.push(2, to: .back)
            #expect(collect(a) == [0, 1, 2])
            #expect(collect(b) == [1])
        }
    }
#endif
