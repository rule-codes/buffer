#if Linked
    import Buffer_Linked
    import Buffer_Test_Support
    import Testing

    private struct Item: ~Copyable {
        let id: Int
        var value: Int
        init(_ id: Int, value: Int = 0) {
            self.id = id
            self.value = value
        }
        deinit { Probe.recordDestroy(id) }
    }

    private enum Probe {}

    extension Probe {

        // WHY: only the probe's own suite touches it, and that suite runs its tests serialized.
        nonisolated(unsafe) static var _destroyed: [Int] = []
        static func reset() { unsafe _destroyed = [] }

        static func recordDestroy(_ id: Int) { unsafe _destroyed.append(id) }
        static var destroyed: [Int] { unsafe _destroyed }

        static var destroyedSorted: [Int] { unsafe _destroyed.sorted() }
    }

    @Suite(.serialized)
    struct `Buffer.Linked Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `insertFront and removeFront`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            try list.insert(1, at: .front)
            try list.insert(2, at: .front)
            try list.insert(3, at: .front)
            let c = list.count
            #expect(c == 3)
            #expect(list.remove(from: .front) == 3)
            #expect(list.remove(from: .front) == 2)
            #expect(list.remove(from: .front) == 1)
            #expect(list.remove(from: .front) as Int? == nil)
            let empty = list.isEmpty
            #expect(empty)
        }

        @Test
        func `insertBack and removeBack`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            try list.insert(1, at: .back)
            try list.insert(2, at: .back)
            try list.insert(3, at: .back)
            #expect(list.remove(from: .back) == 3)
            #expect(list.remove(from: .back) == 2)
            #expect(list.remove(from: .back) == 1)
            #expect(list.remove(from: .back) as Int? == nil)
        }

        @Test
        func `insertFront and removeBack`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            try list.insert(1, at: .front)
            try list.insert(2, at: .front)
            try list.insert(3, at: .front)
            #expect(list.remove(from: .back) == 1)
            #expect(list.remove(from: .back) == 2)
            #expect(list.remove(from: .back) == 3)
        }

        @Test
        func `insertBack and removeFront`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            try list.insert(1, at: .back)
            try list.insert(2, at: .back)
            try list.insert(3, at: .back)
            #expect(list.remove(from: .front) == 1)
            #expect(list.remove(from: .front) == 2)
            #expect(list.remove(from: .front) == 3)
        }

        @Test
        func `singly-linked removeBack walks`() throws {
            var list: SinglyLinked<Int> = .init(minimumCapacity: 4)
            try list.insert(1, at: .back)
            try list.insert(2, at: .back)
            try list.insert(3, at: .back)
            #expect(list.remove(from: .back) == 3)
            #expect(list.remove(from: .back) == 2)
            #expect(list.remove(from: .back) == 1)
            #expect(list.remove(from: .back) as Int? == nil)
            let empty = list.isEmpty
            #expect(empty)
        }

        @Test
        func `forEach traverses front to back`() throws {
            let list: DoublyLinked<Int> = try .init([10, 20, 30], minimumCapacity: 4)
            var visited: [Int] = []
            list.forEach { (e: borrowing Int) in visited.append(copy e) }
            #expect(visited == [10, 20, 30])
        }

        @Test
        func `forEachReversed traverses back to front`() throws {
            let list: DoublyLinked<Int> = try .init([10, 20, 30], minimumCapacity: 4)
            var visited: [Int] = []
            list.forEach(from: .back) { (e: borrowing Int) in visited.append(copy e) }
            #expect(visited == [30, 20, 10])
        }

        @Test
        func `peekFront and peekBack`() throws {
            let list: DoublyLinked<Int> = try .init([10, 20, 30], minimumCapacity: 4)
            let front = list.peek(at: .front) { (e: borrowing Int) in copy e }
            let back = list.peek(at: .back) { (e: borrowing Int) in copy e }
            #expect(front == 10)
            #expect(back == 30)
            let c = list.count
            #expect(c == 3)
        }

        @Test
        func `growth preserves elements and order`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 2)
            try list.insert(1, at: .back)
            try list.insert(2, at: .back)
            let full = list.isFull
            #expect(full)
            list.reserve(minimum: 8)
            let cap = list.capacity
            #expect(cap >= 8)
            try list.insert(3, at: .back)
            var visited: [Int] = []
            list.forEach { (e: borrowing Int) in visited.append(copy e) }
            #expect(visited == [1, 2, 3])
            #expect(list.remove(from: .back) == 3)
            #expect(list.remove(from: .front) == 1)
        }

        @Test
        func `reserveAdditionalCapacity grows relative to count`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 2)
            try list.insert(1, at: .back)
            list.reserve(additional: 7)
            let cap = list.capacity
            #expect(cap >= 8)
            let c = list.count
            #expect(c == 1)
        }

        @Test
        func `insert past capacity throws capacityExceeded`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 2)
            try list.insert(1, at: .back)
            try list.insert(2, at: .back)
            var didThrow = false
            do throws(DoublyLinked<Int>.Error) {
                try list.insert(3, at: .back)
            } catch {
                didThrow = error == .capacityExceeded
            }
            #expect(didThrow)
            let c = list.count
            #expect(c == 2)
        }

        @Test
        func `removeAll clears list and the store is reusable`() throws {
            var list: DoublyLinked<Int> = try .init([1, 2, 3], minimumCapacity: 4)
            list.removeAll()
            let c = list.count
            let empty = list.isEmpty
            #expect(c == 0)
            #expect(empty)
            try list.insert(9, at: .back)
            #expect(list.remove(from: .front) == 9)
        }

        @Test
        func `count tracks inserts and removes`() throws {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            let c0 = list.count
            #expect(c0 == 0)
            try list.insert(1, at: .front)
            try list.insert(2, at: .back)
            let c2 = list.count
            #expect(c2 == 2)
            _ = list.remove(from: .front) as Int?
            let c1 = list.count
            #expect(c1 == 1)
            _ = list.remove(from: .back) as Int?
            let cEnd = list.count
            let empty = list.isEmpty
            #expect(cEnd == 0)
            #expect(empty)
        }

        @Test
        func `teardown destroys every live element exactly once`() throws {
            Probe.reset()
            do {
                var list: DoublyLinked<Item> = .init(minimumCapacity: 4)
                try list.insert(Item(1, value: 10), at: .back)
                try list.insert(Item(2, value: 20), at: .back)
                try list.insert(Item(3, value: 30), at: .front)
                let mid = Probe.destroyed
                #expect(mid.isEmpty)
            }
            let ds = Probe.destroyedSorted
            #expect(ds == [1, 2, 3])
        }

        @Test
        func `removed element is destroyed by the caller, not the oracle`() throws {
            Probe.reset()
            do {
                var list: DoublyLinked<Item> = .init(minimumCapacity: 4)
                try list.insert(Item(7, value: 70), at: .back)
                try list.insert(Item(8, value: 80), at: .back)
                guard let taken = list.remove(from: .front) as Item? else {
                    Issue.record("expected an element")
                    return
                }
                let tid = taken.id
                #expect(tid == 7)
                let dMid = Probe.destroyed
                #expect(dMid.isEmpty)
                _ = consume taken
                let dTaken = Probe.destroyedSorted
                #expect(dTaken == [7])
            }
            let ds = Probe.destroyedSorted
            #expect(ds == [7, 8])
        }

        @Test
        func `move-only elements flow through insert, peek, remove`() throws {
            Probe.reset()
            do {
                var list: SinglyLinked<Item> = .init(minimumCapacity: 2)
                try list.insert(Item(4, value: 40), at: .front)
                let v = list.peek(at: .front) { (e: borrowing Item) in e.value }
                #expect(v == 40)
                guard let taken = list.remove(from: .front) as Item? else {
                    Issue.record("expected an element")
                    return
                }
                let tv = taken.value
                #expect(tv == 40)
                _ = consume taken
            }
            let ds = Probe.destroyedSorted
            #expect(ds == [4])
        }

        @Test
        func `push grows past capacity at both ends`() {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 1)
            list.push(2, to: .back)
            list.push(1, to: .front)
            list.push(3, to: .back)
            #expect(list.count == 3)
            #expect(list.capacity >= 3)
            #expect(list.remove(from: .front) == 1)
            #expect(list.remove(from: .front) == 2)
            #expect(list.remove(from: .front) == 3)
        }
    }
#endif
