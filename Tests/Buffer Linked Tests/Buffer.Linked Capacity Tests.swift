#if Linked
    import Buffer
    import Buffer_Linked
    import Buffer_Test_Support
    import Index
    import Memory
    import Storage
    import Testing

    private typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>
    private typealias SharedUnique = Buffer<Buffer<Pool.Generational<Buffer<Unique>.Node<2>>>.Shared>.Linked<2>

    private struct Unique: ~Copyable {
        let value: Int
    }

    @Suite
    struct `Buffer.Linked Capacity Tests` {

        @Test
        func `a list made for no elements has room for one`() throws {
            #expect(try DoublyLinked<Int>(minimumCapacity: 0).capacity == 1)
            #expect(try DoublyLinkedShared<Int>(minimumCapacity: 0).capacity == 1)
            #expect(try SharedUnique(minimumCapacity: 0).capacity == 1)
        }

        @Test
        func `a shared list for more move-only elements than the address space holds throws`() {
            var refusal: SharedUnique.Error?
            do throws(SharedUnique.Error) {
                let list = try SharedUnique(minimumCapacity: .init(UInt(Int.max)))
                #expect(list.capacity == 0)
            } catch {
                refusal = error
            }
            #expect(refusal == .overflow)
        }

        @Test
        func `reserving what a list has changes nothing`() throws {
            var list: DoublyLinked<Int> = try .init(minimumCapacity: 6)
            try list.reserve(minimum: 6)
            #expect(list.capacity == 6)
            try list.reserve(minimum: 2)
            #expect(list.capacity == 6)
            var shared: DoublyLinkedShared<Int> = try .init(minimumCapacity: 6)
            try shared.reserve(minimum: 6)
            #expect(shared.capacity == 6)
            try shared.reserve(additional: 2)
            #expect(shared.capacity == 6)
        }

        @Test
        func `a full list doubles, to four at the least`() throws {
            var list: DoublyLinked<Int> = try .init(minimumCapacity: 1)
            var capacities: [Int] = []
            for element in 0..<5 {
                list.push(element, to: .back)
                capacities.append(list.capacity)
            }
            #expect(capacities == [1, 4, 4, 4, 8])
            try list.reserve(minimum: 9)
            #expect(list.capacity == 16)
            try list.reserve(minimum: 40)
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
