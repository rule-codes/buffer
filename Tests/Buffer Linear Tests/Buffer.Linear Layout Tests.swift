#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Memory
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>
    private typealias Linear = Buffer<Column>.Linear
    private typealias Bounded = Linear.Bounded

    private func firstSlot(of span: Swift::Span<Int>) -> UInt {
        span.withUnsafeBufferPointer { UInt(bitPattern: $0.baseAddress) }
    }

    @Suite
    struct `Buffer.Linear Layout Tests` {
        @Test
        func `a growable or bounded buffer over a heap is three words, also as an optional`() {
            let words = 3 * MemoryLayout<Int>.stride
            #expect(MemoryLayout<Linear>.stride == words)
            #expect(MemoryLayout<Linear?>.stride == words)
            #expect(MemoryLayout<Bounded>.stride == words)
            #expect(MemoryLayout<Bounded?>.stride == words)
        }

        @Test
        func `every empty buffer of an element type has the same first slot`() {
            let first = Linear()
            let second = Linear()
            let bounded = Bounded(minimumCapacity: .init(clamping: .zero))
            #expect(firstSlot(of: first.span) != 0)
            #expect(firstSlot(of: first.span) == firstSlot(of: second.span))
            #expect(firstSlot(of: first.span) == firstSlot(of: bounded.span))
        }

        @Test(arguments: [0, 1, 3, 100] as [UInt])
        func `a requested capacity is given exactly`(requested: UInt) {
            let capacity = Tagged<Int, Cardinal>(requested)
            let linear = Linear(minimumCapacity: .init(clamping: capacity))
            let bounded = Bounded(minimumCapacity: .init(clamping: capacity))
            #expect(linear.capacity == capacity)
            #expect(bounded.capacity == capacity)
        }

        @Test
        func `a capacity of zero shares the empty first slot and leaves it on growth`() {
            let empty = Linear()
            var buffer = Linear(minimumCapacity: .init(clamping: 4))
            #expect(firstSlot(of: buffer.span) != firstSlot(of: empty.span))
            buffer.reallocate(capacity: .init(clamping: .zero))
            #expect(buffer.capacity == .zero)
            #expect(firstSlot(of: buffer.span) == firstSlot(of: empty.span))
            buffer.append(1)
            #expect(buffer.capacity == .one)
            #expect(firstSlot(of: buffer.span) != firstSlot(of: empty.span))
        }
    }
#endif
