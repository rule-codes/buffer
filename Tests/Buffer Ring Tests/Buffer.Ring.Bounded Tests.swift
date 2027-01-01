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
    struct `Buffer.Ring.Bounded Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Buffer.Ring.Bounded Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Ring.Bounded Tests`.Unit {

        @Test
        func `an empty ring at a given head wraps its elements from that slot`() {
            guard
                var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                    minimumCapacity: .init(clamping: 5),
                    head: Index<Int>(_unchecked: Ordinal(3))
                )
            else {
                Issue.record("The head lies inside the capacity")
                return
            }
            let capacity = buffer.capacity.underlying.rawValue
            #expect(capacity == 5)

            for element in 0..<4 {
                _ = buffer.push(element, to: .back)
            }
            let head = buffer.head
            #expect(head == Index<Int>(_unchecked: Ordinal(3)))
            let first = buffer.span(from: .zero).count
            #expect(first == 2)

            _ = buffer.pop(from: .front)
            _ = buffer.pop(from: .front)
            let wrapped = buffer.head
            #expect(wrapped == .zero)
        }

        @Test(arguments: [4, 5, 7], 0...4)
        func `rotating brings the element at an index to the front and keeps the cyclic order`(
            capacity: UInt,
            offset: Int
        ) throws {
            for start in 0..<capacity {
                guard
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                        minimumCapacity: .init(clamping: Tagged<Int, Cardinal>(_unchecked: Cardinal(capacity))),
                        head: Index<Int>(_unchecked: Ordinal(start))
                    )
                else {
                    Issue.record("The head lies inside the capacity")
                    return
                }
                for element in 0..<4 {
                    _ = buffer.push(element, to: .back)
                }
                #expect(buffer.rotate(to: Index<Int>(_unchecked: Ordinal(UInt(offset)))) == true)
                var elements: [Int] = []
                buffer.forEach { elements.append($0) }
                #expect(elements == (0..<4).map { ($0 + offset) % 4 })
            }
        }

        @Test
        func `full rejection — push to the back returns element when full`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 2)
            )
            let cap = buffer.capacity.underlying.rawValue

            var i: UInt = 0
            while i < cap {
                let rejected = buffer.push(Int(i), to: .back)
                #expect(rejected == nil)
                i += 1
            }
            let bufferIsFull = buffer.isFull
            #expect(bufferIsFull)

            let rejected = buffer.push(999, to: .back)
            #expect(rejected == 999)
        }

        @Test
        func `full rejection — pushFront returns element when full`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 2)
            )
            let cap = buffer.capacity.underlying.rawValue

            var i: UInt = 0
            while i < cap {
                _ = buffer.push(Int(i), to: .back)
                i += 1
            }

            let rejected = buffer.push(999, to: .front)
            #expect(rejected == 999)
        }

        @Test
        func `peek at the front and the back (Copyable)`() throws {
            let buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring
                .Bounded([10, 20, 30], capacity: 4)

            let bufferPeekFront = buffer.peek(at: .front)
            #expect(bufferPeekFront == 10)
            let bufferPeekBack = buffer.peek(at: .back)
            #expect(bufferPeekBack == 30)
        }

        @Test
        func `removeAll clears buffer`() throws {
            var buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring
                .Bounded([1, 2, 3], capacity: 4)
            buffer.removeAll()
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `Iterator iteration (Copyable)`() throws {
            let buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring
                .Bounded([10, 20, 30], capacity: 4)

            var collected: [Int] = []
            buffer.forEach { collected.append($0) }
            #expect(collected == [10, 20, 30])
        }

        @Test
        func `checkpoint and restore`() throws {
            var buffer = try Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring
                .Bounded([10, 20], capacity: 8)
            let cp = buffer.checkpoint
            _ = buffer.push(30, to: .back)
            _ = buffer.push(40, to: .back)

            #expect(buffer.restore(to: cp) == true)
            #expect(buffer.count.underlying.rawValue == 2)
            #expect(buffer.pop(from: .front) == 10)
            #expect(buffer.pop(from: .front) == 20)
        }
    }

    extension `Buffer.Ring.Bounded Tests`.`Edge Case` {

        @Test
        func `capacity-of-1 ring`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 1)
            )
            let rejected = buffer.push(42, to: .back)
            #expect(rejected == nil)
            let bufferIsFull = buffer.isFull
            #expect(bufferIsFull)

            let value = buffer.pop(from: .front)
            #expect(value == 42)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `full buffer pushFront evicts nothing — returns element`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 2)
            )
            let cap = buffer.capacity.underlying.rawValue
            var i: UInt = 0
            while i < cap {
                _ = buffer.push(Int(i), to: .back)
                i += 1
            }

            let rejected = buffer.push(999, to: .front)
            #expect(rejected == 999)

            let bufferPeekFront = buffer.peek(at: .front)
            #expect(bufferPeekFront == 0)
        }

        @Test
        func `restore after wrapping`() throws {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 4)
            )
            _ = buffer.push(1, to: .back)
            _ = buffer.push(2, to: .back)
            _ = buffer.push(3, to: .back)
            _ = buffer.pop(from: .front)
            _ = buffer.pop(from: .front)
            let cp = buffer.checkpoint
            _ = buffer.push(4, to: .back)
            _ = buffer.push(5, to: .back)

            #expect(buffer.restore(to: cp) == true)
            #expect(buffer.count.underlying.rawValue == 1)
            #expect(buffer.pop(from: .front) == 3)
        }
    }

    extension `Buffer.Ring.Bounded Tests`.Integration {

        @Test
        func `interleaved push/pop cycles`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 3)
            )
            _ = buffer.push(1, to: .back)
            _ = buffer.push(2, to: .back)
            #expect(buffer.pop(from: .front) == 1)
            _ = buffer.push(3, to: .back)
            #expect(buffer.pop(from: .front) == 2)
            _ = buffer.push(4, to: .back)
            #expect(buffer.pop(from: .front) == 3)
            #expect(buffer.pop(from: .front) == 4)
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
        }

        @Test
        func `fill/drain cycle`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 4)
            )
            let cap = Int(buffer.capacity.underlying.rawValue)

            var i = 0
            while i < cap {
                _ = buffer.push(i, to: .back)
                i += 1
            }
            let bufferIsFull = buffer.isFull
            #expect(bufferIsFull)

            var drained: [Int] = []
            buffer.drain { drained.append($0) }
            let bufferIsEmpty = buffer.isEmpty
            #expect(bufferIsEmpty)
            #expect(drained.count == cap)
        }
    }

    extension `Buffer.Ring.Bounded Tests`.Unit {
        @Test
        func
            `peek front and back return stable values across repeated reads (finding #12 regression guard)`()
        {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Ring.Bounded(
                minimumCapacity: .init(clamping: 4)
            )
            _ = buffer.push(10, to: .back)
            _ = buffer.push(20, to: .back)
            _ = buffer.push(30, to: .back)

            let front1 = buffer.peek(at: .front)
            let front2 = buffer.peek(at: .front)
            let back1 = buffer.peek(at: .back)
            let back2 = buffer.peek(at: .back)

            #expect(front1 == 10)
            #expect(front2 == 10)
            #expect(back1 == 30)
            #expect(back2 == 30)
        }
    }
#endif
