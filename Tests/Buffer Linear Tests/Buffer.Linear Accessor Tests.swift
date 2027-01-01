#if Linear
    import Buffer
    import Buffer_Linear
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
    private typealias Growable = Buffer<Column>.Linear
    private typealias Bounded = Buffer<Column>.Linear.Bounded

    private func growable(_ elements: [Int]) -> Growable {
        var buffer = Growable(minimumCapacity: .init(clamping: 4))
        for element in elements { buffer.append(element) }
        return buffer
    }

    private func bounded(_ elements: [Int]) -> Bounded {
        var buffer = Bounded(minimumCapacity: .init(clamping: 4))
        for element in elements { _ = buffer.append(element) }
        return buffer
    }

    @Suite
    struct `Buffer.Linear Accessor Tests` {

        @Test
        func `growable remove, replace, front, back and fullness`() {
            var buffer = growable([1, 2, 3, 4])
            #expect(buffer.isFull == true)
            #expect(buffer.front == 1)
            #expect(buffer.back == 4)
            #expect(buffer.remove(at: 1) == 2)
            #expect(buffer.replace(at: 0, with: 9) == 1)
            #expect(buffer.front == 9)
            #expect(buffer.count == 3)
            #expect(buffer.isFull == false)
            buffer.removeAll()
            #expect(buffer.isEmpty == true)
        }

        @Test
        func `the store seam appends at the back and retracts from it`() {
            var buffer = growable([1])
            buffer.initialize(at: 1, to: 2)
            #expect(buffer.back == 2)
            #expect(buffer.move(at: 1) == 2)
            #expect(buffer.count == 1)
        }

        @Test
        func `the ledger setter retracts the count to the moved prefix`() {
            var buffer = growable([1, 2])
            buffer.initialization = .one(0..<1)
            #expect(buffer.count == 1)
            #expect(buffer.substrate[0] == 1)
        }

        @Test
        func `iterators visit the elements in order`() {
            let buffer = growable([1, 2, 3])
            var chunk = buffer.iterableMakeIterator()
            var seen: [Int] = []
            while let element = chunk.next() { seen.append(element) }
            #expect(seen == [1, 2, 3])
            var scalar = growable([4, 5]).sequenceableMakeIterator()
            #expect(scalar.next() == 4)
            #expect(scalar.next() == 5)
            #expect(scalar.next() == nil)
        }

        @Test
        func `unsafe buffer pointer covers the initialized prefix`() {
            let buffer = growable([1, 2, 3])
            let sum = unsafe buffer.withUnsafeBufferPointer { pointer in unsafe pointer.reduce(0, +) }
            #expect(sum == 6)
        }

        @Test
        func `builder accepts a void first block and a sequence expression`() {
            let empty = Growable.Builder.buildPartialBlock(first: ()) as Growable
            #expect(empty.isEmpty == true)
            let spread = Growable.Builder.buildExpression([1, 2]) as Growable
            #expect(spread.count == 2)
        }

        @Test
        func `bounded remove, replace, swap, truncate, front and back`() {
            var buffer = bounded([1, 2, 3, 4])
            #expect(buffer.front == 1)
            #expect(buffer.back == 4)
            #expect(buffer.remove(at: 1) == 2)
            #expect(buffer.replace(at: 0, with: 9) == 1)
            let done = buffer.swap(at: 0, with: 2)
            #expect(done)
            #expect(buffer.front == 4)
            #expect(buffer.back == 9)
            buffer.truncate(to: 1)
            #expect(buffer.count == 1)
            buffer.removeAll()
            #expect(buffer.isEmpty == true)
        }

        @Test
        func `bounded spans, subscript and traversal read the same elements`() {
            var buffer = bounded([1, 2, 3])
            #expect(buffer.span[1] == 2)
            var mutable = buffer.mutableSpan()
            mutable[0] = 7
            #expect(buffer[0] == 7)
            buffer[0] += 1
            #expect(buffer[0] == 8)
            var seen: [Int] = []
            buffer.forEach { seen.append($0) }
            #expect(seen == [8, 2, 3])
            let sum = unsafe buffer.withUnsafeBufferPointer { pointer in unsafe pointer.reduce(0, +) }
            #expect(sum == 13)
        }

        @Test
        func `bounded iterators and array init`() throws {
            let source = bounded([1, 2])
            var chunk = source.iterableMakeIterator()
            #expect(chunk.next() == 1)
            var scalar = bounded([3]).sequenceableMakeIterator()
            #expect(scalar.next() == 3)
            #expect(scalar.next() == nil)
            let made = try Bounded([5, 6], capacity: 3)
            #expect(made.back == 6)
        }
    }
#endif
