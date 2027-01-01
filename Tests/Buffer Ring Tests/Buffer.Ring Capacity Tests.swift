#if Ring
    import Buffer_Ring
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
    private typealias Ring = Buffer<Dense>.Ring

    private func elements(of ring: borrowing Ring) -> [Int] {
        var elements: [Int] = []
        ring.forEach { elements.append($0) }
        return elements
    }

    private func capacity(of ring: consuming Ring.Bounded?) -> Tagged<Int, Cardinal>? {
        guard let ring else { return nil }
        return ring.capacity
    }

    @Suite
    struct `Buffer.Ring Capacity Tests` {

        @Test
        func `a checked capacity makes, reserves and reallocates that many slots`() throws {
            var ring = Ring(minimumCapacity: try Dense.Capacity(3))
            #expect(ring.capacity == 3)
            ring.push(1, to: .back)
            ring.reserve(minimum: try Dense.Capacity(2))
            #expect(ring.capacity == 3)
            ring.reserve(minimum: try Dense.Capacity(6))
            #expect(ring.capacity == 6)
            ring.reallocate(capacity: try Dense.Capacity(0))
            #expect(ring.capacity == 1)
            #expect(elements(of: ring) == [1])
        }

        @Test
        func `a clone has the checked capacity, and never fewer slots than elements`() throws {
            var ring = Ring()
            ring.push(1, to: .back)
            ring.push(2, to: .back)
            let wide = ring.clone(capacity: try Dense.Capacity(5))
            let narrow = ring.clone(capacity: try Dense.Capacity(1))
            #expect(wide.capacity == 5)
            #expect(narrow.capacity == 2)
            #expect(elements(of: narrow) == [1, 2])
        }

        @Test
        func `a clone of a bounded ring has the checked capacity, and never fewer slots than elements`() throws {
            let ring = try Ring.Bounded([1, 2], capacity: 3)
            #expect(ring.clone(capacity: try Dense.Capacity(5)).capacity == 5)
            #expect(ring.clone(capacity: try Dense.Capacity(1)).capacity == 2)
            #expect(ring.clone().capacity == 3)
        }

        @Test
        func `a checked count of new elements goes to either end or in place of others`() throws {
            var ring = Ring()
            ring.append(upTo: try Dense.Capacity(2)) { output in
                output.append(2)
                output.append(3)
            }
            ring.prepend(upTo: try Dense.Capacity(1)) { output in output.append(1) }
            let replaced = ring.replace(range: 1..<2, upTo: try Dense.Capacity(2)) { output in
                output.append(7)
                output.append(8)
            }
            #expect(replaced)
            #expect(elements(of: ring) == [1, 7, 8, 3])
        }

        @Test
        func `a bounded ring keeps the checked capacity`() throws {
            var ring = Ring.Bounded(minimumCapacity: try Dense.Capacity(2))
            #expect(ring.capacity == 2)
            ring.reallocate(capacity: try Dense.Capacity(4))
            #expect(ring.capacity == 4)
            #expect(capacity(of: Ring.Bounded(minimumCapacity: try Dense.Capacity(3), head: 2)) == 3)
            #expect(capacity(of: Ring.Bounded(minimumCapacity: try Dense.Capacity(3), head: 3)) == nil)
        }

        @Test
        func `a bounded ring is built up to the checked capacity`() throws {
            let built = try Ring.Bounded(minimumCapacity: try Dense.Capacity(2)) {
                1
                2
            }
            #expect(built.count == 2)
            #expect(throws: Ring.Bounded.Error.capacityExceeded) {
                _ = try Ring.Bounded(minimumCapacity: try Dense.Capacity(1)) {
                    1
                    2
                }
            }
        }

        @Test
        func `a bounded ring of more elements than the address space holds throws`() {
            #expect(throws: Ring.Bounded.Error.overflow) { _ = try Ring.Bounded([1], capacity: .max) }
        }
    }
#endif
