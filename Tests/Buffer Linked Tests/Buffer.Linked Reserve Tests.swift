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
        func `reserving additional room grows past the initial capacity`() {
            var list = SinglyLinkedShared<Int>(minimumCapacity: 1)
            list.push(1, to: .back)
            list.reserve(additional: 7)
            #expect(list.capacity >= 8)
        }

        @Test
        func `a shared list takes noncopyable elements`() {
            var list = Buffer<
                Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Buffer<Unique>.Node<1>>>.Shared
            >.Linked<1>(minimumCapacity: 1)
            list.push(Unique(value: 1), to: .back)
            #expect(list.count == 1)
        }

        @Test
        func `a list whose capacity does not fit in the address space is refused`() async {
            await #expect(processExitsWith: .failure) {
                _ = SinglyLinkedShared<Int>(minimumCapacity: Index<Int>.Count(UInt(Int.max))).count
            }
        }
    }
#endif
