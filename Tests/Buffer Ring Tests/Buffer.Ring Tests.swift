#if Ring
    import Buffer_Ring
    import Buffer_Test_Support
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
    struct `Buffer.Ring Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Buffer.Ring Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Ring Tests`.Unit {

        @Test
        func `FIFO ordering`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            buffer.push(10, to: .back)
            buffer.push(20, to: .back)
            buffer.push(30, to: .back)

            #expect(buffer.count.underlying.rawValue == 3)

            #expect(buffer.pop(from: .front) == 10)
            #expect(buffer.pop(from: .front) == 20)
            #expect(buffer.pop(from: .front) == 30)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `wrap-around behavior`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )

            let cap = buffer.capacity.underlying.rawValue
            var i: UInt = 0
            while i < cap {
                buffer.push(Int(i), to: .back)
                i += 1
            }
            let bufferIsFull = buffer.isFull
            #expect(bufferIsFull)

            _ = buffer.pop(from: .front)
            _ = buffer.pop(from: .front)
            buffer.push(100, to: .back)
            buffer.push(200, to: .back)

            #expect(buffer.pop(from: .front) == 2)
            #expect(buffer.pop(from: .front) == 3)
        }

        @Test
        func `growth doubles capacity`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 2
            )
            let originalCap = buffer.capacity

            var i = 0
            let needed = Int(originalCap.underlying.rawValue) + 1
            while i < needed {
                buffer.push(i * 10, to: .back)
                i += 1
            }

            #expect(buffer.capacity.underlying.rawValue > originalCap.underlying.rawValue)

            i = 0
            while i < needed {
                #expect(buffer.pop(from: .front) == i * 10)
                i += 1
            }
        }

        @Test
        func `slotCapacity invariant — capacity from storage, not request`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 3
            )

            #expect(buffer.capacity.underlying.rawValue >= 3)
        }

        @Test
        func `drain removes all elements in FIFO order`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            var drained: [Int] = []
            buffer.drain { drained.append($0) }
            #expect(drained == [10, 20, 30])
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `removeAll clears buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([1, 2, 3])
            buffer.removeAll()
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            #expect(buffer.count.underlying.rawValue == 0)
        }

        @Test
        func `reserveCapacity grows if needed`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 2
            )
            buffer.reserve(minimum: .init(_unchecked: Cardinal(UInt(100))))
            #expect(buffer.capacity.underlying.rawValue >= 100)
        }

        @Test
        func `peek at the front and the back (Copyable)`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])

            let bufferPeekFront = buffer.peek(at: .front)
            #expect(bufferPeekFront == 10)
            let bufferPeekBack = buffer.peek(at: .back)
            #expect(bufferPeekBack == 30)
        }

        @Test
        func `pushFront and popBack (deque behavior)`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            buffer.push(10, to: .front)
            buffer.push(20, to: .front)

            #expect(buffer.pop(from: .back) == 10)
            #expect(buffer.pop(from: .back) == 20)
        }

        @Test
        func `Iterator iteration (Copyable)`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])

            var collected: [Int] = []
            buffer.forEach { collected.append($0) }
            #expect(collected == [10, 20, 30])
        }

        @Test
        func `single element`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 1
            )
            buffer.push(42, to: .back)
            #expect(buffer.count.underlying.rawValue == 1)
            #expect(buffer.pop(from: .front) == 42)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `withFront borrows first element`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            let value = buffer.peek(at: .front) { $0 }
            #expect(value == 10)
            #expect(buffer.count.underlying.rawValue == 3)
        }

        @Test
        func `withBack borrows last element`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            let value = buffer.peek(at: .back) { $0 }
            #expect(value == 30)
            #expect(buffer.count.underlying.rawValue == 3)
        }

        @Test
        func `forEach visits all elements in FIFO order`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            var visited: [Int] = []
            buffer.forEach { visited.append($0) }
            #expect(visited == [10, 20, 30])
        }

        @Test
        func `checkpoint saves current position`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            let cp = buffer.checkpoint
            #expect(cp.count.underlying.rawValue == 3)
        }

        @Test
        func `compact reclaims unused capacity`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 100
            )
            buffer.push(1, to: .back)
            buffer.push(2, to: .back)
            buffer.compact()
            #expect(buffer.capacity.underlying.rawValue <= 4)
            #expect(buffer.pop(from: .front) == 1)
            #expect(buffer.pop(from: .front) == 2)
        }

        @Test
        func `array initialization records the logical count`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            #expect(buffer.count.underlying.rawValue == 3)
        }
    }

    extension `Buffer.Ring Tests`.`Edge Case` {

        @Test
        func `empty buffer operations`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            #expect(buffer.count.underlying.rawValue == 0)
            let bufferIsFull = buffer.isFull
            #expect(!bufferIsFull)
        }

        @Test
        func `push to the back on empty, then pop from the front`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            buffer.push(42, to: .back)
            #expect(buffer.pop(from: .front) == 42)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `checkpoint on empty buffer`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            let cp = buffer.checkpoint
            #expect(cp.count.underlying.rawValue == 0)
        }

        @Test
        func `reserveCapacity with zero is no-op`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            let originalCap = buffer.capacity
            buffer.reserve(minimum: .zero)
            #expect(buffer.capacity == originalCap)
        }

        @Test
        func `compact on already-compact buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                1, 2, 3, 4,
            ])
            buffer.compact()

            #expect(buffer.count.underlying.rawValue == 4)
            #expect(buffer.pop(from: .front) == 1)
        }
    }

    extension `Buffer.Ring Tests`.Integration {

        @Test
        func `interleaved push/pop maintains order`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 4
            )
            buffer.push(1, to: .back)
            buffer.push(2, to: .back)
            #expect(buffer.pop(from: .front) == 1)
            buffer.push(3, to: .back)
            #expect(buffer.pop(from: .front) == 2)
            #expect(buffer.pop(from: .front) == 3)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `checkpoint restore skips intermediate elements`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 8
            )
            buffer.push(10, to: .back)
            buffer.push(20, to: .back)
            let cp = buffer.checkpoint
            buffer.push(30, to: .back)
            buffer.push(40, to: .back)

            buffer.restore(to: cp)
            #expect(buffer.count.underlying.rawValue == 2)
            #expect(buffer.pop(from: .front) == 10)
            #expect(buffer.pop(from: .front) == 20)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `drain then reuse buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([
                10, 20, 30,
            ])
            buffer.drain { _ in }
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)

            buffer.push(40, to: .back)
            buffer.push(50, to: .back)
            #expect(buffer.pop(from: .front) == 40)
            #expect(buffer.pop(from: .front) == 50)
        }

        @Test
        func `multipass re-iterate`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring([1, 2, 3])

            var first: [Int] = []
            buffer.forEach { first.append($0) }

            var collected: [Int] = []
            buffer.forEach { collected.append($0) }
            #expect(first == [1, 2, 3])
            #expect(collected == [1, 2, 3])
        }

        @Test
        func `consuming scalar over wrapped ring is FIFO`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 8
            )
            (0..<8).forEach { i in buffer.push(i, to: .back) }
            for _ in 0..<5 { _ = buffer.pop(from: .front) }
            (100..<104).forEach { i in buffer.push(i, to: .back) }

            var collected: [Int] = []
            buffer.drain { collected.append($0) }
            #expect(collected == [5, 6, 7, 100, 101, 102, 103])
        }

        @Test
        func `consuming scalar with head offset, no wrap, is FIFO`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring(
                minimumCapacity: 8
            )
            (0..<4).forEach { i in buffer.push(i, to: .back) }
            for _ in 0..<2 { _ = buffer.pop(from: .front) }

            var collected: [Int] = []
            buffer.drain { collected.append($0) }
            #expect(collected == [2, 3])
        }
    }
#endif
