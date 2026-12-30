#if Linked
    import Buffer
    import Buffer_Linked
    import Buffer_Test_Support
    import Index
    import Memory
    import Storage
    import Testing

    private struct Unique: ~Copyable {
        let value: Int
    }

    @Suite
    struct `Buffer.Linked Reserve Tests` {

        @Test
        func `reserving additional room grows past the initial capacity`() throws {
            var list = try SinglyLinkedShared<Int>(minimumCapacity: 1)
            list.push(1, to: .back)
            try list.reserve(additional: 7)
            #expect(list.capacity >= 8)
        }

        @Test
        func `a shared list takes noncopyable elements`() throws {
            var list = try Buffer<
                Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Unique>.Node<1>>>.Shared
            >.Linked<1>(minimumCapacity: 1)
            list.push(Unique(value: 1), to: .back)
            #expect(list.count == 1)
        }

        @Test
        func `an empty shared list of noncopyable elements opens with four slots`() {
            var list = Buffer<
                Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Unique>.Node<1>>>.Shared
            >.Linked<1>()
            #expect(list.capacity == 4)
            list.push(Unique(value: 1), to: .back)
            #expect(list.count == 1)
        }

        @Test
        func `a list whose capacity does not fit in the address space throws and keeps its elements`() throws {
            let most = Index<Int>.Count(UInt(Int.max))
            #expect(throws: SinglyLinked<Int>.Error.overflow) { _ = try SinglyLinked<Int>(minimumCapacity: most).count }
            #expect(throws: SinglyLinkedShared<Int>.Error.overflow) {
                _ = try SinglyLinkedShared<Int>(minimumCapacity: most).count
            }
            var list = SinglyLinked<Int>()
            var shared = SinglyLinkedShared<Int>()
            list.push(1, to: .back)
            shared.push(1, to: .back)
            #expect(throws: SinglyLinked<Int>.Error.overflow) { try list.reserve(minimum: most) }
            #expect(throws: SinglyLinked<Int>.Error.overflow) { try list.reserve(additional: most) }
            #expect(throws: SinglyLinkedShared<Int>.Error.overflow) { try shared.reserve(minimum: most) }
            #expect(throws: SinglyLinkedShared<Int>.Error.overflow) { try shared.reserve(additional: most) }
            #expect(list.first() == 1)
            #expect(shared.first() == 1)
        }

        @Test
        func `an empty list opens with four slots, and one without links with a single slot`() {
            typealias Pool = Storage<Memory.Allocator<Memory.Heap>.Pool>
            let list = SinglyLinked<Int>()
            let shared = SinglyLinkedShared<Int>()
            let unlinked = Buffer<Pool.Generational<Buffer<Int>.Node<0>>>.Linked<0>()
            #expect(list.capacity == 4)
            #expect(shared.capacity == 4)
            #expect(unlinked.capacity == 1)
        }
    }
#endif
