#if Ring
    import Buffer
    import Buffer_Ring
    import Buffer_Test_Support
    import Cardinal
    import Index
    import Memory
    import Memory_Small
    import Ordinal
    import Storage
    import Store
    import Tagged
    import Testing

    private typealias Column = Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>
    private typealias Growable = Buffer<Column>.Ring
    private typealias Bounded = Buffer<Column>.Ring.Bounded

    private func growable(_ elements: [Int]) -> Growable {
        var buffer = Growable(minimumCapacity: Tagged<Int, Cardinal>(4))
        for element in elements { buffer.push(element, to: .back) }
        return buffer
    }

    @Suite
    struct `Buffer.Ring Accessor Tests` {

        @Test
        func `front and back follow the ring ends`() {
            let buffer = growable([1, 2, 3])
            #expect(buffer.front == 1)
            #expect(buffer.back == 3)
            #expect(buffer.substrate.capacity >= 3)
        }

        @Test
        func `a ring without a requested capacity starts empty`() {
            let buffer = Growable()
            #expect(buffer.isEmpty == true)
        }

        @Test
        func `bounded ring pops from the back and reads both ends`() {
            var buffer = Bounded(minimumCapacity: Tagged<Int, Cardinal>(4))
            _ = buffer.push(1, to: .back)
            _ = buffer.push(2, to: .back)
            _ = buffer.push(3, to: .back)
            #expect(buffer.front == 1)
            #expect(buffer.back == 3)
            #expect(buffer.pop(from: .back) == 3)
            #expect(buffer.back == 2)
        }

        @Test
        func `copy linearizes a wrapped ring`() {
            var buffer = growable([1, 2, 3, 4])
            _ = buffer.pop(from: .front)
            buffer.push(5, to: .back)
            var destination = Column.create(minimumCapacity: Tagged<Int, Cardinal>(4))
            var header = Growable.Header(capacity: buffer.substrate.capacity)
            header.head = 1
            header.count = 4
            Growable.copy(header: header, source: buffer.substrate, to: &destination)
            #expect((0..<4).map { destination[Index<Int>(_unchecked: Ordinal(UInt($0)))] } == [2, 3, 4, 5])
            destination.deinitialize(range: .zero..<4)
        }

        @Test
        func `an earlier checkpoint sorts after a later one of a shorter ring`() {
            var buffer = growable([1])
            let short = buffer.checkpoint
            buffer.push(2, to: .back)
            let long = buffer.checkpoint
            #expect(long < short)
            #expect(long != short)
            buffer.restore(to: short)
            #expect(buffer.checkpoint == short)
        }

        @Test
        func `static header reports its bounds and initialized slots`() {
            var header = Growable.Header.Static<4>()
            #expect(header.isEmpty)
            #expect(header.isFull == false)
            #expect(Growable.Header.Static<4>.capacity == 4)
            guard case .empty = header.initialization else {
                Issue.record("an empty header has no initialized slots")
                return
            }
            header.count = 4
            #expect(header.isFull)
            guard case .one(let range) = header.initialization else {
                Issue.record("a full header at head zero is one range")
                return
            }
            #expect(range.lowerBound == .zero)
        }

        @Test
        func `iterator visits the elements from front to back`() {
            var buffer = growable([1, 2, 3, 4])
            _ = buffer.pop(from: .front)
            buffer.push(5, to: .back)
            var scalar = buffer.sequenceableMakeIterator()
            var seen: [Int] = []
            while let element = scalar.next() { seen.append(element) }
            #expect(seen == [2, 3, 4, 5])
        }

        @Test
        func `builder accepts a void first block and a sequence expression`() {
            let empty = Growable.Builder.buildPartialBlock(first: ()) as Growable
            #expect(empty.isEmpty == true)
            let spread = Growable.Builder.buildExpression([1, 2]) as Growable
            #expect(spread.count == 2)
        }
    }
#endif
