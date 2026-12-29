#if Linear
    import Buffer_Linear
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Span
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Dense = Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Int>
    private typealias Numbers = Buffer<Dense>.Linear

    private func elements(of buffer: borrowing Numbers) -> [Int] {
        var elements: [Int] = []
        buffer.forEach { elements.append($0) }
        return elements
    }

    private func elements(of buffer: borrowing Numbers.Bounded) -> [Int] {
        var elements: [Int] = []
        buffer.forEach { elements.append($0) }
        return elements
    }

    @Suite
    struct `Buffer.Linear Capacity Tests` {

        @Test
        func `a checked capacity makes, reserves and reallocates that many slots`() throws {
            var buffer = Numbers(minimumCapacity: try Dense.Capacity(3))
            #expect(buffer.capacity == 3)
            buffer.append(1)
            buffer.reserve(minimum: try Dense.Capacity(2))
            #expect(buffer.capacity == 3)
            buffer.reserve(minimum: try Dense.Capacity(6))
            #expect(buffer.capacity == 6)
            buffer.reallocate(capacity: try Dense.Capacity(0))
            #expect(buffer.capacity == 1)
            #expect(elements(of: buffer) == [1])
        }

        @Test
        func `a clone has the checked capacity, and never fewer slots than elements`() throws {
            var buffer = Numbers()
            buffer.append(contentsOf: [1, 2, 3])
            let wide = buffer.clone(capacity: try Dense.Capacity(5))
            let narrow = buffer.clone(capacity: try Dense.Capacity(1))
            #expect(wide.capacity == 5)
            #expect(narrow.capacity == 3)
            #expect(elements(of: wide) == [1, 2, 3])
            #expect(elements(of: narrow) == [1, 2, 3])
        }

        @Test
        func `a checked count of new elements is written, appended and put in place of others`() throws {
            var buffer = Numbers(capacity: try Dense.Capacity(2)) { output in
                output.append(1)
                output.append(2)
            }
            buffer.append(addingCapacity: try Dense.Capacity(2)) { output in
                output.append(3)
                output.append(4)
            }
            let replaced = buffer.replace(range: 1..<2, upTo: try Dense.Capacity(3)) { output in
                output.append(7)
                output.append(8)
                output.append(9)
            }
            #expect(replaced)
            #expect(elements(of: buffer) == [1, 7, 8, 9, 3, 4])
        }

        @Test
        func `a bounded buffer keeps the checked capacity`() throws {
            var buffer = Numbers.Bounded(minimumCapacity: try Dense.Capacity(2))
            #expect(buffer.append(1) == nil)
            #expect(buffer.append(2) == nil)
            #expect(buffer.append(3) == 3)
            #expect(buffer.clone(capacity: try Dense.Capacity(4)).capacity == 4)
            buffer.reallocate(capacity: try Dense.Capacity(3))
            #expect(buffer.capacity == 3)
            #expect(elements(of: buffer) == [1, 2])
        }

        @Test
        func `a bounded buffer is filled up to the checked capacity`() throws {
            let written = Numbers.Bounded(capacity: try Dense.Capacity(3)) { output in output.append(5) }
            #expect(written.capacity == 3)
            #expect(elements(of: written) == [5])
            let counted = Numbers.Bounded(minimumCapacity: try Dense.Capacity(2), initializingCount: 1) { output in
                output.append(6)
            }
            #expect(counted.capacity == 2)
            #expect(elements(of: counted) == [6])
            let built = try Numbers.Bounded(minimumCapacity: try Dense.Capacity(2)) {
                1
                2
            }
            #expect(elements(of: built) == [1, 2])
            #expect(throws: Numbers.Bounded.Error.capacityExceeded) {
                _ = try Numbers.Bounded(minimumCapacity: try Dense.Capacity(1)) {
                    1
                    2
                }
            }
        }

        @Test
        func `a bounded buffer of more elements than the address space holds throws`() {
            #expect(throws: Numbers.Bounded.Error.overflow) { _ = try Numbers.Bounded([1], capacity: .max) }
        }
    }
#endif
