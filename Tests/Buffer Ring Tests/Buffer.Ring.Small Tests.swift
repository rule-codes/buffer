#if Ring
    import Buffer_Ring
    import Cardinal
    import Carrier
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Property
    import Storage
    import Store
    import Tagged
    import Testing

    @Suite
    struct `Buffer.Ring.Small Tests` {

        typealias SmallColumn = Storage<Memory.Allocator<Memory.Small<64>>>.Contiguous<Int>
    }

    extension `Buffer.Ring.Small Tests` {

        @Test
        func `construct + enqueue (form-2, inline→heap spill) + drain via pop from the front (form-1)`() {

            var ring = Buffer<SmallColumn>.Ring(minimumCapacity: 4)

            (1...16).forEach { value in
                ring.push(value, to: .back)
            }
            #expect(ring.count.underlying.rawValue == 16)

            var expected = 1
            while ring.count > .zero {
                let element = ring.pop(from: .front)
                #expect(element == expected)
                expected += 1
            }
            #expect(expected == 17)
        }

        @Test
        func `consuming .drain (form-1) over Memory.Small<64>`() {
            var ring = Buffer<SmallColumn>.Ring(minimumCapacity: 2)
            ring.push(100, to: .back)
            ring.push(200, to: .back)
            ring.push(300, to: .back)
            #expect(ring.count.underlying.rawValue == 3)

            var seen: [Int] = []
            ring.drain { seen.append($0) }
            #expect(seen == [100, 200, 300])
            #expect(ring.count == .zero)
        }

        @Test
        func `static seam ops (form-1) over a Memory.Small<64> substrate`() {
            let capacity: Tagged<Int, Cardinal> = 8
            var header = Buffer<SmallColumn>.Ring.Header(capacity: capacity)
            var storage = SmallColumn.create(minimumCapacity: capacity)

            Buffer<SmallColumn>.Ring.push(1, to: .back, header: &header, storage: &storage)
            Buffer<SmallColumn>.Ring.push(2, to: .back, header: &header, storage: &storage)
            #expect(header.count.underlying.rawValue == 2)

            let first = Buffer<SmallColumn>.Ring.pop(from: .front, header: &header, storage: &storage)
            #expect(first == 1)

            Buffer<SmallColumn>.Ring.deinitialize(header: &header, storage: &storage)
            let headerIsEmpty = header.isEmpty
            #expect(headerIsEmpty)

            storage.initialization = .empty
        }
    }
#endif
