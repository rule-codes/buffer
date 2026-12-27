#if Linked
    import Buffer
    import Buffer_Linked
    import Buffer_Test_Support
    import Index
    import Memory
    import Storage
    import Testing

    private typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>
    private typealias Unlinked = Buffer<Pool.Generational<Buffer<Int>.Node<0>>>.Linked<0>
    private typealias UnlinkedShared = Buffer<Buffer<Pool.Generational<Buffer<Int>.Node<0>>>.Shared>.Linked<0>
    private typealias SharedUnique = Buffer<Buffer<Pool.Generational<Buffer<Unique>.Node<2>>>.Shared>.Linked<2>

    private struct Unique: ~Copyable {
        let value: Int
    }

    private func forward<let N: Int>(_ list: borrowing Buffer<Pool.Generational<Buffer<Int>.Node<N>>>.Linked<N>) -> [Int] {
        var elements: [Int] = []
        list.forEach(from: .front) { (element: borrowing Int) in elements.append(copy element) }
        return elements
    }

    private func backward<let N: Int>(_ list: borrowing Buffer<Pool.Generational<Buffer<Int>.Node<N>>>.Linked<N>) -> [Int] {
        var elements: [Int] = []
        list.forEach(from: .back) { (element: borrowing Int) in elements.append(copy element) }
        return elements
    }

    @Suite
    struct `Buffer.Linked Links Tests` {

        @Test
        func `a list with one link per node is read from the back too`() throws {
            let list: SinglyLinked<Int> = try .init([1, 2, 3], minimumCapacity: 4)
            #expect(forward(list) == [1, 2, 3])
            #expect(backward(list) == [3, 2, 1])
        }

        @Test
        func `a list read from the back stops where the reader throws`() throws {
            struct Stop: Swift.Error {}
            let list: SinglyLinked<Int> = try .init([1, 2, 3], minimumCapacity: 4)
            var seen: [Int] = []
            var stopped = false
            do throws(Stop) {
                try list.forEach(from: .back) { (element: borrowing Int) throws(Stop) in
                    seen.append(copy element)
                    if element == 2 { throw Stop() }
                }
            } catch {
                stopped = true
            }
            #expect(stopped)
            #expect(seen == [3, 2])
        }

        @Test(arguments: [Buffer<Int>.Position.front, .back])
        func `both directions agree after an element leaves either end`(position: Buffer<Int>.Position) {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            for element in 1...4 { list.push(element, to: .back) }
            _ = list.remove(from: position == .front ? .front : .back) as Int?
            let left = position == .front ? [2, 3, 4] : [1, 2, 3]
            #expect(forward(list) == left)
            #expect(backward(list) == left.reversed())
        }

        @Test
        func `elements pushed to the front are read from the back in the order they came`() {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 4)
            for element in 1...4 { list.push(element, to: .front) }
            #expect(backward(list) == [1, 2, 3, 4])
            #expect(forward(list) == [4, 3, 2, 1])
        }

        @Test
        func `a node without links leaves room for one element and hands the next back`() throws {
            var list = Unlinked(minimumCapacity: 8)
            #expect(list.capacity == 1)
            #expect(list.push(1, to: .back) == nil)
            #expect(list.push(2, to: .back) == 2)
            #expect(list.push(3, to: .front) == 3)
            list.reserve(minimum: 8)
            #expect(list.capacity == 1)
            var refusal: Unlinked.Error?
            do throws(Unlinked.Error) { try list.insert(4, at: .back) } catch { refusal = error }
            #expect(refusal == .capacityExceeded)
            #expect(forward(list) == [1])
            #expect(backward(list) == [1])
            #expect(list.remove(from: .back) == 1)
            let empty = list.isEmpty
            #expect(empty)
        }

        @Test
        func `a shared list whose nodes have no links hands the second element back`() {
            var list = UnlinkedShared(minimumCapacity: 8)
            #expect(list.push(1, to: .back) == nil)
            #expect(list.push(2, to: .back) == 2)
            #expect(list.first() == 1)
            #expect(list.count == 1)
        }
    }

    @Suite
    struct `Buffer.Linked Capacity Tests` {

        @Test
        func `a list made for no elements has room for one`() {
            #expect(DoublyLinked<Int>(minimumCapacity: 0).capacity == 1)
            #expect(DoublyLinkedShared<Int>(minimumCapacity: 0).capacity == 1)
            #expect(SharedUnique(minimumCapacity: 0).capacity == 1)
        }

        @Test
        func `reserving what a list has changes nothing`() {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 6)
            list.reserve(minimum: 6)
            #expect(list.capacity == 6)
            list.reserve(minimum: 2)
            #expect(list.capacity == 6)
            var shared: DoublyLinkedShared<Int> = .init(minimumCapacity: 6)
            shared.reserve(minimum: 6)
            #expect(shared.capacity == 6)
            shared.reserve(additional: 2)
            #expect(shared.capacity == 6)
        }

        @Test
        func `a full list doubles, to four at the least`() {
            var list: DoublyLinked<Int> = .init(minimumCapacity: 1)
            var capacities: [Int] = []
            for element in 0..<5 {
                list.push(element, to: .back)
                capacities.append(list.capacity)
            }
            #expect(capacities == [1, 4, 4, 4, 8])
            list.reserve(minimum: 9)
            #expect(list.capacity == 16)
            list.reserve(minimum: 40)
            #expect(list.capacity == 40)
            #expect(forward(list) == [0, 1, 2, 3, 4])
        }

        @Test(arguments: [Buffer<Int>.Position.front, .back])
        func `inserting at either end of a full list throws and changes nothing`(position: Buffer<Int>.Position) throws {
            var list: DoublyLinked<Int> = try .init([1, 2], minimumCapacity: 2)
            var refusal: DoublyLinked<Int>.Error?
            do throws(DoublyLinked<Int>.Error) {
                try list.insert(3, at: position == .front ? .front : .back)
            } catch {
                refusal = error
            }
            #expect(refusal == .capacityExceeded)
            #expect(forward(list) == [1, 2])
        }
    }
#endif
