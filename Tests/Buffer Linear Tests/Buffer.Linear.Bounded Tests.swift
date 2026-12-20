#if Linear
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

    @Suite
    struct `Buffer.Linear.Bounded Tests` {
        @Suite struct Unit {}
        @Suite struct Integration {}
    }

    extension `Buffer.Linear.Bounded Tests` {
        @Suite struct `Edge Case` {}
    }

    extension `Buffer.Linear.Bounded Tests`.Unit {

        @Test
        func `init creates empty bounded buffer`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            #expect(buffer.isEmpty == true)
            #expect(buffer.count == .zero)
            #expect(buffer.isFull == false)
        }

        @Test
        func `capacity is pinned to the exact requested minimumCapacity`() {
            let two = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(2))
            )
            #expect(two.capacity == .init(_unchecked: Cardinal(2)))

            let seven = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(7))
            )
            #expect(seven.capacity == .init(_unchecked: Cardinal(7)))
        }

        @Test
        func `README hard-ceiling example - append rejects exactly at the requested capacity`() {

            var bounded = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(2))
            )
            #expect(bounded.append(1) == nil)
            #expect(bounded.append(2) == nil)
            let rejected = bounded.append(3)
            #expect(rejected == 3)
        }

        @Test
        func `closure init pins capacity to the exact requested minimumCapacity`() {
            let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(5)),
                initializingCount: .init(_unchecked: Cardinal(3))
            ) { span in
                span.append(1)
                span.append(2)
                span.append(3)
            }
            #expect(buffer.capacity == .init(_unchecked: Cardinal(5)))
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
        }

        @Test
        func `clone preserves capacity exactly and detaches storage`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            _ = buffer.append(1)
            _ = buffer.append(2)
            let capacityBefore = buffer.capacity
            var copy = buffer.clone()
            #expect(copy.capacity == capacityBefore)
            #expect(copy.count == buffer.count)
            _ = copy.append(3)
            #expect(copy.count == .init(_unchecked: Cardinal(3)))
            #expect(buffer.count == .init(_unchecked: Cardinal(2)))
            #expect(buffer[.init(_unchecked: Ordinal(1))] == 2)
            #expect(copy[.init(_unchecked: Ordinal(2))] == 3)
        }

        @Test
        func `append and remove from the back`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            _ = buffer.append(10)
            _ = buffer.append(20)
            _ = buffer.append(30)

            #expect(buffer.remove(from: .back) == 30)
            #expect(buffer.remove(from: .back) == 20)
            #expect(buffer.remove(from: .back) == 10)
            #expect(buffer.isEmpty == true)
        }

        @Test
        func `append and remove from the front`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            _ = buffer.append(10)
            _ = buffer.append(20)
            _ = buffer.append(30)

            #expect(buffer.remove(from: .front) == 10)
            #expect(buffer.remove(from: .front) == 20)
            #expect(buffer.remove(from: .front) == 30)
            #expect(buffer.isEmpty == true)
        }

        @Test
        func `removeAll clears buffer`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            _ = buffer.append(1)
            _ = buffer.append(2)
            _ = buffer.append(3)
            buffer.removeAll()
            #expect(buffer.isEmpty == true)
            #expect(buffer.count == .zero)
        }

        @Test
        func `isFull detection`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(2))
            )
            #expect(buffer.isFull == false)

            let cap = buffer.capacity.underlying.rawValue
            var i: UInt = 0
            while i < cap {
                _ = buffer.append(Int(i))
                i += 1
            }
            #expect(buffer.isFull == true)
        }

        @Test
        func `append returns element when full`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(2))
            )
            let cap = buffer.capacity.underlying.rawValue
            var i: UInt = 0
            while i < cap {
                let rejected = buffer.append(Int(i))
                #expect(rejected == nil)
                i += 1
            }
            #expect(buffer.isFull == true)

            let rejected = buffer.append(999)
            #expect(rejected == 999)
        }

        @Test
        func `subscript access`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            _ = buffer.append(10)
            _ = buffer.append(20)
            _ = buffer.append(30)

            #expect(buffer[Index<Int>(_unchecked: Ordinal(0))] == 10)
            #expect(buffer[Index<Int>(_unchecked: Ordinal(1))] == 20)
            #expect(buffer[Index<Int>(_unchecked: Ordinal(2))] == 30)

            buffer[Index<Int>(_unchecked: Ordinal(1))] = 999
            #expect(buffer[Index<Int>(_unchecked: Ordinal(1))] == 999)
        }

        @Test
        func `peek at the front and the back`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            _ = buffer.append(10)
            _ = buffer.append(20)
            _ = buffer.append(30)

            #expect(buffer.peek(at: .front) == 10)
            #expect(buffer.peek(at: .back) == 30)
            #expect(buffer.count == .init(_unchecked: Cardinal(3)))
        }

        @Test
        func `drain removes all in front-to-back order`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(8))
            )
            _ = buffer.append(10)
            _ = buffer.append(20)
            _ = buffer.append(30)

            var drained: [Int] = []
            buffer.drain { drained.append($0) }
            #expect(drained == [10, 20, 30])
            #expect(buffer.isEmpty == true)
        }

        @Test
        func `single element`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .one
            )
            let rejected = buffer.append(42)
            #expect(rejected == nil)
            #expect(buffer.count == .one)
            #expect(buffer.remove(from: .back) == 42)
            #expect(buffer.isEmpty == true)
        }
    }

    extension `Buffer.Linear.Bounded Tests`.`Edge Case` {

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `initialize at an off-discipline slot traps instead of silently desyncing header count`()
                async
            {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                        .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4)))
                    _ = buffer.append(1)

                    buffer.initialize(at: .init(_unchecked: Ordinal(3)), to: 99)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `move at an off-discipline slot traps instead of silently desyncing header count`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                        .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4)))
                    _ = buffer.append(1)
                    _ = buffer.append(2)
                    _ = buffer.append(3)

                    _ = buffer.move(at: .init(_unchecked: Ordinal(0)))
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `remove first on an empty buffer traps instead of moving out of an uninitialized slot`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                        .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4)))
                    _ = buffer.remove(from: .front)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `remove last on an empty buffer traps instead of moving out of an uninitialized slot`() async {
                await #expect(processExitsWith: .failure) {
                    var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                        .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4)))
                    _ = buffer.remove(from: .back)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `peek front on an empty buffer traps instead of reading an uninitialized slot`() async {
                await #expect(processExitsWith: .failure) {
                    let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                        .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4)))
                    _ = buffer.peek(at: .front)
                }
            }
        #endif

        #if os(macOS) || os(Linux) || os(Windows)
            @Test(.timeLimit(.minutes(1)))
            func `peek back on an empty buffer traps instead of reading an uninitialized slot`() async {
                await #expect(processExitsWith: .failure) {
                    let buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear
                        .Bounded(minimumCapacity: .init(_unchecked: Cardinal(4)))
                    _ = buffer.peek(at: .back)
                }
            }
        #endif
    }

    extension `Buffer.Linear.Bounded Tests`.Integration {

        @Test
        func `fill drain fill cycle`() {
            var buffer = Buffer<Storage<Memory.Allocator<Memory.Small<0>>>.Contiguous<Int>>.Linear.Bounded(
                minimumCapacity: .init(_unchecked: Cardinal(4))
            )
            let cap = Int(buffer.capacity.underlying.rawValue)

            var i = 0
            while i < cap {
                _ = buffer.append(i * 10)
                i += 1
            }
            #expect(buffer.isFull == true)

            buffer.removeAll()
            #expect(buffer.isEmpty == true)

            i = 0
            while i < cap {
                _ = buffer.append(i * 100)
                i += 1
            }
            #expect(buffer.isFull == true)
            #expect(buffer.peek(at: .front) == 0)
        }
    }
#endif
